# OSSIE reference and validator

The pinned local snapshot for target `0.3.0.dev0` is stored at
`reference/ossie/0.3.0.dev0/snapshot/`.

Authoritative documents:

- Core specification: `snapshot/core-spec/spec.md`
- Core machine-readable schema: `snapshot/core-spec/ossie-schema.json`
- Ontology specification: `snapshot/ontology/ontology.md`
- Ontology machine-readable schema: `snapshot/ontology/ontology.json`
- Mapping machine-readable schema: `snapshot/ontology/mapping.json`
- Official examples: `snapshot/examples/`
- Official validator: `snapshot/validation/validate.py`

The snapshot and lock identify upstream commit
`ac32edbe3ba1a3c888a22d1eb8a8268a85307860`. The lock status is
`reviewed` and is approved by Andy Marsden.

## Future project validation

Run the official validator from the snapshot root:

```bash
cd reference/ossie/0.3.0.dev0/snapshot
python3 validation/validate.py /absolute/or/relative/path/to/model.yaml
python3 validation/validate.py /path/to/ontology.yaml --schema ontology/ontology.json
python3 validation/validate.py /path/to/mapping.yaml --schema ontology/mapping.json
```

The validator's PEP 723 header declares `jsonschema`, `pyyaml`, and `sqlglot`.
The official documentation also supports direct Python execution or
`uv run --no-project validation/validate.py`.

Before model generation:

1. Confirm `reference-lock.json` has `status: "reviewed"` and a named reviewer.
2. Confirm the upstream commit and selected schema files match the lock manifest.
3. Use the local core, ontology and mapping schemas; do not follow floating
   upstream branches or invent fields.
4. Run positive official examples and project-specific negative fixtures.
5. Record project validation evidence outside the OSSIE documents.
