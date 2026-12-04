# ADR-0001: Rule-based architecture with a jurisdiction-neutral core

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Product Owner, Engineering Lead (design phase)
- **Related:** [ooad.md](../ooad.md#5-rule-base-metamodel), [../../rules/README.md](../../../rules/README.md)

## Context

The product must serve IDD providers in different US states and, in time, other countries. The variability is not in the domain entities — a person, a plan, a shift, an incident and a note exist everywhere — but in the obligations attached to them: what counts as a reportable incident, who must be told and how fast, which plan fields are mandatory, who must approve a behavior support plan, what documentation an authorization requires before a claim is payable.

Hardcoding those obligations per jurisdiction produces a fork per state, and a fork per state is the failure mode this project exists to avoid. A case study agency operating in three states already implies three regulatory regimes.

## Decision

Split the system into three layers:

1. **Core** — jurisdiction-neutral entities (Person, Plan, PlanVersion, Goal, Task, Shift, Note, Incident, Outcome) with stable identity and append-only history.
2. **Rule base** — declarative rule sets per jurisdiction and program, versioned like clinical records, each rule citing a source regulation and a requirement ID.
3. **Configuration** — forms, checklists and UI generated from rules and plans rather than coded per state.

Rules are evaluated to *prompt, require, notify and escalate*. They do not decide clinical matters.

## Options considered and rejected

| Option | Why rejected |
|---|---|
| One codebase per state | Duplicate defect surface, no shared fixes, three diverging products within a year |
| Single hardcoded rule set with configuration flags | Flag count grows quadratically; behaviour becomes untestable and unauditable |
| Rules in code reviewed by engineers only | Regulatory interpretation is not an engineering decision; changes need a compliance reviewer, not a deploy |
| Runtime-editable rules in a UI | Untested rule edits silently change legal obligations; review must happen before activation, in Git |
| No rules engine, human checklists only | Loses the notification deadlines and approval gates that regulators actually inspect |

## Consequences

- **Good:** adding a jurisdiction becomes a rule set plus a configuration set, which is testable — this is the concrete test of the "globally relevant" claim. Rule changes are reviewable as diffs with citations. Compliance staff, not only engineers, can review behaviour.
- **Good:** rules carry effective dates, so historical incidents are judged by the rules in force at the time.
- **Bad:** rule bases grow into maintenance burdens and can conflict. Mitigation: a named regulatory owner per jurisdiction, conflict checks in CI, and a rule count budget reviewed quarterly.
- **Bad:** rules written from a misread regulation fail silently and look correct. Mitigation: every rule cites a source with a verification status; unverified rules ship disabled.
- **Bad:** a rule engine can never replace local legal review. Mitigation: states, countries and programmes are added only with a documented compliance sign-off, not by a contributor alone.

## Review trigger

Revisit if any single jurisdiction needs more than roughly 150 active rules, or if two jurisdictions' rules conflict in a way the current precedence model cannot express.
