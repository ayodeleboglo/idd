# ADR-0004: Modular monolith with append-only plan history

- **Status:** Accepted
- **Date:** 2026-12-04
- **Related:** [../ooad.md](../ooad.md#4-domain-model)

## Context

The domain has clearly separable areas (people and plans, scheduling, documentation, incidents, medication, billing), but they share one hard constraint: every record must be attributable to a person, a shift and a jurisdiction, and every change must be auditable. The team is small, the product has no users yet, and there is no operational team to run distributed systems.

At the same time, plan integrity is not negotiable. Behaviour support plans and medical plans carry consent and approval status; regulators and courts may read them years later. Editing an approved plan in place destroys the record of what staff were actually following on a given date.

## Decision

Build a **modular monolith**: one deployable, strict module boundaries by domain, one PostgreSQL database, one migration history. Plan records are **append-only and versioned** — an edit creates a new `PlanVersion`; approved versions are never mutated. Corrections are new versions or annotations, never in-place overwrites.

## Options considered and rejected

| Option | Why rejected |
|---|---|
| Microservices per domain | Operational cost with no scaling need; distributed transactions across person, shift and billing would be worse, not better |
| In-place plan editing with an audit log | An audit log proves a change happened; it does not reconstruct the document staff followed. Regulators ask the second question |
| Event sourcing as the system of record | Correct in spirit, disproportionate in cost for a first product; versioned aggregate rows give most of the benefit |
| Document store for plans | Plans need relational constraints (approval gates, effective dates, person linkage) and cross-plan queries |

## Consequences

- Module boundaries must be enforced in review and, ideally, by static analysis; otherwise the monolith rots into a ball of mud.
- Plan versioning costs storage and UI complexity: users must see "the plan in force on the date of this note", not simply "the current plan".
- Reporting must query versions, not just current rows; reporting views are a design task, not an afterthought.
- Migration to services later remains possible along existing module seams, so this is a reversible decision.

## Review trigger

Revisit if the monolith's release cadence blocks a module, or if a module needs independent scaling by an order of magnitude.
