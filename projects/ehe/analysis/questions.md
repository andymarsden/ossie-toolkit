# Questions

| ID | Question | Critical? | Owner | Resolution |
| --- | --- | --- | --- | --- |
| Q-001 | For modelling, should national/regional/local-authority observations be separate populations or one fact at a reporting-level dimension? | Yes | Project owner/reviewer | Resolved: one fact row per term, geography and breakdown category |
| Q-002 | How should `low`, `x` and `z` be represented in metrics and joins: null, numeric zero, unavailable and not applicable? | Yes | Project owner/reviewer | Resolved: preserve `low` as a non-numeric token; represent `x` and `z` as null-like states |
| Q-003 | Should changes over terms be interpreted as individual longitudinal change or as independent repeated aggregate observations? | Yes | Project owner/reviewer | Resolved: independent aggregate snapshots; no person-level transitions |
| Q-004 | Which official methodology sections define denominators and rate construction, suppression and uprating for this exercise? | Yes | Project owner/reviewer | Reviewed: uprated national/regional counts use pupil populations R-11; rates use ONS 5-16 population estimates; rounding and unavailable/not-applicable symbols are defined |
| Q-005 | Which SQL dialect and target are intended for any later proposed SQL? | Yes | Project owner/reviewer | Unresolved; project remains execution-disabled |
