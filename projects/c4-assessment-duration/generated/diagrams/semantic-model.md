# C4 Semantic Model Diagram

```mermaid
flowchart TD
    SRC["Source CSV\n31,995 published aggregate rows"] --> DS["C4_ASSESSMENT_DURATION"]

    DS --> Y["time_period\nTime dimension"]
    DS --> GL["geographic_level\nNational / Regional / Local authority"]
    DS --> C["country_code / country_name"]
    DS --> R["region_code / region_name"]
    DS --> LA["new_la_code / la_name\nApproved identity"]
    DS --> BT["breakdown_topic"]
    DS --> B["breakdown"]

    DS --> RC["assessments_completed_count\nraw status-preserving field"]
    DS --> RR["assessments_completed_rate\nraw status-preserving field"]
    DS --> RP["assessments_completed_pct\nraw status-preserving field"]
    DS --> DD["days_count\nraw status-preserving field"]

    RC --> MC["assessments_completed_count_numeric\nCASE; c/u/x/z -> NULL"]
    RR --> MR["assessments_completed_rate_numeric\nCASE; c/u/x/z -> NULL"]
    RP --> MP["assessments_completed_percentage_numeric\nCASE; c/u/x/z/k -> NULL"]
    DD --> MD["assessment_duration_days_numeric\nCASE; z/u -> NULL"]

    B --> TOTAL["Total\nSource category"]
    B --> BANDS["Duration band\nSource category"]
    B --> WITHIN["Completed within 45 days\nSource category"]
    B --> SUMMARY["25th / Median / 75th\nSource categories"]

    TOTAL -. "No recalculation" .-> MC
    WITHIN -. "No recalculation" .-> MC
    SUMMARY -. "Published percentile values" .-> MD
```
