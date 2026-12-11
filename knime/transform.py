"""King County ETL transformation: standard Python and KNIME Python Script."""
import csv
import json
import re
from collections import Counter
from datetime import datetime
from decimal import Decimal, InvalidOperation
from pathlib import Path

RAW = 'id date price bedrooms bathrooms sqft_living sqft_lot floors waterfront view condition grade sqft_above sqft_basement yr_built yr_renovated zipcode lat long sqft_living15 sqft_lot15'.split()
RENAME = {'id': 'property_id', 'date': 'sale_date', 'view': 'view_rating',
          'condition': 'condition_rating', 'long': 'longitude'}
CLEAN = ['source_row'] + [RENAME.get(k, k) for k in RAW] + ['price_outlier']
INTEGERS = set('bedrooms sqft_living sqft_lot waterfront view condition grade sqft_above sqft_basement yr_built yr_renovated sqft_living15 sqft_lot15'.split())
TEXT = {'id', 'date', 'zipcode'}


def number(value):
    # Decimal keeps the original price precision, including scientific notation.
    if not re.fullmatch(r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?', value):
        raise ValueError('Invalid numeric')
    result = Decimal(value)
    if not result.is_finite():
        raise ValueError('Invalid numeric')
    return result


def quantile(values, fraction):
    position = Decimal(len(values) - 1) * Decimal(fraction)
    lower = int(position)
    upper = min(lower + 1, len(values) - 1)
    return values[lower] + (values[upper] - values[lower]) * (position - lower)


def validate(values):
    if any(not value for value in values.values()):
        raise ValueError('Missing required field')
    try:
        if not re.fullmatch(r'\d{8}T\d{6}', values['date']):
            raise ValueError
        date = datetime.strptime(values['date'], '%Y%m%dT%H%M%S').date()
    except ValueError:
        raise ValueError('Invalid date') from None
    typed = {'id': values['id'], 'date': date, 'zipcode': values['zipcode']}
    for key in RAW:
        if key in TEXT:
            continue
        try:
            value = number(values[key])
            if key in INTEGERS:
                if value != value.to_integral_value() or not -(2**31) <= value < 2**31:
                    raise ValueError('Invalid integer')
                value = int(value)
            typed[key] = value
        except (ValueError, InvalidOperation, OverflowError):
            raise ValueError('Invalid numeric: ' + key) from None
    t = typed
    if (any(t[k] <= 0 for k in ('price', 'sqft_living', 'sqft_lot', 'floors', 'sqft_living15', 'sqft_lot15'))
            or any(t[k] < 0 for k in ('bedrooms', 'bathrooms', 'sqft_above', 'sqft_basement'))
            or t['waterfront'] not in (0, 1) or not 0 <= t['view'] <= 4
            or not 1 <= t['condition'] <= 5 or not 1 <= t['grade'] <= 13
            or t['yr_built'] < 1800 or not re.fullmatch(r'[0-9]{5}', t['zipcode'])
            or not -90 <= t['lat'] <= 90 or not -180 <= t['long'] <= 180):
        raise ValueError('Outside allowed range')
    if t['sqft_above'] + t['sqft_basement'] != t['sqft_living']:
        raise ValueError('Living area mismatch')
    if t['yr_built'] > date.year:
        raise ValueError('Construction after sale year')
    if t['yr_renovated'] != 0 and not t['yr_built'] <= t['yr_renovated'] <= date.year:
        raise ValueError('Invalid renovation chronology')
    return typed


def transform(rows):
    # The raw table must preserve original text and a unique source_row.
    rows = sorted(rows, key=lambda r: int(r['source_row']))
    keys = [int(r['source_row']) for r in rows]
    if not rows or len(set(keys)) != len(keys) or min(keys) < 1:
        raise ValueError('Raw staging must contain unique positive source_row values')
    prices = []
    for row in rows:
        try:
            p = number(str(row['price'] or '').strip())
            if p > 0:
                prices.append(p)
        except (ValueError, InvalidOperation):
            pass
    prices.sort()
    if not prices:
        raise ValueError('No positive parseable prices')
    q1, q3 = quantile(prices, '.25'), quantile(prices, '.75')
    iqr = q3 - q1
    lower, upper = q1 - Decimal('1.5') * iqr, q3 + Decimal('1.5') * iqr
    seen_raw, seen_clean = set(), set()
    accepted, rejected = [], []
    missing = exact = invalid = inconsistent = standardized = trimmed = 0
    for row in rows:
        key = int(row['source_row'])
        raw = tuple('' if row[k] is None else str(row[k]) for k in RAW)
        values = dict(zip(RAW, (v.strip() for v in raw)))
        missing += sum(not v for v in values.values())
        trimmed += sum(a != b for a, b in zip(raw, values.values()))
        duplicate = raw in seen_raw
        seen_raw.add(raw)
        exact += duplicate
        reason = 'Exact duplicate' if duplicate else None
        try:
            typed = validate(values)
        except ValueError as exc:
            issue = str(exc)
            invalid += 1
            inconsistent += issue in ('Living area mismatch', 'Construction after sale year', 'Invalid renovation chronology')
            reason = reason or issue
        else:
            signature = tuple(typed[k] for k in RAW)
            if not reason and signature in seen_clean:
                reason = 'Duplicate after standardization'
                standardized += 1
            if not reason:
                seen_clean.add(signature)
                result = {'source_row': key}
                result.update({RENAME.get(k, k): typed[k] for k in RAW})
                result['price_outlier'] = typed['price'] < lower or typed['price'] > upper
                accepted.append(result)
        if reason:
            rejected.append({'source_row': key, 'reason': reason})
    if not accepted:
        raise ValueError('No accepted sales; do not refresh warehouse')
    # Reconcile keys, not just counts. Each original record has one outcome.
    akeys = {r['source_row'] for r in accepted}
    rkeys = {r['source_row'] for r in rejected}
    assert not akeys & rkeys and akeys | rkeys == set(keys)
    minimum = min(r['sqft_living'] for r in accepted)
    maximum = max(r['sqft_living'] for r in accepted)
    analytic = [{'source_row': r['source_row'],
                 'price_per_sqft': r['price'] / r['sqft_living'],
                 'living_area_normalized': (r['sqft_living'] - minimum) / (maximum - minimum) if maximum != minimum else 0.0}
                for r in accepted]
    stats = {'raw_rows': len(rows), 'accepted_rows': len(accepted), 'rejected_rows': len(rejected),
             'missing_cells': missing, 'exact_duplicate_rows': exact, 'invalid_rows': invalid,
             'inconsistent_rows': inconsistent, 'standardized_duplicate_rows': standardized,
             'trimmed_cells': trimmed, 'q1': q1, 'q3': q3, 'lower': lower, 'upper': upper,
             'raw_outliers': sum(p < lower or p > upper for p in prices),
             'accepted_outliers': sum(r['price_outlier'] for r in accepted),
             'raw_positive_price_sum': sum(prices), 'accepted_price_sum': sum(r['price'] for r in accepted),
             'quality_before_pct': 100 * len(accepted) / len(rows), 'quality_after_pct': 100.0,
             'rejection_rate_pct': 100 * len(rejected) / len(rows), 'reject_reasons': dict(Counter(r['reason'] for r in rejected))}
    return accepted, rejected, analytic, stats


def cli():
    import argparse
    import hashlib
    parser = argparse.ArgumentParser(description='Independent CSV ETL verification (no database writes)')
    parser.add_argument('csv', type=Path)
    parser.add_argument('--output', type=Path, default=Path('data/processed'))
    args = parser.parse_args()
    with args.csv.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != RAW:
            raise ValueError('Unexpected CSV header')
        rows = []
        for i, row in enumerate(reader, 1):
            if None in row or any(row[k] is None for k in RAW):
                raise ValueError(f'Malformed CSV record {i}')
            rows.append(dict(row, source_row=i))
    accepted, rejected, analytic, stats = transform(rows)
    stats['source_sha256'] = hashlib.sha256(args.csv.read_bytes()).hexdigest()
    args.output.mkdir(parents=True, exist_ok=True)
    for name, fields, records in [('accepted', CLEAN, accepted), ('rejected', ['source_row', 'reason'], rejected),
                                  ('analytic', ['source_row', 'price_per_sqft', 'living_area_normalized'], analytic)]:
        with (args.output / (name + '.csv')).open('w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=fields)
            writer.writeheader()
            writer.writerows(records)
    print(json.dumps(stats, indent=2, default=str))


# In KNIME configure one table input and three table outputs. The date column
# uses Arrow date32; numeric columns are converted to doubles for KNIME.
def knime_node(knio):
    import pandas as pd
    import pyarrow as pa
    frame = knio.input_tables[0].to_pandas()
    frame = frame.astype(object).where(pd.notna(frame), None)
    accepted, rejected, analytic, stats = transform(frame.to_dict('records'))
    a = pd.DataFrame(accepted, columns=CLEAN)
    for col in ['price', 'bathrooms', 'floors', 'lat', 'longitude']:
        a[col] = a[col].astype('float64')
    for col in INTEGERS:
        a[RENAME.get(col, col)] = a[RENAME.get(col, col)].astype('int32')
    a['source_row'] = a['source_row'].astype('int64')
    a['price_outlier'] = a['price_outlier'].astype(bool)
    r = pd.DataFrame(rejected, columns=['source_row', 'reason']).astype({'source_row': 'int64', 'reason': 'string'})
    b = pd.DataFrame(analytic).astype({'source_row': 'int64', 'price_per_sqft': 'float64', 'living_area_normalized': 'float64'})
    knio.output_tables[0] = knio.Table.from_pyarrow(pa.Table.from_pandas(a, preserve_index=False))
    knio.output_tables[1] = knio.Table.from_pandas(r)
    knio.output_tables[2] = knio.Table.from_pandas(b)
    print(json.dumps(stats, indent=2, default=str))


try:
    import knime.scripting.io as knio
except ImportError:
    if __name__ == '__main__':
        cli()
else:
    knime_node(knio)
