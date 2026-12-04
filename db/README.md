# Database

SQL that must be reviewable in a diff: migrations and the tests that prove them.

```
db/
├── migrations/
│   ├── 0002_rls_person_plan_version.sql   # forced RLS, immutability, plan freeze
│   └── 0003_consent_grant.sql             # scoped grants, assent, lifecycle guard
└── tests/
    ├── fixtures/core_subset.sql            # tenant/person/plan/plan_version only
    ├── rls_person_plan_version.sql         # T-02..T-09
    └── rls_consent_grant.sql               # C-01..C-12
```

`0001` does not exist yet — the core schema is specified in [ooad-l4.md](../docs/architecture/ooad-l4.md) §3 but not yet generated as a migration, so the fixture stands in for it. That is a known gap, not a design choice.

## Running

Local:

```bash
createdb iddtest
psql -d iddtest -v ON_ERROR_STOP=1 -f db/tests/fixtures/core_subset.sql
psql -d iddtest -v ON_ERROR_STOP=1 -f db/migrations/0002_rls_person_plan_version.sql
psql -d iddtest -v ON_ERROR_STOP=1 -f db/migrations/0003_consent_grant.sql
psql -d iddtest -v ON_ERROR_STOP=1 -f db/tests/rls_person_plan_version.sql
psql -d iddtest -v ON_ERROR_STOP=1 -f db/tests/rls_consent_grant.sql
```

CI runs the same three steps against a PostgreSQL 16 service container (`.github/workflows/db.yml`).

## Conventions

- Every tenant-owned table gets `ENABLE` **and** `FORCE ROW LEVEL SECURITY`; without `FORCE`, the owner silently bypasses every policy.
- Policies read `nullif(current_setting('app.tenant_id', true), '')::uuid`, so unset context yields zero rows rather than an error or all rows.
- The application role is never the owner and never has `BYPASSRLS`; the migration asserts this rather than trusting it.
- Migrations are idempotent: re-running must not fail and must not widen access.
- Consent is write-once where it matters: subject, scope and basis cannot be edited after insert. A change of mind is a new grant or a withdrawal, never an UPDATE that rewrites history.
- A migration that touches a tenant table without a policy is a defect, and the isolation suite is expected to fail it.

## The export trap

Forced RLS breaks `pg_dump` for a non-superuser owner: it fails with "query would be affected by row-level security policy". The dangerous fix is `--enable-row-security`, which makes the error disappear and silently exports zero rows (or one tenant's rows). Exports need an audited `BYPASSRLS` role and a row-count assertion, not a flag. Measured evidence in [restore-rehearsal.md](../docs/quality/restore-rehearsal.md) §5.6.
