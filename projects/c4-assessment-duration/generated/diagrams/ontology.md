# C4 Ontology Diagram

```mermaid
erDiagram
    REPORTING_YEAR ||--o{ ASSESSMENT_DURATION_OBSERVATION : contains
    COUNTRY ||--o{ REGION : contains
    REGION ||--o{ LOCAL_AUTHORITY : contains
    ASSESSMENT_DURATION_BAND ||--o{ ASSESSMENT_DURATION_OBSERVATION : classifies

    REPORTING_YEAR {
        integer code "Confirmed: time_period"
    }
    COUNTRY {
        string code "Confirmed: E92000001"
        string name "Confirmed: England"
    }
    REGION {
        string code "Confirmed source field"
        string name "Confirmed source field"
    }
    LOCAL_AUTHORITY {
        string code "Approved: new_la_code"
        string name "Confirmed source field"
    }
    ASSESSMENT_DURATION_BAND {
        string topic "Confirmed source field"
        string name "Confirmed breakdown value"
    }
    ASSESSMENT_DURATION_OBSERVATION {
        integer reporting_year "Confirmed source grain"
        string geographic_area "Confirmed source grain"
        string duration_band "Confirmed source grain"
    }
```
