# Assumptions

| ID | Assumption | Rationale | Impact | Status |
| --- | --- | --- | --- | --- |
| ASM-001 | The CSV row grain is term plus reporting geography plus breakdown topic/category | Supported by the profiled unique candidate key and column structure | Confirms the proposed fact grain | Confirmed by owner |
| ASM-002 | National, regional and local-authority rows are represented by one fact grain with a reporting-level dimension | User-confirmed grain decision | Aggregation semantics still require validation | Confirmed by owner |
| ASM-003 | `low` is retained as a non-numeric suppression token; `x` and `z` are represented as null-like states | User-confirmed code handling and official methodology | Prevents misleading conversion to numbers or zero | Confirmed by owner |
| ASM-004 | Repeated terms are independent aggregate snapshots, not person-level longitudinal events | User-confirmed comparison semantics | Direct child transitions cannot be inferred | Confirmed by owner |
