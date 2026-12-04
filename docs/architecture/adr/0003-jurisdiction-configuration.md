# ADR-0003: Jurisdiction and programme as first-class configuration

- **Status:** Accepted
- **Date:** 2026-12-04
- **Related:** [../ooad.md](../ooad.md#5-rule-base-metamodel), [../../rules/README.md](../../../rules/README.md)

## Context

The design claim is that the product is globally relevant. A claim like that is only testable if adding a jurisdiction is a bounded, observable act. The case study agency already spans New York, New Jersey and Pennsylvania, so domestic multi-jurisdiction is not hypothetical.

## Decision

Model `Jurisdiction` (country, state, regulator) and `Program` (service type: residential, day habilitation, supported living, in-home) as data, not code. A rule set binds to one or more jurisdiction-programme pairs. A person's service is bound to one pair, and incidents, plans and claims inherit that binding.

Scope for validation: design the general architecture globally, validate against NY, NJ and PA, then demonstrate a fourth jurisdiction — ideally non-US — added **by configuration only, with no code change**. That demonstration is the acceptance test.

## Options considered and rejected

| Option | Why rejected |
|---|---|
| Jurisdiction implied by deployment (one install per state) | Contradicts a single multi-jurisdiction product; blocks agencies operating across state lines |
| Jurisdiction inferred from the person's address | Address is not service location; day habilitation happens in the community, and funding follows the waiver, not the postcode |
| Global default rules with state overrides in code | Overrides become invisible and untested; see ADR-0001 |

## Consequences

- Every rule, form and deadline is addressable by jurisdiction; nothing is implicitly national.
- The demo "add a fourth jurisdiction by configuration" becomes a release gate, not a marketing line.
- Requires discipline: any PR that adds a jurisdiction-specific `if` in application code must fail review. Mitigation: a lint rule or review checklist item.
- Multi-jurisdiction agencies can serve one person under two programmes, so plan and incident records must record which jurisdiction-programme pair they belong to.
