# Data Gaps

| ID | Gap | Impact | Next action |
| --- | --- | --- | --- |
| GAP-001 | No approved project requirements file exists; `inputs/requirements/README.md` is a placeholder | Business acceptance criteria and intended scope cannot be confirmed | Obtain approved requirements |
| GAP-002 | No separate schema or data dictionary extract exists beyond the CSV and guidance | Column constraints, physical keys and authoritative types are not formally available | Obtain approved schema or confirm CSV-derived inference |
| GAP-003 | No stable local-authority crosswalk for old and new codes is supplied | Pre/post-boundary comparisons may join wrong identities or compare unlike entities | Obtain authoritative geography crosswalk |
| GAP-004 | Official methodology refers to 45 working days while the project owner selected calendar-day interpretation for duration bands | Human and source definitions may differ | Preserve this distinction in documentation and future model definitions |
| GAP-005 | Suppressed and not-applicable values are mixed in numeric measure columns | Numeric calculations can miscount or misclassify observations | Define semantic handling and validation rules |
| GAP-006 | Component-band reconciliation has 108 count mismatches and 33 percentage mismatches | Totals and bands may appear inconsistent before rounding/suppression context is applied | Quantify tolerance and verify whether mismatch is solely rounding |
| GAP-007 | No methodology change log is stored locally | Changes across 2014-2026 cannot be exhaustively compared | Download or approve a local methodology snapshot |
| GAP-008 | Project-level SQL dialect and target are unset | Physical SQL design cannot proceed | Obtain dialect and execution target |
| GAP-009 | The local CSV guidance identifies Hackney as unavailable for 2021 and 2022 and Hampshire for 2024 | Earlier observations and national/regional totals may include carried-forward or substituted data | Investigate how affected years and totals should be represented |
| GAP-010 | Official methodology identifies Herefordshire 2024 assessment data as low reliability | Local 2024 assessment-duration values may be unreliable even if present | Flag and exclude or treat according to approved policy |
