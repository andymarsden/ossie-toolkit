# Proposed Fabric Warehouse Data Quality Checks

All scripts are proposed and unexecuted.

- [proposed_data_quality_checks.sql](proposed_data_quality_checks.sql)
- [05_validation.sql](05_validation.sql)
- [06_physical_warehouse_validation.sql](06_physical_warehouse_validation.sql)

`06_physical_warehouse_validation.sql` checks Supabase/PostgreSQL object types,
required columns, grain, keys, foreign keys, status consistency, source
reconciliation and potential fan-out. It is not executed by this repository.
