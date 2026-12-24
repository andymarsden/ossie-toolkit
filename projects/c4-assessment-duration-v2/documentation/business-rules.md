# Business Rules

| ID | Rule | Evidence | Status |
| --- | --- | --- | --- |
| BR-001 | Reporting year is the year ending 31 March. | Data guidance and source `time_identifier=Reporting year`. | Confirmed source rule |
| BR-002 | Assessment duration is elapsed time from assessment start to assessment end. | Data-guidance content summary. | Confirmed source rule |
| BR-003 | Suppression codes are not numeric zero. | Guidance: c, z, x, u and k meanings. | Confirmed |
| BR-004 | Numeric fields normalize TRY_CAST failures and source suppression codes to NULL. | Human decision DEC-003 and source code profile. | Confirmed implementation rule |
| BR-005 | Percentages are rounded to one decimal place and component bands need not sum exactly to 100. | Guidance. | Confirmed; reconciliation tolerance unresolved |
| BR-006 | National, regional and local-authority rows use level-dependent geography fields. | Observed hierarchy and no hierarchy violations. | Confirmed source structure |
| BR-007 | Local authorities remain historical identities; stable cross-period mapping is not inferred. | DEC-004 and missing mapping source. | Confirmed scope rule |
| BR-008 | The explicit Total row is authoritative pending reconciliation. | DEC-005 and 2,133 source Total rows. | Confirmed scope rule; reconciliation pending |
| BR-009 | Percentile and duration-band rows are separate breakdown topics. | CSV breakdown-topic profile. | Confirmed source structure |
