# Validation report
Status: pass with documented limitations; live execution checks not_run

| Check | Method | Evidence | Status |
| --- | --- | --- | --- |
| Reference lock | Repository lock inspection | OSSIE 0.3.0.dev0 exact commit ac32edbe3ba1a3c888a22d1eb8a8268a85307860 | pass |
| Ontology schema | Official pinned validator with ontology/ontology.json | `models/ontology.yaml` | pass |
| Ontology constraints | Official validator warning | No derived_by syntax used; 3 requires expressions not syntax-checked | pass with warning |
| Semantic schema | Official pinned validator | `models/semantic-model.yaml` | pass |
| Semantic SQL expressions | Official validator with sqlglot 30.41.0 | Count status and numeric metric expressions checked | pass |
| Mapping schema/references | Official pinned validator with mapping.json and sqlglot | `models/mapping.yaml` | pass |
| Source candidate key | Python csv.DictReader | 26,950 rows, 26,950 distinct proposed keys, 0 duplicate rows | pass |
| Suppression profile | Python csv.DictReader | c/x/u counts recorded in data-profile.json | pass |
| No person-level identity | Source/grain review | Aggregate source has no child or plan identifier | pass as scope review |

## Not performed

- Independent business-owner acceptance of definitions
- Geography crosswalk and boundary-history validation
- Physical database execution
- SQL dialect-specific execution
- Live Supabase schema, table/column, constraint or execution-result comparison

## Current actual physical evidence

The tagged A4 schema extract contains 82 column rows across eight implemented
tables:

- `a4_cpp_silver.a4_cpp_observation`
- `a4_cpp_gold.dim_reporting_period`
- `a4_cpp_gold.dim_geography`
- `a4_cpp_gold.dim_breakdown`
- `a4_cpp_gold.dim_abuse_plan_type`
- `a4_cpp_gold.dim_abuse_category`
- `a4_cpp_gold.dim_suppression_status`
- `a4_cpp_gold.fact_a4_cpp_observation`

It contains no `public.open_data_a4_cpp` row. It provides schema evidence, not
row-count or execution evidence.

## Added validation review

### Structural validation

| Check | Evidence | Status |
| --- | --- | --- |
| Reference lock and pinned OSSIE 0.3.0.dev0 | Lock file and official validator | pass |
| Ontology YAML/schema | Official ontology validator | pass |
| Semantic YAML/schema and SQL expressions | Official core validator with SQLGlot | pass |
| Mapping YAML/schema and references | Official mapping validator with SQLGlot | pass |

Ontology `requires` expressions were reported by the validator as not syntax-checked.

### Referential validation

| Check | Evidence | Status |
| --- | --- | --- |
| Mapping concepts to semantic dataset fields | Local mapping validator | pass |
| Local ontology-to-mapping references | Official mapping validator | pass |
| Geography hierarchy | No approved crosswalk | blocked |
| Gold table/foreign-key evidence | Generated SQL only; no live execution | not_run |

### Physical validation

| Check | Evidence | Status |
| --- | --- | --- |
| Implemented A4 table/column set | 82 tagged rows across eight A4 Silver/Gold tables | pass as static schema evidence |
| Raw source table `public.open_data_a4_cpp` | No schema row in tagged source-schema.csv | blocked |
| Implemented Silver/Gold data types | Gold keys bigint; text names/status; numeric bigint; booleans; timestamps | pass as static schema evidence |
| Generated DDL column/type alignment | Gold names and types match tagged schema extract; conflict-array columns do not | fail for proposed DDL drift |
| Implemented constraints and joins | Source-schema extract does not include constraint or key metadata | not_run |
| SQL execution results, duplicate facts, orphan keys | No execution evidence | not_run |

Further read-only checks are in
[06_manual_physical_validation.sql](/workspaces/ossie-toolkit/projects/a4-cpp/generated/sql/validation/06_manual_physical_validation.sql)
and
[07_manual_schema_reconciliation.sql](/workspaces/ossie-toolkit/projects/a4-cpp/generated/sql/validation/07_manual_schema_reconciliation.sql).

### Business validation

| Check | Evidence | Status |
| --- | --- | --- |
| Local source grain | 26,950 rows, 26,950 distinct candidate keys, 0 duplicate rows | pass |
| Source suppression counts | c/x/u profile: at 31 March 3664/712/16; started 2963/1342/16 | pass |
| 2026 national official totals | Initial 31 March 50710; Latest 50720; started Initial/Latest 63770; grand 63760/63760 | pass as local source reconciliation aid |
| Rounding differences | Local guidance and category/grand totals differ | pass as limitation |
| Geography crosswalk | Missing approved crosswalk/effective dates | unresolved |
| Independent business acceptance | No evidence of review after model creation | blocked/not_run |

## Discrepancies and proposed changes

No ontology meaning change was made.

### Approved material change

The semantic model and mapping were approved for remapping to the implemented
A4 Gold fact and dimensions. The ontology was unchanged.

1. **Conflict-array DDL drift:** the proposed `01_silver_schema.sql` adds
   `cpp_31march_conflict_values` and `cpp_started_conflict_values`, but the
   actual tagged Silver schema has neither column. The proposed SQL also fills
   those columns. Until approved, do not claim proposed and implemented Silver
   schemas match. Proposed SQL change: remove both arrays and either add a
   separate approved conflict table or leave conflict evidence in
   `duplicate_conflict` plus an external/manual review output.
2. **Semantic model source remap:** `A4_CPP_OBSERVATION` now maps to
   `a4_cpp_gold.fact_a4_cpp_observation`; five Gold dimensions/status datasets
   are declared for reporting period, geography, breakdown, abuse plan type,
   abuse category and suppression status.
3. **Mapping scope:** ontology concepts now map to the implemented Gold
   dimension/fact datasets; no ontology concept definitions changed.
4. **Conflict handling:** no duplicate fact or execution evidence is available.
   The local CSV has zero candidate-key duplicates. Keep Gold fact population
   blocked for conflicts as a proposed safeguard, but do not claim the
   implemented database uses this rule.
5. **Status scope:** the semantic model handles `c`, `x`, `u`; the guidance
   defines `z`/`k`, but no `z` or `k` was observed in the A4 count columns.
   No unsupported conversion is recommended.
