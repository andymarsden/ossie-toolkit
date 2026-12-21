# James's guide: from idea to knowledge package
You do not need to write application code. You own business meaning, evidence and acceptance.

1. Create a feature branch in Codespaces. Use the repository root.
2. Use the new-project skill (or `/new-project` in a supported Local session); give it the objective, intended consumers, modelling approach and authorised files. Confirm project.yaml. The CLI initialiser is an alternative.
3. Place approved schemas and requirements in inputs/; keep real client data off Git and do not send it to Copilot unless your organisation authorises the service and data. Use synthetic or anonymised samples wherever possible.
4. Ask: “Use analyse-sources for projects/<slug>. Show evidence, assumptions, gaps and questions.” Answer critical questions in plain English.
5. Ask for generate-all. Review the plan before model generation; the reference gate must be satisfied before OSSIE output.
6. Ask for validate-models. Distinguish actual schema checks from AI review. Review grain, joins, measures, definitions and mappings against known examples. If the SQL dialect is unclear, choose it before SQL generation.
7. Request documentation, visualisation, dimensional design and SQL as needed. Proposed schema is not an existing one.
8. Run npm test (starter tests only), read git diff, open a pull request with the active project, evidence, changes, assumptions, real validation and outstanding issues.
9. Andy or a designated reviewer approves model meaning and release. Use compare-models for changes; version-models only after actual acceptance.

Use a fresh chat per task. Keep decisions in the repository, not only chat history. For sensitive sources, stop and ask the project owner. Never bypass approval because an AI says a model is valid.
