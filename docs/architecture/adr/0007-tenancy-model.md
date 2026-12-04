# ADR-0007: Tenancy — pooled by default, silo on demand

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Owner
- **Related:** [ADR-0004](0004-modular-monolith.md), [ADR-0006](0006-hosting-and-phi-boundary.md), [../cloud-services.md](../cloud-services.md)

## Context

The question that prompted this ADR was "can we have one schema for development and one per client that signs up". Those are two different things wearing the same word, and separating them is most of the decision:

- **Development versus production** is an *environment* question. Different data, different credentials, ideally different cloud projects.
- **Client versus client** is a *tenancy* question. Different agencies sharing one product, and the requirement that agency A never sees agency B.

Treating them as one question produces the classic mistake: a schema per client inside one database, which feels like isolation, is not a security boundary, and multiplies every migration by the number of clients.

The business shape matters here. These are agencies, not individuals: dozens of agencies at most in the medium term, each with dozens to hundreds of people served, each already carrying contractual and regulatory expectations about where their data lives. Some will ask "is our data separate from other agencies'". That question has to have an answer that is true.

## Decision

**Pooled by default. Silo on demand. Environments always separate.**

1. **Environments are separate projects and separate databases**: development, staging, production. No shared database across environments, no shared credentials. Dev and staging hold synthetic data only ([ADR-0006](0006-hosting-and-phi-boundary.md)).
2. **Tenants are pooled in one schema** by default: a `tenant_id` on every tenant-owned row, PostgreSQL row-level security enforcing it at the database, and every query scoped by the application *as well* — belt and braces, because RLS misconfiguration is silent.
3. **Silo is a paid or contractual option, not a separate product**: a tenant that requires physical separation gets its own database (same schema, same migrations), routed by a per-tenant connection resolver. This is only possible because `tenant_id` exists everywhere and nothing assumes a single database.
4. **Schema-per-tenant inside one database is rejected as the default** (see below). It remains technically available for a single-tenant deployment if an agency insists on self-hosting.
5. **Tenant is a domain concept, not just an infrastructure label.** `Tenant` (agency) owns `JurisdictionBinding`, staff roles, rule set activation, and the audit trail. A person belongs to one tenant; if an agency operates in three states, that is one tenant with three jurisdiction bindings.

## Why not schema-per-tenant as the default

| Claim | Reality |
|---|---|
| "It isolates clients" | It does not. One shared connection with the wrong `search_path`, or one missed `SET search_path`, reads the wrong client's data. RLS with `tenant_id` is a boundary the database enforces on every query regardless of application code |
| "Migrations are simpler" | A migration must apply to N schemas in order, idempotently, with rollback per schema. At 40 tenants that is 40 chances to half-apply a migration |
| "Restore per client is easy" | Only with a database per client, not a schema per client. A schema-level restore is manual and error-prone |
| "Reporting is unaffected" | Cross-tenant reporting must union N schemas dynamically; pooled it is a `GROUP BY tenant_id` |
| "Performance isolates" | Shared buffers and connection slots are not partitioned by schema. Real isolation is a separate instance |
| "It scales" | Each schema multiplies catalogue size, migration time and connection setup cost. It scales to tens, painfully, not to hundreds |

Schema-per-tenant is a real pattern with real users; it is a poor default for a small team whose dominant risk is a cross-tenant leak, not noisy neighbours.

## Why not database-per-tenant as the default

Honest: for a handful of agencies this is affordable and gives the strongest isolation and per-tenant restore. The reasons it is not the default are cost per idle tenant (a managed instance each, at roughly the prices in [cloud-services.md](../cloud-services.md)), migration orchestration across N instances, and cross-tenant product analytics becoming a data-warehouse problem on day one. Silo-on-demand gets the same benefit for the agencies that actually require it, without paying for it on every tenant.

## Consequences

- **Good:** one migration path, one reporting query, one backup policy for the default case.
- **Good:** the isolation answer to a prospective agency is concrete three ways: RLS enforced by the database, application scoping, and a paid silo option.
- **Good:** a cross-tenant leak becomes a *testable* property: a test that a token scoped to tenant A cannot read tenant B must exist before any pilot.
- **Bad:** RLS is easy to get subtly wrong. Mitigation: a policy on every tenant-owned table, a test suite that asserts denial per table, and a migration check that fails if a new table lacks a policy.
- **Bad:** a pooled database means one bad query can affect every tenant. Mitigation: statement timeouts, per-tenant rate limits, and a path to silo for the agencies that cannot accept shared fate.
- **Bad:** the connection resolver and `tenant_id` discipline are permanent obligations. A new table without `tenant_id` is a defect, not a shortcut.

## Review trigger

Revisit if any tenant requires a data residency the pooled region cannot meet, if a single tenant exceeds roughly a third of total load, or if a contract requires physical separation for more than a few tenants — at which point database-per-tenant becomes the cheaper default.

## Open items

| ID | Item |
|---|---|
| T-01 | Decide the tenant identity path: token claim carrying `tenant_id`, plus server-side verification per request |
| T-02 | ~~Write the RLS test suite shape before the first tenant table exists~~ **Specified 2026-12-04:** [../../quality/tenancy-isolation-tests.md](../../quality/tenancy-isolation-tests.md) — six test levels, threat model, fixtures, exit criteria |
| T-03 | Decide whether a silo tenant shares the same rule-set versions or pins its own |
| T-04 | Confirm with a prospective agency whether "our own database" is a real requirement or a reassurance question |
