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

## The silo exception, in detail

"Silo on demand" is easy to say and easy to get wrong. This is what it actually obliges.

### What qualifies a tenant for a silo

Any one of these, and only these:

1. A contract or regulator requires physical separation, in writing.
2. A data-residency requirement the pooled region cannot meet.
3. A tenant whose load would degrade every other tenant (a noisy neighbour that cannot be tamed with limits).
4. A tenant taking on a self-hosted or single-tenant deployment because it will not accept shared infrastructure.

"It might be safer" is not a criterion. Pooled with forced RLS is safe by construction and tested; silo is a commercial concession, not a security upgrade to be handed out for reassurance.

### What a silo does and does not change

| Aspect | Pooled | Silo |
|---|---|---|
| Schema | Shared | **Identical** — one migration path, no fork |
| Migrations | One database | N databases, one ordered run, parity check |
| Restore | Whole database, or logical per-tenant export | Whole database = one tenant; the strongest restore story |
| Cost | Shared instance | A dedicated instance per tenant ([cloud-services.md](../cloud-services.md)) |
| Isolation | RLS enforced by the database plus application scoping | Physical, plus the same RLS policies as defence in depth |
| Rule sets | Shared, configured per tenant | Same, unless the tenant pins versions (T-03) |
| Cross-tenant reporting | A `GROUP BY tenant_id` | Explicit export into the warehouse |

A silo tenant keeps `tenant_id` and keeps RLS. Removing them because "there is only one tenant here" is how a silo database becomes the prototype for a pooled one that leaks.

### Provisioning sequence

1. Tenant row with `mode = 'SILO'` and `region`, before any record exists (P-12).
2. Instance from the same module, same schema, same policies ([infra/terraform/modules/cloud-sql](../../../infra/terraform/modules/cloud-sql)).
3. Migrations applied from zero; schema parity checked against pooled (L4 routing test).
4. Connection resolver entry written; resolution failure must raise, never fall back to pooled.
5. Isolation suite run against the silo; a green pooled suite says nothing about this database.
6. Rehearsal restore before the first real record, per [restore-rehearsal.md](../../quality/restore-rehearsal.md).

### What silo costs the product

- **Migration fan-out becomes real.** At three silos it is three runs; at twenty it is an orchestration problem that needs a migration runner with per-database status, not a script.
- **Backups and restores multiply**, each requiring a rehearsal, not just a policy.
- **Analytics fragments.** Anything cross-tenant needs an explicit export, which is also the reason cross-tenant analytics must never be a live query in a silo world.
- **Support gets harder**: a bug report needs the tenant's database identified before it can be reproduced.

### Exit path

A silo can return to pooled: export by tenant, import, run the isolation suite, flip the resolver, keep the silo read-only for a retention window, then decommission. This path must be rehearsed before the first silo is sold, not designed after a customer asks to leave.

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
