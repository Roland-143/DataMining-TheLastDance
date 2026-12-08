# Tests

Run on a disposable project database with setup scripts applied; never run smoke test against a shared active refresh. The SQL fixture is synthetic, not part of the real dataset. `smoke_test.sql` wraps all mutations in a transaction and rolls back; expected output includes `NOTICE: smoke test passed`. If a statement errors, psql exits and the transaction rolls back.

```bash
psql -h localhost -U mldm_user -d king_county -v ON_ERROR_STOP=1 -f tests/smoke_test.sql
```

After real KNIME run: execute `sql/07_reconciliation.sql`, save output, run whole KNIME workflow again with identical CSV, save output, compare counts, cube grand total and fact totals. Verify rejected row reasons and no unmatched facts. Re-import the `.knwf` on another Linux machine and repeat with locally configured credentials. Never treat the synthetic test as real run evidence.
