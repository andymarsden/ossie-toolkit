# Known Limitations

## Evidence classification

- **Confirmed:** Definitions and source fields directly supported by the supplied CSV or guidance.
- **Inferred:** The aggregate fact grain and proposed candidate key, derived from 26,950 distinct source keys.
- **Proposed:** Numeric metric expressions, publication-status fields and the advice not to aggregate across reporting levels or Total/category rows.
- **Unresolved:** Region/local-authority hierarchy, period-aware code continuity, exact geographic membership and person-level lifecycle relationships.

## Source and identity limitations

- The source is a published aggregate extract. It does not identify individual children or plans.
- No person-level lifecycle or plan-transition relationship is modelled.
- A region-to-local-authority crosswalk and effective boundary history were not supplied.
- Old and new local-authority codes are present, but period-aware continuity is unresolved.
- The official requirements placeholder contains no approved requirements beyond the supplied source and guidance.

## Measure limitations

- Numeric conversion excludes `c`, `x` and `u`.
- It does not estimate suppressed or unavailable values.
- National and regional totals are rounded and category sums may differ.
- Total rows must not be summed with breakdown category rows.
- `Multiple / Not Recommended` is exclusive and must not overlap other abuse categories.

## Validation limitations

- Official ontology schema validation passed.
- The validator reported that it has no parser for ontology `derived_by` and `requires`; the simple ontology constraints were not syntax-checked.
- Official semantic and mapping validation passed with SQLGlot available.
- Mermaid source was updated but no Mermaid CLI or renderer is available, so rendering was not tested.
