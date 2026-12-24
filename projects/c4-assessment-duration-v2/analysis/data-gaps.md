# Data Gaps

| ID | Gap | Impact | Next action |
| --- | --- | --- | --- |
| GAP-001 | Hackney 2021 and 2022 data are unavailable in the local guidance | Guidance says 2020 Hackney data are included in 2021 and 2022 national and regional totals | Verify local-authority omission by rerunning a CSV parser that extracts coverage directly |
| GAP-002 | Hampshire 2024 reporting-year data are unavailable in the local guidance | Guidance says 2023 Hampshire data are included in the 2024 national and regional totals | Verify local-authority omission and reporting-year mapping directly |
| GAP-003 | Suppression values `c`, `z`, `x`, `u` and `k` replace or qualify source measures | Numeric analysis cannot treat these as numeric values; missingness differs by measure | Normalize suppression codes explicitly in semantic/physical design |
| GAP-004 | Regional and LA geography fields are blank at national level; LA fields are blank at national and regional levels | Geography hierarchy join keys require level-aware handling | Use level-specific keys and avoid forcing full outer-join geography grain |
| GAP-005 | No actual requirement document is present under `inputs/requirements` | Business acceptance rules cannot be confirmed | Obtain approved requirements before metric sign-off |
| GAP-006 | The data covers 2014-2026, while the official guidance is a 2026 release | Historical methodology and boundary continuity need review | Compare year-by-year methodology notes and geography changes |
| GAP-007 | Percentage/count reconciliation was not completed in a successfully executed secondary script | Aggregate totals and rounding tolerance remain unverified | Run a reliable second aggregate reconciliation check |
| GAP-008 | Bournemouth, Poole and Dorset rate values are unavailable in the official methodology for 2013-2019 due to boundary changes | Historical local/regional rate continuity may be affected | Identify whether those geographies occur in this CSV and document boundary effects |
