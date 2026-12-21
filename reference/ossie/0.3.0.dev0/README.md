# Reference gate — REVIEWED
Target specification: 0.3.0.dev0. Upstream: https://github.com/apache/ossie. This draft changes without changing its version string.

The upstream snapshot is locally installed and the exact commit was identified,
but human review approval has not yet been recorded. Before generating or
modifying OSSIE documents:
1. In an authorised environment, clone upstream separately and select an exact 40-character commit after reviewing its change log, core and ontology specs. Check version declarations in every applicable schema, not merely the README.
2. Copy or vendor the approved snapshot under snapshot/ (preserve original paths, licenses, notices and provenance). Include core-spec, ontology, relevant examples, expression/query documents and every referenced schema. Inspect transitive refs; resolve them locally to the same immutable commit, never implicit main/network. Record any resolver configuration separately; do not silently modify upstream schemas.
3. Verify git rev-parse HEAD in the upstream checkout, record exact commit, source URL, per-file SHA-256 hashes or a reviewed full tree manifest, and reviewer/date in reference-lock.json. Set status to reviewed only after verifying these. A status string alone is not verification.
4. Select a real schema validator compatible with the actual schema dialect, run known-positive and negative fixtures, document results and availability. Structural compliance does not establish business validity.
5. If any gate is incomplete, produce Markdown analysis only and mark model generation blocked. Do not create speculative model YAML.

## Current verification

- Exact upstream commit: `ac32edbe3ba1a3c888a22d1eb8a8268a85307860`
- Core, ontology and mapping schema version: `0.3.0.dev0`
- Authoritative core schema: `snapshot/core-spec/ossie-schema.json`
- Authoritative ontology schema: `snapshot/ontology/ontology.json`
- Authoritative mapping schema: `snapshot/ontology/mapping.json`
- Official validator: `snapshot/validation/validate.py`
- Full snapshot manifest: [files.sha256.json](files.sha256.json)
- Lock status: `reviewed`
- Human approval: recorded for Andy Marsden on 2026-12-21

Do not change `status` to `reviewed` until a named reviewer records approval in
the lock file.

Suggested paths to inspect (not asserted complete): core-spec/spec.md, core-spec/ossie-schema.json, ontology/ontology.md, ontology/ontology.json, ontology/mapping.json, docs/spec_changes.md, examples/. See ../../../docs/references.md (from repository root: docs/references.md).
