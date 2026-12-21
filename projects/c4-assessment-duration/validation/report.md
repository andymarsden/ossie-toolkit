# Validation report

Status: partial validation; structural checks pass, but physical and business execution checks are blocked or unresolved.
No database result or model release is claimed.

| Check | Method | Evidence | Status | Severity |
| --- | --- | --- | --- | --- |
| YAML parsing | Python `yaml.safe_load` | Three generated model files | Pass | Blocking |
| Semantic schema validation | Pinned official validator | Semantic model passed | Pass | Blocking |
| Ontology schema validation | Pinned official validator with ontology schema | Ontology passed | Pass | Blocking |
| Ontology expression parser | Official validator | 2 `requires` expressions not syntax-checked | Warning/not_run | Review |
| Mapping schema and reference validation | Pinned official validator with mapping schema | Mapping passed | Pass | Blocking |
| Cross-model reference resolution | Official mapping validator | Ontology and semantic model names/IRIs resolved locally | Pass | Blocking |
| Candidate-key duplicate check | Complete CSV parse | 31,995 rows; 0 duplicate candidate-key groups | Pass | Semantic |
| Geographic/grain profile | Complete CSV parse | 13 reporting years; 3 geographic levels | Pass | Semantic |
| Source reconciliation | Complete CSV parse | 108 count-band mismatches, 33 percentage mismatches, 23 within-45 mismatches | Reviewed with rounding caveat | Semantic |
| Suppression-code handling | Schema and source review | Raw codes retained; numeric expressions map `c/u/x/z/k` as applicable to null | Pass | Semantic |
| SQL static parsing | sqlglot PostgreSQL parse | 5 individual SQL scripts parsed | Pass/static | SQL |
| PostgreSQL destructive-operation scan | Static scan | No DROP, TRUNCATE, raw-table DELETE, COPY or psql meta-command | Pass/static | SQL |
| Supabase exposure controls | Static DDL review | RLS enabled; PUBLIC, anon and authenticated revoked | Pass/static | SQL |
| SQL repeatability | Static transform/Gold review | Upserts and stale-row flags; no destructive append pattern | Pass/static | SQL |
| Pinned OSSIE revalidation | Official ontology, semantic and mapping validators rerun | Ontology, semantic model and mapping passed; 2 ontology requires expressions warning | Pass/Warning | Structural |
| Local source/grain recheck | Complete Python CSV parse | 31,995 rows; 13 years; 3 geographic levels; zero duplicate candidate-key groups | Pass | Semantic |
| 2026 national official Total | Complete CSV filter | 653580 count; 546.6 rate; 100 percent | Pass/local evidence | Business |
| Implemented PostgreSQL schema evidence | Schema inventory in source-schema.csv | 86 Gold/Silver physical columns reviewed | Pass/evidence only | Physical |
| Raw public-table schema/export evidence | No raw-table export or database results provided | public.open_data_c4_assessment_duration execution remains unavailable | Blocked | Physical |
| Gold duplicate facts | No database execution | Manual read-only check prepared | Not run/blocked | Physical |
| Orphan dimension keys | No database execution | Manual read-only check prepared | Not run/blocked | Physical |
| Source/Silver/Gold row reconciliation | No database execution | Read-only SQL prepared; no pass claimed | Not run/blocked | Physical |
| Supabase official totals | No database execution | Local CSV Total passed; Supabase Totals not verified | Partial | Physical/Business |
| Semantic source alignment | Static model/SQL comparison | Semantic model points to CSV; implementation uses public.open_data_c4_assessment_duration | Fail/proposed change | Referential |
| Geographic identity alignment | Static plan/SQL comparison | old_la_code remains in SQL/Silver identity; approved identity is new_la_code | Fail/proposed change | Physical/Semantic |
| Numeric metric casts | OSSIE model expression review | Four text-source numeric expressions lack explicit casts | Fail/proposed change | Semantic |
| Ontology mapping measure coverage | Ontology/mapping comparison and official validator | Count, rate, percentage and percentile concepts are linked by the approved ontology relationships and mapped to raw semantic fields | Pass | Referential/Business |
