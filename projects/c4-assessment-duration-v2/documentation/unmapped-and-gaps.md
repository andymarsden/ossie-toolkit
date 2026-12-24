# Unmapped Concepts and Gaps

## Unmapped ontology concepts

| Concept or relationship | Reason unmapped | Required evidence or decision |
| --- | --- | --- |
| Individual Assessment | Aggregate CSV has no child or assessment identity; one source row represents published geography and breakdown totals. | Approved child-level source or assessment key. |
| Stable Local Authority | Cross-period code/name equivalence is not present. DEC-004 requires separate historical identities. | Approved geography crosswalk. |
| Region-to-Local Authority hierarchy | Source has region and LA fields, but historical boundary continuity is not established. | Boundary and membership evidence for each reporting year. |
| C4 trend comparability | C4-specific 2014-2026 methodology changes are not reviewed. | Year-by-year methodology/change log. |
| Exact 45-day metric expressions | Count, percentage and rate families are approved, but exact population and threshold expressions remain unresolved. | Human-approved metric definitions. |
| SuppressionCode population | Suppression codes occur in multiple source measure fields; no one documented ontology role maps the codes to all fields. | Approved suppression normalization and audit model. |
| Explicit Total reconciliation | Total authority is approved but full reconciliation is not complete. | Reconciliation output for all year/geography/measure groups. |

## Missing data

- Approved requirements document.
- C4-specific year-by-year methodology change evidence.
- Stable local-authority cross-period geography mapping.
- Child-level assessment records or keys.
- Independent denominator population data for rate verification.
- Assessment-level inclusion/exclusion rules.
- Complete Total/duration-band reconciliation output.

## Critical uncertainties

- 2014-2026 trend comparability.
- Exact 45-day metric formulas and acceptance thresholds.
- Percentage reconciliation outside the provisional 0.2-point tolerance in 880 observed groups.
- Full handling of suppression codes for every measure and grouping.
- Whether all `x`, `z`, `c`, `u` and `k` cases remain excluded consistently in downstream tooling.
