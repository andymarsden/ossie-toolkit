# Validation report

Status: knowledge-layer alignment implemented and structurally validated. Physical database execution remains blocked.
No database connection or database mutation was performed, and no PostgreSQL SQL implementation was changed.

Validation date: 2026-12-22

## Implementation summary

The semantic model now uses the implemented PostgreSQL Gold fact and dimensions as datasets:

- `c4_assessment_duration_gold.fact_assessment_duration_observation`
- `c4_assessment_duration_gold.dim_reporting_period`
- `c4_assessment_duration_gold.dim_geography`
- `c4_assessment_duration_gold.dim_breakdown`
- `c4_assessment_duration_gold.dim_suppression_status`

The mapping now uses Gold reporting-period, geography and breakdown fields, and maps measures to the typed Gold fact columns. The ontology and all existing ontology business definitions were preserved.

## Structural validation

| Check | Method | Evidence | Status |
| --- | --- | --- | --- |
| YAML parsing | Python 3 YAML loader / official validator | Three model files were loaded and validated | Pass |
| Ontology schema | Pinned official validator against `ontology.json` | `ontology.yaml` passed | Pass |
| Ontology expressions | Pinned official validator | 2 `requires` expressions are not syntax-checked by this validator | Warning/not_run |
| Semantic schema | Pinned official validator against core schema | `semantic-model.yaml` passed | Pass |
| Mapping schema and cross-references | Pinned official validator against `mapping.json` | `mapping.yaml` passed; ontology and semantic IRIs resolved locally | Pass |

## Referential and semantic validation

| Check | Method | Evidence | Status |
| --- | --- | --- | --- |
| Gold source alignment | Static semantic-model and SQL comparison | The semantic model now uses the Gold fact and dimension sources from `source-schema.csv` | Pass/aligned |
| Local-authority identity | Semantic, ontology, plan and Gold comparison | Mapping maps `new_la_code` from the Gold geography dimension; `old_la_code` remains available only as lineage in the physical dimension | Pass/aligned |
| Primary/grain identity | Gold schema and semantic comparison | Fact uses `source_row_key` as primary key and the unique key `(reporting_period_key, geography_key, breakdown_key)` | Pass/aligned |
| Numeric expressions | Gold schema and semantic expression review | Measure mappings use typed Gold numeric, decimal and integer columns; no CSV text/CASE casts remain | Pass/aligned |
| Measure mapping | Ontology/mapping comparison and official validator | Count, rate, percentage and percentile map to typed Gold fact fields; ontology meaning is unchanged | Pass |
| Join/cardinality | Static DDL review | Fact-to-period/geography/breakdown and four suppression-status joins are declared; live fan-out evidence is unavailable | Partial/blocked |

## Physical validation

| Check | Method | Evidence | Status |
| --- | --- | --- | --- |
| Implemented Silver/Gold schema | `source-schema.csv` inventory | 86 Gold/Silver columns reviewed; no raw public-table export was present | Pass/evidence inventory; raw table blocked |
| Data types | Static schema inventory | Silver/Gold types include `text`, `bigint`, `numeric`, `integer`, `boolean`, timestamps and JSONB; raw table types remain unverified | Partial |
| PostgreSQL SQL syntax | sqlglot PostgreSQL parsing | 7 SQL files, including `build_all.sql`, parsed locally | Pass/static only |
| Supabase exposure controls | Static DDL review | RLS is enabled and PUBLIC/anon/authenticated are revoked in proposed scripts | Pass/static |
| Duplicate Gold facts | No database execution | Read-only check prepared; no database result | Blocked/not_run |
| Orphan dimension keys | No database execution | Read-only check prepared; no database result | Blocked/not_run |
| Source/Silver/Gold reconciliation | No database execution | Read-only check prepared; no database result | Blocked/not_run |
| Suppression/status consistency | Static transform and manual SQL review | Status rules are explicit, but actual executed values are unavailable | Partial/not_run |

## Business validation

| Check | Method | Evidence | Status |
| --- | --- | --- | --- |
| 2026 national Total | Complete local CSV filter | Count 653580; rate 546.6; percentage 100; `days_count=z` | Pass/local evidence |
| Official Supabase Total | No database execution | No result available | Blocked/not_run |
| Geographic scope | Complete CSV parse | 13 years; 195 National, 2,145 Regional, 29,655 Local-authority rows | Pass/local evidence |
| Suppression codes | Complete CSV parse | Counts include c/u/x/z/k as documented; no numeric interpretation is claimed for them | Pass/local evidence |
| Count-band reconciliation | Complete CSV parse | 108 mismatches; differences need rounding/suppression tolerance | Open/approved tolerance absent |
| Percentage reconciliation | Complete CSV parse | 33 mismatches; differences need approved tolerance | Open/approved tolerance absent |
| Within-45 reconciliation | Complete CSV parse | 23 mismatches reviewed from local source evidence | Open/approved tolerance absent |
| Duration unit | Source guidance and plan review | Critical conflict remains between calendar-day project assumption and 45-working-day methodology wording | Unresolved business issue |

## Approved changes implemented

1. Replaced the CSV dataset source with the Gold fact and dimension datasets.
2. Replaced the old source-grain fields with Gold foreign keys, typed measure fields and suppression-status fields.
3. Added explicit Gold fact-to-period, geography, breakdown and suppression-status relationships.
4. Updated mapping expressions to use the Gold reporting-period, geography, breakdown and fact datasets.
5. Preserved the ontology file and existing ontology business definitions.

No SQL or physical database file was modified.

## Outstanding issues

- No raw public-table schema export or database execution evidence.
- Duplicate source/Gold facts and orphan keys are not verified in PostgreSQL.
- Source/Silver/Gold row counts and official PostgreSQL Totals are not verified.
- Stable cross-period identity across boundary-changing local authorities is unresolved.
- Count/percentage reconciliation tolerances and the calendar-versus-working-day interpretation require business approval.
