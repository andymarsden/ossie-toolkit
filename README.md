# OSSIE Knowledge Modelling Toolkit

An AI-first, file-only modelling workspace for Andy and James. Convert specifications and datasets into independent knowledge packages; work top-down, bottom-up or hybrid.

## First run
1. Extract this ZIP and open the repository root in GitHub Codespaces or VS Code. Commit the starter to a private repository. Install/enable GitHub Copilot if needed.
2. Run `npm ci` and `npm test` (no third-party npm dependencies in this starter).
3. Read [the OSSIE reference gate](reference/ossie/0.3.0.dev0/README.md). **Do not generate OSSIE YAML until the reference snapshot has been reviewed and pinned.** Source analysis and conceptual design can proceed now.
4. Create a draft: `npm run project:init -- childrens-social-care` or ask Copilot to use the new-project skill. Edit project.yaml and inventory your authorised inputs. Actual data should go in ignored inputs/local/ or another authorised secure location, not Git.
5. Open a new Copilot chat and ask it to use the analyse-sources skill for that project. Follow with generate-all, validate-models and, after approval, version-models.
6. Work on a branch and open a pull request. Review definitions, calculations, evidence and actual validation before merging.

## What you get
- Repository-wide and scoped instructions; reusable prompts, custom agents and skills.
- Independent project templates, supporting-document templates and a reference onboarding gate.
- A working, dependency-free project initialiser and starter smoke tests.
- npm workspace layout for future deterministic profiling, validation, comparison, generation, CLI, API and UI.
- Standards and a workflow for model changes and releases.

The OSSIE schemas and examples are **not bundled**. No OSSIE generator, validator, profiler, comparator, SQL compiler or release publisher is implemented. The AI workflows are instructions, not executable guarantees.

## Where to go next
- [James's contributor guide](docs/contributor-guide.md)
- [Architecture](docs/architecture.md)
- [Modelling workflow](docs/modelling-workflow.md)
- [Implementation status](docs/tooling-status.md)
- [Roadmap](docs/roadmap.md)
- [Reference sources](docs/references.md)

Copilot discovery varies by client and session type. Current VS Code documentation distinguishes legacy Local prompt files from skills for newer Copilot sessions; both are supplied. Ask the agent explicitly to read a workflow file when slash commands are unavailable.
