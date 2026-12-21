# Data Gaps

| Gap | Evidence | Impact | Status |
| --- | --- | --- | --- |
| Approved requirements | Requirements placeholder contains no project requirements | Business acceptance cannot be inferred | Missing |
| Separate source schema | Schema placeholder is empty | Schema constraints and key metadata are unavailable | Missing |
| Geography crosswalk | Old/new LA codes and local guidance refer to reorganisations | Stable cross-period LA identity and hierarchy cannot be approved | Blocking for geography continuity |
| Denominator population | No aged 0-17 population or population-estimate extract | Weighted rate calculations and cross-LA rate reconciliation are unavailable | Missing |
| Person-level identity | No child identifier in CSV | Child lifecycle, duplicate-child and return/transition analysis not representable | Missing by source design |
| Episode-level identity | No episode identifier or event dates | Episode lifecycle and open/close reconciliation not representable | Missing by source design |
| Live data-quality evidence | CSV is published aggregate data | Row-level source quality cannot be independently re-created | Not run |
| SQL target | Project dialect is null | Dialect-specific SQL cannot be finalised | Missing/blocked |
| Official dataset catalogue | Local methodology and guidance exist; catalogue URL is recorded | Dataset release metadata was not downloaded or independently inventoryed | Not claimed |

| ID | Gap | Impact | Next action |
| --- | --- | --- | --- |
