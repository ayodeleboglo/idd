# ADR-0002: SysML v2 text as the modelling source of truth

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Engineering Lead
- **Related:** [../ooad.md](../ooad.md), [../../model/sysml/idd-platform.sysml](../../../model/sysml/idd-platform.sysml)

## Context

Requirements must trace to regulations, to design elements and eventually to tests. Graphical modelling tools store models in binary or XMI files that do not diff, do not review well in a pull request, and merge badly when two people work on the same model. This project is developed in public Git, largely by one person with outside reviewers.

The realistic toolchain is: SysML v2 for requirements and structure, VDML for the value view, UML/XMI for detailed software design where a tool is actually used.

## Decision

Keep SysML v2 **textual** models in `model/sysml/` as the source of truth, reviewed in pull requests. Treat XMI and graphical exports as build products, not sources. VDML lives as illustrative XML until a VDML-capable tool is adopted; it is explicitly not claimed to be OMG-conformant.

## Options considered and rejected

| Option | Why rejected |
|---|---|
| SysML v1 in a modelling tool, XMI in Git | XMI is reported to lose information on round trip and is unreviewable in a diff |
| Enterprise Architect / Cameo project files in Git | Binary, conflicts on every concurrent edit, unusable review |
| No formal model, Markdown only | Loses traceability and satisfy links, which are the point of the exercise |
| SysML v2 with a tool required from day one | Blocks contribution; text model is useful before any tool imports it |

## Consequences

- Requirements are diffable and reviewable by people without a licence.
- Tool support is immature: notation and metadata bugs are reported in current commercial implementations, and the file in this repository has not been imported into a conformant SysML v2 tool. Treat it as a draft until someone does.
- A future XMI or graphical export can be regenerated from the text, but the reverse is not assumed.
- Contributors must accept plain-text modelling; anyone needing a canvas may render locally without committing binaries.

## Review trigger

Revisit when a tool imports `model/sysml/` cleanly and round-trips without loss, or when a second modeller joins and needs a canvas.
