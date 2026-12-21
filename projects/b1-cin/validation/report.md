# Validation report
Status: structural and OSSIE validation passed; physical execution and business acceptance blocked

| Check ID | Scope | Method | Evidence | Status | Severity |
| --- | --- | --- | --- | --- | --- |
| VAL-001 | OSSIE reference pin | Lock-record inspection | Reviewed lock: commit ac32edbe3ba1a3c888a22d1eb8a8268a85307860 | pass | critical |
| VAL-002 | Ontology syntax/schema | Official pinned validator with `ontology/ontology.json` | `models/ontology.yaml` | pass | critical |
| VAL-003 | Ontology expressions | Official ontology validator | 1 `requires` expression reported not syntax-checked | pass with warning | major |
| VAL-004 | Semantic syntax/schema | Official pinned validator with core schema | `models/semantic-model.yaml` | pass | critical |
| VAL-005 | Semantic fields and metrics | Official validator portability report | 76 fields across 5 datasets; 16 metrics; sql 76/76 fields and 16/16 metrics | pass | critical |
| VAL-006 | Mapping syntax/schema/references | Official pinned validator with `mapping.json` | `models/mapping.yaml` | pass | critical |
| VAL-007 | Source candidate key | Python `csv.DictReader` | 2297 rows; 2297 distinct proposed keys; 0 duplicates | pass | major |
| VAL-008 | Suppression profile | Python `csv.DictReader` | Observed c=137, u=20, x=260; no k/z observed | pass | major |
| VAL-009 | Cross-model references | Mapping validator | Mapping resolves relative ontology and semantic model names/IRIs | pass | critical |
| VAL-010 | Physical source/SQL | No physical target or SQL dialect | Not performed | not_run | critical |
| VAL-011 | Business acceptance | No independent reviewer | Not performed | not_run | critical |
| VAL-012 | PostgreSQL SQL syntax | SQLGlot PostgreSQL parse plus source/DDL review | Individual and consolidated SQL files parsed locally; RLS/REVOKE command forms fell back to command parsing | pass as static parser check | major |
| VAL-013 | Raw-table destructive-operation review | Repository grep for DROP/TRUNCATE/DELETE/GRANT exposure | No destructive or public-role exposure statement found | pass | critical |
| VAL-014 | Supabase physical execution | No Supabase connection or credentials | Not performed | not_run | critical |
| VAL-015 | Implemented Gold/Silver static schema evidence | CSV schema extract grouped by table | 86 Gold fact/dimension/suppression/methodology columns and 65 Silver columns present | pass as static evidence | critical |
| VAL-016 | Raw Supabase source table | Tagged source-schema extract | No `public.open_data_b1_cin` row set present | blocked | critical |
| VAL-017 | Physical duplicate facts and orphan keys | Manual read-only SQL script | Scripts generated but not executed | not_run | critical |
| VAL-018 | Official 2026 total reconciliation | Manual read-only SQL plus supplied CSV values | No live result; 2026 national expected values recorded | blocked | critical |
| VAL-019 | Live SQL type/constraint reconciliation | Tagged schema extract versus generated DDL | Static column coverage pass; live constraints, precision and execution not confirmed | blocked | major |
| VAL-020 | Approved Gold semantic/mapping remap | Official pinned validator and mapping cross-check | Ontology unchanged; semantic model and mapping validate against Gold-oriented datasets | pass | critical |

## Not performed

- Independent business-owner review of definitions and mappings.
- Approved local-authority effective-date crosswalk.
- Approved denominator/population source.
- SQL dialect-specific validation or execution.
- Live database schema, constraint and result reconciliation.

## Limitations

- Ontology requires expressions are schema-checked but not expression-syntax-checked by the available validator.
- The mapping maps aggregate publication values, not stable local-authority identities or person/episode lifecycle relations.
- The semantic model's numeric expressions exclude source states only by the documented state list; no external SQL execution was performed.
- Supabase SQL was parsed locally but not executed. Live table metadata, privileges and RLS behavior are not confirmed.

## Physical discrepancies and proposed semantic changes

### Structural

- The pinned ontology, semantic model and mapping all pass the official OSSIE
  validators.
- The ontology does not require a business-meaning change. It may remain
  unchanged.
- The remapped semantic model has 76 fields across five datasets and 16 metrics.
- Tagged physical evidence identifies implemented
  `b1_cin_gold` period, geography, suppression, methodology and fact tables.
- The proposed Gold fact and Silver table definitions match the tagged physical
  column inventory for the B1 project at static DDL/CSV level.

### Referential

- The Gold DDL defines one reporting-period foreign key, one geography foreign
  key and one methodology foreign key for every fact row.
- It defines 16 suppression/status foreign-key columns through the suppression
  status table.
- The approved mapping now references the implemented Gold fact/dimension
  datasets. Live join cardinality and foreign-key execution remain not_run.

### Physical

- The tagged extract contains 86 Gold columns across five tables and 65 Silver
  columns in the Silver observation table.
- It contains no `public.open_data_b1_cin` schema rows. Raw source existence,
  live source column types and live constraints cannot be confirmed from this
  evidence.
- Live duplicate fact, orphan-key, constraint and Supabase result evidence is
  unavailable. Those checks remain `not_run`.

### Approved changes applied

1. Remap the OSSIE semantic model source from the flat CSV to
   `b1_cin_gold.fact_b1_cin_observation` while retaining raw and numeric fields
   for the 16 measures.
2. Replace or supplement the CSV source dimensions with:
   `dim_reporting_period`, `dim_geography`,
   `dim_suppression_status` and `dim_methodology_comparability`.
3. Change the model fact grain/key proposal to
   `reporting_period_key + reporting_geography_key`, if that is the
   live Gold implementation grain.
4. Update the standalone mapping to resolve the Gold fact/dimension fields.
5. Preserve the ontology unless independent business evidence shows that a
   concept or relationship meaning has changed.

The approved remap is now applied. The ontology has not been changed.

## Business validation

The local CSV has 2,297 rows, 14 reporting periods and 14/154/2,129
National/Regional/Local-authority rows. No duplicate rows exist under the
tested source grain.

2026 national values in the supplied CSV are:

- CIN at 31 March: 408170, rate 341.3
- CIN at any point: 713420, rate 596.6
- CIN started: 378280, rate 316.4
- CIN ended: 337160, rate 282.0
- episodes at any point: 764520, rate 639.4
- episodes started: 403400, rate 337.4
- episodes ended: 356350, rate 298.0
- awaiting assessment: 14620, rate 12.2

These values are evidence from the local CSV, not live database execution
results. Live official-total, duplicate-fact and orphan-key reconciliation
remains blocked.
