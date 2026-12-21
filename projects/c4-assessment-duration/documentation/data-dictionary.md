# C4 Assessment-Duration Data Dictionary

Source: `projects/c4-assessment-duration/inputs/datasets/c4_assessments_duration_2014_to_2026.csv`

Status labels:

- **Confirmed**: directly supported by the source CSV or guidance.
- **Inferred**: derived from source structure or profile without a separate formal
  data dictionary.
- **Proposed**: included for approved modelling use but requiring downstream review.
- **Unresolved**: source evidence conflicts or a required crosswalk/definition is missing.

| Field | Model type | Model role | Definition | Null/status handling | Classification |
| --- | --- | --- | --- | --- | --- |
| `time_period` | Integer | Time dimension | Reporting year, 2014-2026 | No blank values in source | Confirmed |
| `time_identifier` | String | Label | Time-period label | Current value `Reporting year` | Confirmed |
| `geographic_level` | String | Geography dimension | National, Regional or Local authority | No blank values | Confirmed |
| `country_code` | String | Geography identity | England code `E92000001` | No blank values | Confirmed |
| `country_name` | String | Geography label | England | No blank values | Confirmed |
| `region_code` | String | Geography identity | English statistical region code | Blank for 195 national rows | Confirmed |
| `region_name` | String | Geography label | English statistical region name | Blank for 195 national rows | Confirmed |
| `old_la_code` | String | Lineage field | Historical local-authority code | Blank for 2,340 national/regional rows | Confirmed |
| `new_la_code` | String | Selected LA identity | Current local-authority code | Blank for 2,340 national/regional rows | Confirmed project decision |
| `la_name` | String | Geography label | Local-authority name | Blank for 2,340 national/regional rows | Confirmed |
| `breakdown_topic` | String | Breakdown dimension | Total, Assessment duration or Assessment duration: summary statistic | No blank values | Confirmed |
| `breakdown` | String | Breakdown dimension | 15 source categories, including duration bands, Total, Unknown, Completed within 45 days and percentiles | No blank values | Confirmed |
| `assessments_completed_count` | String raw field | Raw count | Published assessments-completed count | `c/u/x/z` remain raw codes; numeric metric converts them to null | Confirmed |
| `assessments_completed_rate` | String raw field | Raw rate | Published assessments per 10,000 children aged 0-17 | `c/u/x/z` remain raw codes; numeric metric converts them to null | Confirmed |
| `assessments_completed_pct` | String raw field | Raw percentage | Published percentage of completed assessments in the breakdown | `c/u/x/z/k` remain raw codes or rounded-zero markers; numeric metric converts them to null | Confirmed |
| `days_count` | String raw field | Raw percentile value | Published percentile in source duration unit | `z/u` remain raw codes; numeric metric converts them to null | Confirmed value; unit unresolved |

## Dataset-grain fields

The semantic dataset grain is:

`C4_ASSESSMENT_DURATION`: one published row per reporting year, geographic area
and breakdown topic/category.

The model's primary key is the complete source composite key declared in
[semantic-model.yaml](/workspaces/ossie-toolkit/projects/c4-assessment-duration/models/semantic-model.yaml).
The complete CSV candidate-key check found no duplicate rows in excess.
