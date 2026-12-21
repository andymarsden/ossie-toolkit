# Data Gaps

| ID | Gap | Impact | Next action |
| --- | --- | --- | --- |
| GAP-001 | No requirements documents are present; the requirements directory contains only a placeholder. | Analysis cannot verify consumer-specific analytical requirements or acceptance criteria. | Obtain and approve project requirements. |
| GAP-002 | Stable geography-hierarchy history is not supplied separately. | Region/local-authority membership and boundary changes cannot be fully validated. | Obtain official geography crosswalk and boundary-history evidence. |
| GAP-003 | The local dataset may contain historic code changes and 158 old versus 163 new local-authority codes. | Time-series joins and stable identities require an explicit mapping and effective periods. | Confirm code-crosswalk and historical geography rules. |
| GAP-004 | The CSV is a published aggregate extract, not child-level source data. | Individual identity, transitions and person-level longitudinal checks are impossible. | Do not infer person-level relationships. |
| GAP-005 | No explicit measure population or denominator data is included in this file. | Count measures can be described, but rate construction cannot be derived here. | Confirm whether rates or denominators are in scope. |
