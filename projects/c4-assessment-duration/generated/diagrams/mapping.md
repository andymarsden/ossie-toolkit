# C4 Ontology-to-Semantic-Mapping Diagram

```mermaid
flowchart LR
    OY["ReportingYear"] -->|"time_period"| SY["C4_ASSESSMENT_DURATION.time_period"]
    OC["Country"] -->|"country_code"| SC["C4_ASSESSMENT_DURATION.country_code"]
    OR["Region"] -->|"region_code"| SR["C4_ASSESSMENT_DURATION.region_code"]
    OL["LocalAuthority"] -->|"new_la_code"| SL["C4_ASSESSMENT_DURATION.new_la_code"]
    OB["AssessmentDurationBand"] -->|"breakdown_topic + breakdown"| SB["C4_ASSESSMENT_DURATION.breakdown fields"]
    OO["AssessmentDurationObservation"] -->|"year + geographic level + breakdown"| SO["C4_ASSESSMENT_DURATION row grain"]

    UM1["Unmapped: individual Assessment"] -. "No source identity" .-> SRC["C4 aggregate CSV"]
    UM2["Unmapped: individual Child"] -. "No source identity" .-> SRC
    GAP["Proposed: Region-LocalAuthority crosswalk"] -. "No crosswalk source" .-> OL
```
