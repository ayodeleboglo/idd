# Models

Machine-readable design models. Text-first so changes review as diffs ([ADR-0002](../docs/architecture/adr/0002-sysml-v2-text-as-source.md)).

| Folder | Language | Status | Notes |
|---|---|---|---|
| [`sysml/`](sysml/) | SysML v2 textual notation | Draft, untested import | Requirements and satisfy links; IDs match the regulatory matrix |
| [`vdml/`](vdml/) | XML, VDML-shaped | Illustrative, **not** OMG-conformant | Value roles, capabilities, value stream, measures |
| [`uml/`](uml/) | XMI exports | Empty | Filled only when a UML tool is actually used |

## Rules for this folder

- Text is the source of truth. Do not commit binary tool projects or rendered images as the only artifact.
- Requirement IDs (`REQ-00n`) are cited by rule sets. Renumbering breaks traceability; retire an ID instead of reusing it.
- If a tool cannot import a file cleanly, say so in the file header rather than implying the model is validated.
