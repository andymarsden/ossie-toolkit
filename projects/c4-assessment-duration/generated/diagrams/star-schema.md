# Proposed C4 Star-Schema Diagram

Status: proposed, not implemented

```mermaid
erDiagram
    FACT_ASSESSMENT_DURATION {
        integer assessment_duration_observation_key PK
        integer reporting_year_key FK
        integer geography_key FK
        integer breakdown_key FK
        integer count_status_key FK
        integer rate_status_key FK
        integer percentage_status_key FK
        integer percentile_status_key FK
        varchar assessments_completed_count_raw
        bigint assessments_completed_count
        varchar assessments_completed_rate_raw
        decimal assessments_completed_rate
        varchar assessments_completed_percentage_raw
        decimal assessments_completed_percentage
        varchar assessment_duration_days_raw
        integer assessment_duration_days
        integer source_row_count
    }

    DIM_REPORTING_YEAR {
        integer reporting_year_key PK
        integer reporting_year
        varchar time_identifier
    }

    DIM_GEOGRAPHY {
        integer geography_key PK
        varchar geographic_level
        varchar country_code
        varchar country_name
        varchar region_code
        varchar region_name
        varchar new_la_code
        varchar la_name
        varchar old_la_code
    }

    DIM_BREAKDOWN {
        integer breakdown_key PK
        varchar breakdown_topic
        varchar breakdown
        varchar breakdown_type
        integer band_order
    }

    DIM_PUBLICATION_STATUS {
        integer publication_status_key PK
        varchar status_code
        varchar status_label
        varchar numeric_handling
    }

    DIM_REPORTING_YEAR ||--o{ FACT_ASSESSMENT_DURATION : reporting_year
    DIM_GEOGRAPHY ||--o{ FACT_ASSESSMENT_DURATION : geography
    DIM_BREAKDOWN ||--o{ FACT_ASSESSMENT_DURATION : breakdown
    DIM_PUBLICATION_STATUS ||--o{ FACT_ASSESSMENT_DURATION : count_status
    DIM_PUBLICATION_STATUS ||--o{ FACT_ASSESSMENT_DURATION : rate_status
    DIM_PUBLICATION_STATUS ||--o{ FACT_ASSESSMENT_DURATION : percentage_status
    DIM_PUBLICATION_STATUS ||--o{ FACT_ASSESSMENT_DURATION : percentile_status
```
