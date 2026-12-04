# Tenancy Isolation Test Specification

> **Status:** specification, not implementation. Nothing here has been executed.
> **Integrity level:** V-1 (see [vv-plan.md](vv-plan.md)). A failure here is not a bug class; it is a reportable breach with a person's name attached.
> **Decision:** pooled tenancy with row-level security ([ADR-0007](../architecture/adr/0007-tenancy-model.md)).
> **Environment:** the Cloud SQL instance is specified in [infra/terraform/modules/cloud-sql](../../infra/terraform/modules/cloud-sql). RLS is owned by migrations, not by Terraform, because it must travel with the schema.

## 1. What is being tested

The claim is: **no request, job, export or query executed on behalf of tenant A can read, write or infer the existence of tenant B's data.**

That claim has three independent defences and each is tested separately, because they fail independently:

1. **PostgreSQL row-level security** — the database refuses rows outside `app.tenant_id`.
2. **Application scoping** — every repository query carries the tenant, so a correct database is never the only thing standing between two agencies.
3. **Routing** — a silo tenant's connection resolves to its own database, and never silently falls back to the pooled one.

Testing only the application layer proves nothing about the database. Testing only the database proves nothing about the export job someone wrote at 2am.

## 2. Threat model

| ID | Failure | Caught at |
|---|---|---|
| T-01 | A query omits the tenant predicate | L1, L2 |
| T-02 | The tenant is taken from the request body or a query parameter instead of the verified token | L2 |
| T-03 | No tenant in context: a query returns all rows instead of none | L1 |
| T-04 | The application connects as the table owner, or a role with `BYPASSRLS`, silently bypassing every policy | L0 |
| T-05 | A cross-tenant foreign key: an incident in tenant A referencing a person in tenant B | L1 |
| T-06 | An export, report, CSV job or warehouse sync reads across tenants because it runs as a privileged role | L2, L3 |
| T-07 | A silo router fails and falls back to the pooled database | L4 |
| T-08 | A background job or queue consumer loses tenant context between retries | L3 |
| T-09 | A signed object URL or attachment path is guessable across tenants | L2 |
| T-10 | A list endpoint leaks existence through counts, 403 versus 404, or ordering | L2 |
| T-11 | A view or materialised view reads as its owner and bypasses RLS | L0 |
| T-12 | Session state leaks between requests because the pool reuses a connection with `SET` rather than `SET LOCAL` | L1, L3 |

## 3. Policy pattern the tests assume

Every tenant-owned table:

```sql
-- tenant_id is mandatory and immutable in practice
tenant_id uuid NOT NULL REFERENCES tenant (id);

ALTER TABLE incident ENABLE ROW LEVEL SECURITY;
ALTER TABLE incident FORCE ROW LEVEL SECURITY;  -- owner does not get a free pass

CREATE POLICY tenant_isolation ON incident
  USING (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);
```

Three details that decide whether any of this works:

- **`FORCE ROW LEVEL SECURITY` is not optional.** Without it the table owner bypasses every policy, and migrations usually run as the owner.
- **`current_setting(..., true)` returns null when unset, and `tenant_id = null` is null, which is not true.** Unset context therefore yields zero rows: the system fails closed. A test asserts that, because "fails closed" is a property people assume rather than verify.
- **`SET LOCAL` inside the transaction, never `SET`.** A pooled connection that keeps `app.tenant_id` after the request hands tenant A's context to the next request. `DISCARD ALL` on return to the pool, or a transaction-scoped setting, prevents it.

Tenant is set from the verified token only, in one place, before any repository call. If a second place ever sets it, that is the defect.

## 4. Test levels

| Level | Scope | Method | Gate |
|---|---|---|---|
| **L0 Schema conformance** | Catalogue, not behaviour | SQL over `pg_class`, `pg_policies`, `pg_roles`: every table with a `tenant_id` has RLS enabled *and* forced; every table without one is on an explicit allowlist; no application role has `rolbypassrls`; no view lacks `security_invoker`; no materialised view over tenant data | CI, every migration |
| **L1 Policy unit** | Database only, no application | Two-tenant fixture; for each table and each verb, assert allow-own and deny-other; assert deny-when-unset; assert an `UPDATE` cannot move a row to another tenant; assert `DELETE` is scoped; assert cross-tenant FK insert fails | CI, every PR touching schema |
| **L2 API integration** | Application + database | Token for tenant A against tenant B identifiers for read, list, update, delete, export, attachment; assert no rows, no counts, no existence signals; assert the denial is logged as a security event | CI, every PR touching API |
| **L3 Async and scheduled** | Workers, queues, sweeps | Job payload naming tenant B processed under tenant A context must fail and not retry into success; deadline sweep must iterate tenants explicitly rather than querying globally; context must be re-established per retry, not inherited | CI |
| **L4 Routing** | Silo resolver | Resolver returns the silo DSN for a silo tenant; unknown or failed resolution raises rather than defaulting to pooled; schema parity check between pooled and silo databases | CI + pre-pilot checklist |
| **L5 Adversarial, ongoing** | Whole system | Canary tenant with sentinel values; scan every response, export, log line and error message for the sentinel; property-based random query corpus; quarterly manual attempt | Scheduled + manual |

