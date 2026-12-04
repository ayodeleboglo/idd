# Rule Base

Rules are the variable part of the product. The core is jurisdiction-neutral; obligations are not. This folder holds those obligations as data, so they can be reviewed by compliance staff and changed without a deploy ([ADR-0001](../docs/architecture/adr/0001-rule-based-architecture.md)).

## Layout

```
rules/
├── schema/rule.schema.json     # JSON Schema 2020-12; the contract
├── NY/incident.rules.yaml      # New York rules (example, all draft)
├── NJ/                         # placeholder, no rules until researched
└── PA/                         # placeholder, no rules until researched
```

One rule set per jurisdiction and programme. A rule set is a YAML file whose `ruleset` block declares jurisdiction, programme, version, status, effective dates and a named owner.

## Four action types only

`RequireField` · `NotifyParty` · `RequireApproval` · `RaiseAlert`

A rule that cannot be expressed with these is either a workflow (belongs in code) or a clinical judgement (belongs to a human). If you find yourself wanting a fifth type, the abstraction is probably wrong.

## Non-negotiable rules for writing a rule

1. **Cite a requirement.** Every rule lists `REQ-###` IDs that exist in `model/sysml/idd-platform.sysml`. CI fails otherwise.
2. **Cite a source with an honest verification label.** `verified`, `identified` or `unverified`.
3. **An active rule may not rest on an unverified source.** CI enforces this. A draft rule may.
4. **No placeholder deadlines on active rules.** `deadline: TBD` is allowed only while `status: draft`.
5. **Carry tests.** At least one `given` / `expect` pair. A rule with no test is a guess.
6. **Never guess a deadline.** A wrong deadline looks authoritative and is worse than a disabled rule.
7. **Approval is not an engineering act.** The named regulatory owner for the jurisdiction approves content; an engineer approving a rule is not sufficient.

## Lifecycle

| Status | Meaning | Runs? |
|---|---|---|
| `draft` | Written, not confirmed | No |
| `active` | Confirmed, sourced, tested, owned | Yes |
| `disabled` | Was active, suspended | No |
| `retired` | Superseded, kept for history | No |

Rules carry `effectiveFrom` / `effectiveTo` so a historical incident is judged by the rules in force on its date, not today's rules. Never delete a rule that has ever been active; retire it.

## Validation

```bash
python3 -m pip install --user jsonschema pyyaml
python3 scripts/validate_rules.py            # everything under rules/
python3 scripts/validate_rules.py rules/NY   # one jurisdiction
```

CI runs the same script on every push and pull request ([`.github/workflows/model-validate.yml`](../.github/workflows/model-validate.yml)). It checks: schema conformance, requirement IDs exist in the SysML model, unique rule IDs, no active rule on an unverified source, no active placeholder deadline, and a named owner on any active rule set.

## Adding a jurisdiction

1. Read the primary regulation. Not a vendor summary, not a blog post.
2. Add rows to [`docs/compliance/regulatory-matrix.md`](../docs/compliance/regulatory-matrix.md).
3. Create `rules/<XX>/<topic>.rules.yaml` from the schema.
4. Name an owner in the rule set, and record them here.
5. Keep every rule `draft` until the agency's compliance team signs off.
6. If this requires a code change, the design has failed ([ADR-0003](../docs/architecture/adr/0003-jurisdiction-configuration.md)).

## Regulatory owners

| Jurisdiction | Owner | Status |
|---|---|---|
| US-NY | unassigned | Blocking activation of any NY rule |
| US-NJ | unassigned | No rules written |
| US-PA | unassigned | No rules written |
