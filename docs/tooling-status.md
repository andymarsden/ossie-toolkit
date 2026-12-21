# Implementation status
| Capability | Status |
| --- | --- |
| Project init CLI | Implemented, copies draft template and checks slug/non-overwrite |
| Node smoke tests | Implemented; tests starter behaviour only |
| Copilot prompts, agents, skills | Authored guidance; not tested in a signed-in Copilot session |
| OSSIE reference snapshot | Installed, verified and reviewed against upstream commit `ac32edbe3ba1a3c888a22d1eb8a8268a85307860`; lock approved by Andy Marsden |
| Dataset profiling | AI-guided workflow only; deterministic parser/profiler not implemented |
| YAML/schema/reference validation | Not implemented; no schema compliance claim |
| Structural model comparison | Workflow only; no parser/comparator implemented |
| Fact/dimension design and SQL | AI-guided proposals; no compiler or execution engine |
| Diagrams and docs | AI-guided workflows, no deterministic renderer |
| Release/version publisher | Manual workflow only; no hashing/publishing command |
| Web/API | Reserved only |
| CI | Starter tests; not a model validator |

Never substitute npm test for modelling validation. Use a real approved validator against the installed exact snapshot and document the results.
