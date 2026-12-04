# src/

Empty by design. The repository is in the design phase: there is no product code.

When implementation starts, modules follow the seams in [docs/architecture/ooad.md](../docs/architecture/ooad.md#72-layering-and-packages):

```
core/           Person, Plan, PlanVersion, Goal, Shift, Note, Incident, Audit
rules/          RuleSet loader, evaluator, action handlers
jurisdictions/  Rule sets and form configuration per jurisdiction-programme
api/            Use-case orchestration, RBAC, person scoping
clients/        DSP PWA (offline queue), admin web
integration/    Regulator filing adapters, FHIR, clearinghouse (later)
```

`core/` must not import from `jurisdictions/`. Jurisdiction logic belongs in a rule, not a branch. A PR that adds a per-state `if` in `core/` fails review ([ADR-0003](../docs/architecture/adr/0003-jurisdiction-configuration.md)).

No real personal data in this repository, at any stage. Fixtures are synthetic.
