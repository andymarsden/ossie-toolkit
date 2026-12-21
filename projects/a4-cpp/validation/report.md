# Validation report
Status: pass with documented limitations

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
| Source schema `public.open_data_a4_cpp` | No A4-specific live or schema extract; tagged source-schema.csv is for `ehe_*` | blocked |
| Proposed Silver/Gold SQL structure | SQLGlot parser accepted all individual and consolidated scripts | pass as static syntax check only |
| Implemented Supabase schema types/constraints | Not available without database access | blocked |
| SQL execution results, duplicate facts, orphan keys | No execution evidence | blocked |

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

No ontology meaning change is recommended.

1. **Physical evidence mismatch:** `inputs/schemas/source-schema.csv` describes EHE,
   not A4 CPP or `public.open_data_a4_cpp`. It cannot validate A4 physical tables.
2. **Semantic model source:** the current semantic model references the local CSV.
   It should remain CSV-authoritative until live Gold evidence proves that a
   physical implementation matches the grain and field semantics.
3. **Conflict handling:** the proposed Silver transform previously could choose
   one raw value arbitrarily for conflicting duplicate grain rows. No duplicate
   exists in the supplied CSV, but live duplicates require an approved rule.
   **Approved change:** preserve conflict values and block fact population
   rather than choosing silently.
4. **Status scope:** the semantic model currently handles `c`, `x`, `u`; the
   supplied guidance and CSV also mention `z`/`k`, but neither is observed in
   the A4 count columns. No unsupported business conversion is recommended.
5. **Mapping:** no mapping change is recommended until Gold implementation
   evidence is available. The mapping should remain on the current CSV semantic
   source, not be repointed speculatively.
