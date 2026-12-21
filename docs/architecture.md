# Architecture
Interaction: Copilot now; CLI now for initialisation; SvelteKit/JavaScript UI and API later. AI interprets evidence and proposes business models. Reusable JavaScript packages implement deterministic operations. All take explicit project paths and return structured results; no shared client data, external database connections or hidden mutations.

Projects are independent; shared tooling is not a shared ontology. Authoritative current files: project.yaml for settings, inputs for evidence, models for supported conceptual/logical definitions and mappings, documentation for additional metadata/decisions/traceability. Generated outputs are derivatives, and proposed warehouse design is labelled as such. Git tracks drafts; approved release snapshots are immutable.

Future packages: profiler, validator, comparator, schema-generator, sql-generator, visualiser. UI/API will call the same core contracts. No application has been scaffolded yet.