## 5. Fixtures

- **Three tenants minimum:** A (populated), B (populated), C (empty). C catches "returns everything when there is nothing to filter".
- **Sentinel values:** distinctive strings and UUIDs in tenant B's records, chosen to be greppable in responses and logs. Never realistic names.
- **Two roles:** `app_rw` (non-owner, no `BYPASSRLS`, used by the application under test) and `migrator` (owner, used only to apply migrations). Tests that run as the owner prove nothing and must fail the suite if they do — assert `current_user`.
- **Synthetic only.** No production dump ever enters a test fixture; that is how a test suite becomes a breach.

## 6. Harness

- pytest with a containerised PostgreSQL of the same major version as production (currently 16), migrations applied from zero.
- One transaction per test; `SET LOCAL app.tenant_id` as the first statement; rollback at the end.
- A session-level assertion that `row_security` is on and the connection is not the owner, so a misconfigured harness cannot quietly pass.
- Denials assert *zero rows*, not an exception. An exception is a different failure mode and often a leak in the error message.

## 7. Exit criteria

1. L0 passes on a fresh database built only from migrations.
2. Every tenant-owned table has an L1 allow/deny test for `SELECT`, `INSERT`, `UPDATE`, `DELETE`.
3. L1 proves unset context returns zero rows.
4. L2 proves cross-tenant reads, lists, exports and attachments return nothing, with no existence signal.
5. L3 proves a mislabelled job fails closed and does not succeed on retry.
6. L4 proves routing fails closed.
7. L5 canary scan finds the sentinel zero times across responses, exports and logs.
8. Evidence retained per [vv-plan.md](vv-plan.md): test ID, requirement, result, date.

## 8. Anti-patterns the suite must explicitly test against

| Anti-pattern | Why it defeats the design |
|---|---|
| Application connects as owner | `FORCE RLS` is the only thing that saves it; test T-04 exists because this is the default mistake |
| `SET` instead of `SET LOCAL` | Leaks one tenant's context to the next request on a pooled connection |
| Tenant from request body | Turns an authorisation bug into a one-line exploit |
| Disabling RLS "for the report" | Reports are exactly where cross-tenant aggregation happens |
| Materialised views over tenant data | RLS does not apply to the materialised result; it is a copy made by the owner |
| `security_invoker` omitted on views | Views read as their owner by default before PostgreSQL 15 semantics are set |
| Broad `GRANT SELECT` to an analytics role | A second path around every policy |
| Existence checks before authorisation | `403` for existing, `404` for missing, is an enumeration oracle |

## 9. Execution log

The first real execution of any part of this specification, recorded because "specified" and "run" are different claims.

| Date | Scope | Result | Notes |
|---|---|---|---|
| 2026-12-04 | L0 and L1 against `person` and `plan_version` | **Pass** | [0002_rls_person_plan_version.sql](../../db/migrations/0002_rls_person_plan_version.sql) applied to a local PostgreSQL **18.6** instance; `db/tests/rls_person_plan_version.sql` ran with `ON_ERROR_STOP`; both tables report `relrowsecurity` and `relforcerowsecurity` true |
| 2026-12-04 | Negative control | **Pass** | Disabling RLS on `person` made the suite fail with "expected exactly 1 visible row, saw 2", then re-enabling restored green. A suite that cannot fail is not evidence |
| 2026-12-04 | Version parity | **Pass on 16** | `.github/workflows/db.yml` applies the fixture, the migration and the suite to a PostgreSQL 16 service container, then disables RLS and requires the suite to fail. Green. The 18.6 local run and the 16 CI run now agree |
| 2026-12-04 | `consent_grant` (C-01..C-12) | **Pass** | [0003_consent_grant.sql](../../db/migrations/0003_consent_grant.sql) and [rls_consent_grant.sql](../../db/tests/rls_consent_grant.sql) on PostgreSQL 18.6, then PostgreSQL 16 in CI. Includes the negative control: disabling RLS makes C-01 fail with "expected 2 visible rows, saw 3" |
| 2026-12-04 | L2-L5 | **Not run** | No API, no worker, no silo router exists |
| 2026-12-04 | Managed-instance behaviour | **Not run** | Cloud SQL role setup (`cloudsqlsuperuser`), connection pooling and `DISCARD ALL` behaviour are untested (CS-01) |

What the local run did prove: the policy expression fails closed when context is unset, `WITH CHECK` blocks cross-tenant writes, the tenant-immutability and plan-freeze triggers fire, and `app_rw` cannot delete. What it did not prove: anything about the managed service, the application, or another tenant's real query patterns.

## 10. Open items

| ID | Item |
|---|---|
| R-01 | Performance cost of RLS on the busiest tables, measured before pilot rather than assumed |
| R-02 | Whether the analytics path reads through a role with a deliberately scoped cross-tenant policy and full audit, or through a separate warehouse with no PHI |
| R-03 | Who owns the L5 quarterly attempt, and whether it is internal or independent |
| R-04 | Silo schema parity check: migration ordering guarantees for dedicated databases |
