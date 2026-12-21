Status: proposed, unexecuted.

Approval: Approved for implementation planning on 2026-12-21 by James Fredio.
Implementation status: Not implemented; no database or SQL DDL has been generated.

This is a proposed physical warehouse design derived from the approved source
analysis and validated OSSIE models. It is separate from the existing
`projects/b1-cin/inputs/datasets/b1_cin_2013_to_2026.csv` source and must not
be presented as an implemented database.

## Existing source

The source remains a flat aggregate CSV. Its current grain is one row per:

- reporting year;
- reporting level/geography;
- country;
- applicable region;
- applicable old/new local-authority code and name.

The source has 2,297 rows. The profiled proposed candidate key is distinct for
all 2,297 rows, but the profile alone does not prove an approved business identity.

The source does not contain person or episode identifiers, so the proposed
warehouse does not contain person or episode lifecycle facts.

## Proposed structure

- `fact_b1_cin_observation`: periodic annual aggregate snapshot fact
- `dim_reporting_period`
- `dim_geography`
- `dim_suppression_status`
- `dim_methodology_comparability`

## Fact grain

One proposed fact row for:

- reporting year;
- reporting level;
- country;
- applicable region;
- applicable local authority or national/regional grouping.

The fact preserves each source row using a deterministic source-row hash.
It does not add breakdown dimensions because the B1 CSV does not contain a
breakdown topic/category in this source.

## Population and transformation

- Include every source row, including numeric and suppressed/unavailable values.
- Preserve each raw count/rate token in its corresponding raw column.
- Parse numeric count tokens into nullable integer measures.
- Parse numeric rate tokens into nullable one-decimal published-rate measures.
- Map `c`, `u`, `x`, and any future `z` or `k` tokens to distinct status members.
- Keep region fields NULL for National rows and structural LA fields NULL outside
  Local authority scope.
- Do not estimate, convert to zero or reclassify unavailable, suppressed or
  low-reliability values.
- Retain the source methodology caveat for episode measures before 2018.

## Measure behaviour

- The 8 count/episode numeric measures are additive or semi-additive only within
  an explicitly compatible reporting level and period.
- `cin_31march_count_numeric` and
  `awaiting_assessment_start_count_numeric` are snapshot-style measures.
- Started and ended count measures are reporting-year flow measures.
- Episode count measures require a 2018 revised-method comparability caveat.
- The 8 published-rate measures are non-additive; no source denominator is
  available to recalculate or weight them.
- Raw count/rate fields are audit fields, not additive measures.
- National and regional totals are rounded to 10 and may differ from component
  sums.

## Dimension keys and SCD

- `dim_reporting_period`: Type 1, natural key `(time_period, time_identifier)`.
- `dim_geography`: proposed Type 1 label dimension; Type 2/effective-date
  treatment is not proposed without an approved crosswalk.
- `dim_suppression_status`: Type 1 status vocabulary.
- `dim_methodology_comparability`: Type 1 derivation of 2013-2017 and 2018-2026
  reporting-period comparability classes.

Unknown members are recommended for load and reconciliation safety. They are
not business values and must not be interpreted as source zeroes.

## Relationships

- Fact to reporting period: many-to-one.
- Fact to geography: many-to-one.
- Fact to methodology comparability: many-to-one.
- Fact to suppression status: many-to-one in 16 independent status roles.
- Region-to-local-authority hierarchy: proposed but not approved; no effective
  boundary or crosswalk evidence exists.

## Reconciliation checks

- Fact row count equals 2,297.
- Candidate-key uniqueness returns 0 duplicate fact rows.
- All 16 raw source values round-trip exactly.
- Numeric count/rate columns are NULL for `c/u/x/z/k`.
- Geographic blank/null shape matches source reporting levels.
- 14 reporting periods cover 2013-2026.
- Reporting-level counts remain 14 National, 154 Regional and 2,129 Local authority.
- National-vs-LA count differences are recorded as rounding/substitution
  differences, not forced to equality.
- Rate rows are not required to reconcile through a recomputation because no
  approved denominator population is present.
- Observed `c/u/x` totals are preserved exactly in the status fields.

## Impact on the OSSIE semantic model

The proposal does not alter the existing semantic model or its source dataset.
If approved and physically implemented, the `B1_CIN_OBSERVATION` dataset may
later be remapped to `fact_b1_cin_observation`, with period/geography/status
dimensions as supported.

The geography relationship and methodology comparability are not to be inferred
from person-level facts or silently promoted to stable identities. The
approved semantic model must continue to preserve source raw values and
suppression states until a physical implementation is approved.
