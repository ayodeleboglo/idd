# Architecture Index

> **Scope:** design-phase artifacts. Nothing here is implemented. Every regulatory claim carries a verification status in [sources.md](sources.md).

## Reading order

1. [enterprise-architecture.md](enterprise-architecture.md) — L1 to L4: ecosystem, capabilities, value stream economics, eighteen processes, five task-level process models.
2. [stakeholders.md](stakeholders.md) — who is involved, what they give, what they need, what is missing, and how consent is scoped. Read this before the object model; the gaps here are the ones that become features.
3. [ooad.md](ooad.md) — object-oriented analysis and design: actors, domain model, rule metamodel, lifecycles, components, traceability.
4. [ooad-l4.md](ooad-l4.md) — operations, invariants, physical schema, API contracts, error taxonomy.
5. [../compliance/regulatory-matrix.md](../compliance/regulatory-matrix.md) — regulation to requirement to rule, with verification status.
6. [branching-and-review.md](branching-and-review.md) — branches, required checks, CODEOWNERS, and which model may judge what. Not a wiki, and not a model-run gate.
7. [devsecops.md](devsecops.md) — pipeline stages, gates, and where AI is allowed and forbidden.
8. [cloud-services.md](cloud-services.md) — which managed services, what they cost, and where the free tier stops.
9. [adr/](adr/) — decisions, each with the option rejected and why.
10. [sources.md](sources.md) — where every claim came from, and what is still unverified.
11. [../quality/tenancy-isolation-tests.md](../quality/tenancy-isolation-tests.md) — the test specification for tenant isolation (V-1).
12. [../quality/restore-rehearsal.md](../quality/restore-rehearsal.md) — the restore procedure and its ten checks.
13. [../quality/README.md](../quality/README.md) — standards adopted, and explicitly not adopted.
14. [../reviews/ai-handoff.md](../reviews/ai-handoff.md) — the brief given to outside reviewers (`../reviews/contributions/` holds their responses).

## Artifacts

| Artifact | Path | Language / format | Status |
|---|---|---|---|
| Enterprise architecture, L1-L4 | [enterprise-architecture.md](enterprise-architecture.md) | prose, tables | Draft |
| Business context, value stream | [ooad.md](ooad.md#1-scope-and-decisions) | prose, Mermaid | Draft |
| Operations, invariants, schema, API | [ooad-l4.md](ooad-l4.md) | SQL, tables | Draft |
| Context and use cases | [ooad.md](ooad.md#3-actors-and-use-cases) | Mermaid | Draft |
| Domain model | [ooad.md](ooad.md#4-domain-model) | Mermaid class diagram | Draft |
| Stakeholders and consent | [stakeholders.md](stakeholders.md) | tables, `ConsentGrant` schema | Draft |
| Rule metamodel | [ooad.md](ooad.md#5-rule-base-metamodel) | class diagram, YAML | Draft |
| Incident and plan lifecycles | [ooad.md](ooad.md#6-behaviour-models) | Mermaid state machines | Draft |
| Component and deployment view | [ooad.md](ooad.md#7-architecture) | Mermaid | Draft |
| Requirements and satisfy links | [../../model/sysml/idd-platform.sysml](../../model/sysml/idd-platform.sysml) | SysML v2 text | Draft, untested import |
| Value delivery model | [../../model/vdml/idd-value-model.xml](../../model/vdml/idd-value-model.xml) | XML (illustrative, not OMG-conformant); activities, exchanges and measures at L4 | Draft |
| Rule schema | [../../rules/schema/rule.schema.json](../../rules/schema/rule.schema.json) | JSON Schema 2020-12 | Validated in CI |
| Rule set, New York | [../../rules/NY/incident.rules.yaml](../../rules/NY/incident.rules.yaml) | YAML | Example only, deadlines TBD |
| Cloud services and cost | [cloud-services.md](cloud-services.md) | Product specification, BAA status, staged cost model | Recommendation |
| Infrastructure as code | [../../infra/terraform/](../../infra/terraform/) | Terraform module plus staging and production environments | Validated statically, never applied |
| Decisions | [adr/](adr/) | Markdown ADRs | 0001-0007 accepted |
| V&V and regression position | [../quality/](../quality/) | Markdown | Planned, not executed |

## Diagram conventions

- Diagrams are Mermaid in Markdown, so GitHub renders them and review happens in a diff. Binary diagram files are not accepted as the source of truth.
- DFDs are not native UML. They appear here as SysML-style context plus activity flows in [ooad.md](ooad.md#3-actors-and-use-cases); the classic bubble notation is deliberately not used, because it hides actor-system boundaries that a rule-based design depends on.
- Every rule in `rules/` must cite a requirement ID from the SysML model and a source in [sources.md](sources.md). A rule with no citation is removed in review.

## What is not modelled yet

- New Jersey and Pennsylvania rule sets (folders exist, content does not).
- FHIR profile mapping (`docs/architecture/fhir-mapping.md`, planned).
- BPMN process models for shift, medication and claim workflows.
- Row-level security policies and the per-table denial test suite (`docs/architecture/adr/0007-tenancy-model.md`, T-02).
- XMI exports under `model/uml/` (tool dependent, see ADR-0002).
