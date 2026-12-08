"""Check starter repository paths and basic documentation integrity (not SQL execution)."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = [
    'README.md', 'START_HERE.md', 'TEAM.md', 'CONTRIBUTING.md',
    'sql/01_staging.sql', 'sql/02_snowflake.sql', 'sql/03_cube.sql',
    'sql/04_load.sql', 'sql/05_quality_checks.sql', 'sql/06_olap.sql',
    'sql/07_reconciliation.sql', 'knime/README.md', 'tableau/README.md',
    'docs/SETUP_LINUX.md', 'docs/REQUIREMENTS.md', 'docs/SCHEMA_DESIGN.md',
    'data/documentation/quality_scorecard.csv', 'report/REPORT_OUTLINE.md',
    'presentation/PRESENTATION_OUTLINE.md', 'final_submission/SUBMISSION_CHECKLIST.md',
    'tests/smoke_test.sql', '.gitignore',
]
missing = [p for p in REQUIRED if not (ROOT / p).is_file()]
if missing:
    raise SystemExit('Missing: ' + ', '.join(missing))
print(f'Starter structure OK: {len(REQUIRED)} required files')
if not list((ROOT / 'knime/exports').glob('*.knwf')):
    print('TODO: Export real KNIME workflow (not required for scaffold check).')
