# Reference gate — NOT READY
Target specification: 0.3.0.dev0. Upstream: https://github.com/apache/ossie. This draft changes without changing its version string.

No upstream files are included. The lock record is intentionally unverified. Before generating or modifying OSSIE documents:
1. In an authorised environment, clone upstream separately and select an exact 40-character commit after reviewing its change log, core and ontology specs. Check version declarations in every applicable schema, not merely the README.
2. Copy or vendor the approved snapshot under snapshot/ (preserve original paths, licenses, notices and provenance). Include core-spec, ontology, relevant examples, expression/query documents and every referenced schema. Inspect transitive refs; resolve them locally to the same immutable commit, never implicit main/network. Record any resolver configuration separately; do not silently modify upstream schemas.
3. Verify git rev-parse HEAD in the upstream checkout, record exact commit, source URL, per-file SHA-256 hashes or a reviewed full tree manifest, and reviewer/date in reference-lock.json. Set status to reviewed only after verifying these. A status string alone is not verification.
4. Select a real schema validator compatible with the actual schema dialect, run known-positive and negative fixtures, document results and availability. Structural compliance does not establish business validity.
5. If any gate is incomplete, produce Markdown analysis only and mark model generation blocked. Do not create speculative model YAML.

Suggested paths to inspect (not asserted complete): core-spec/spec.md, core-spec/ossie-schema.json, ontology/ontology.md, ontology/ontology.json, ontology/mapping.json, docs/spec_changes.md, examples/. See ../../../docs/references.md (from repository root: docs/references.md).
