# Restore Rehearsal: Staging Cloud SQL

> **Status:** plan, **not executed**. Attempted on 2026-12-04 and blocked: no staging instance exists because Terraform has never been applied, and the environment used to write this has no Google Cloud credentials or `gcloud`.
>
> **What exists instead:** an executable drill, [infra/scripts/restore-rehearsal.sh](../../infra/scripts/restore-rehearsal.sh), which refuses to run against anything not named `staging`, never restores over the source, and writes an evidence log. It has been syntax-checked and its guard exercised; it has not restored anything.
> **Scope:** the staging instance defined in [infra/terraform/envs/staging](../../infra/terraform/envs/staging).
> **Why staging first:** staging holds synthetic data, so a botched rehearsal costs a rebuild and an afternoon, not a breach notification. The procedure is identical for production; only the consequences differ, which is exactly why it is rehearsed here first.

## 1. What a restore rehearsal is for

A backup that has never been restored is a belief. Cloud SQL will tell you a backup succeeded; it will not tell you that the restored database still has row-level security enforced, that the application can boot against it, that the audit trail is intact, or that it took four hours rather than the twenty minutes someone assumed in a meeting.

Four things are being proved, in this order:

1. **The backup exists and is restorable** — not the same statement.
2. **The restored database is still safe** — RLS policies, grants and triggers survive a restore. This is the one people skip, and the one that turns a restore into a second incident.
3. **The application works against it** — migrations, connection strings, secrets.
4. **It takes the time we claim** — measured, not estimated, because the number goes in a customer conversation.

## 2. What this does not prove

Stated plainly so nobody over-claims after a green run:

- It is not a disaster-recovery test for region loss, and it is not an HA failover test. Those need a separate drill with a stated RTO.
- It does not prove production performance; staging is shared-core and small.
- It does not exercise a real BAA-covered environment, because staging is synthetic.
- It does not test a tenant-level restore, except in the silo variant (§6), which is the only case where that is even meaningful.

## 3. Objectives

| Objective | Staging target | Production target (for later) |
|---|---|---|
| **RPO** — acceptable data loss | 24 hours is fine; synthetic | Set by the agency, likely 1 hour with PITR |
| **RTO** — time to usable database | Prove the procedure; time it | Under 4 hours, decided with the agency |
| Backup retention | 7 days | 14 days |
| PITR window | On | On, with the retention that implies |

These are rehearsal objectives, not promises to a customer. A number is only quotable after §7 has been run and recorded.

## 4. Preconditions

- [ ] Staging instance exists and has at least one automated backup ([module defaults](../../infra/terraform/modules/cloud-sql/main.tf)).
- [ ] A rehearsal project or an isolated target instance name is agreed, so the restore cannot collide with the live staging instance.
- [ ] Billing budget alert exists. A restore creates a second instance, and forgotten instances are the classic cloud bill surprise.
- [ ] The person running the drill has `cloudsql.admin` on the target and read access to the source backups.
- [ ] The application's current migration version is recorded, so the restored database can be compared.
- [ ] A ticket exists to record evidence; a drill with no record is a rumour.

## 5. Procedure

### 5.1 Record the baseline

```bash
gcloud sql instances describe idd-staging-pg \
  --project="$STAGING_PROJECT" --format='value(state,databaseVersion,settings[0].tier)'

gcloud sql backups list --instance=idd-staging-pg \
  --project="$STAGING_PROJECT" --limit=5 \
  --format='table(id,windowStartTime,status,type)'
```

Record: instance state, the chosen backup id, its window, and the current migration version. **The backup id goes in the evidence table** — a rehearsal without a backup id cannot be repeated.

### 5.2 Restore into an isolated instance

Cloud SQL restores a backup into a target instance; it does not restore over the source. That is a feature: the live staging database is never at risk.

```bash
# Target instance, same shape, created empty and explicitly labelled as a rehearsal
gcloud sql instances create idd-restore-rehearsal \
  --project="$STAGING_PROJECT" --region="$REGION" \
  --database-version=POSTGRES_16 --tier=db-g1-small \
  --no-assign-ip --network="projects/$STAGING_PROJECT/global/networks/idd-staging-vpc"

gcloud sql backups restore "$BACKUP_ID" \
  --restore-instance=idd-restore-rehearsal \
  --backup-instance=idd-staging-pg \
  --project="$STAGING_PROJECT"
```

Start a stopwatch at the `restore` command. The number that matters is wall-clock time until §5.3 step 1 passes, not until the command returns.

### 5.3 Verify the restore, in this order

Each step answers a question that a green restore command does not.

| # | Check | Command or assertion | Pass condition |
|---|---|---|---|
| 1 | Database reachable | Connect over the private IP from inside the VPC | Connection succeeds over TLS, no public path |
| 2 | Schema version | Compare `schema_migrations` (or equivalent) to §5.1 | Identical |
| 3 | **RLS still enforced** | `SELECT relname, relrowsecurity, relforcerowsecurity FROM pg_class WHERE relkind='r' AND relname IN (...)` | Every tenant-owned table shows `true, true` |
| 4 | Policies survived | `SELECT tablename, policyname, cmd FROM pg_policies WHERE schemaname='public'` | Every table has `tenant_isolation`; count matches the pre-restore count |
| 5 | **Triggers survived** | `SELECT tgname FROM pg_trigger WHERE NOT tgisinternal` | Append-only, tenant-immutable and version-guard triggers present |
| 6 | Grantee state | `SELECT grantee, privilege_type FROM information_schema.role_table_grants WHERE table_name='plan_version'` | No `UPDATE` to the app role on approved rows; no `BYPASSRLS` role introduced |
| 7 | Data presence | Row counts for person, plan, plan_version, incident, audit_entry | Non-zero and consistent with the source at backup time |
| 8 | Cross-tenant denial | Run the L1 isolation suite against the restored instance | Zero rows cross-tenant; unset context returns zero |
| 9 | Application boot | Point the API at the restored instance, run migrations in check mode | Boots, no pending migrations, `/health` green |
| 10 | Audit continuity | Latest `audit_entry` timestamp versus backup window | Within the window; no gap at the boundary |

Step 3-6 are the ones that make this a security rehearsal rather than an availability rehearsal. A restore that brings data back without its policies has restored a leak.

### 5.4 PITR drill

At least once, restore to a point in time rather than to a backup, because the mechanism differs:

```bash
gcloud sql instances clone idd-staging-pg idd-pitr-rehearsal \
  --point-in-time="$TIMESTAMP" --project="$STAGING_PROJECT"
```

Pick a timestamp deliberately *inside* a known write, for example immediately after a seeded incident, and assert that the incident exists and the later one does not. A PITR restore that lands before the write proves the clock works, not the recovery.

### 5.5 Tear down, and record

```bash
gcloud sql instances delete idd-restore-rehearsal --project="$STAGING_PROJECT"
```

Delete the instance the same day. Record in the evidence table: backup id, start and end times, each check's result, the person, and anything that surprised them. "Surprised" is the most valuable column and the one people omit.

## 5.6 A trap worth knowing before the drill

Measured locally on 2026-12-04, not assumed:

| Attempt | Result |
|---|---|
| `pg_dump -U <non-superuser owner> -t person` | **Fails loudly**: `query would be affected by row-level security policy for table "person"`, non-zero exit. `pg_dump` sets `row_security = off`, and PostgreSQL refuses rather than export a filtered table |
| Same dump with `--enable-row-security` | **Exits 0 and exports zero rows**, silently, because no tenant context is set |
| Same dump as superuser | 2 of 2 rows exported |

So the danger is not the default: it fails, loudly, which is the right failure. The danger is the plausible-looking fix. `--enable-row-security` is exactly what a search result or an error message hint suggests, it makes the error go away, and it produces an empty or single-tenant file that looks like a successful backup.

Consequences:

- Export and warehouse-sync jobs use a dedicated `BYPASSRLS` role, logged and reviewed. That is a real privilege and should look like one.
- Any script that dumps tenant tables must assert a row count against the source before it reports success. An exit code is not evidence.
- Cloud SQL automated backups are taken below the role layer, so this affects exports and copies, not the backups the drill restores.

This corrects an earlier claim in this repository that the default dump silently returns zero rows. It does not; it errors. The silent case requires the flag.

## 6. Silo variant

Only meaningful for a dedicated-database tenant ([ADR-0007](../architecture/adr/0007-tenancy-model.md)), and worth rehearsing before the first silo is sold:

1. Restore the tenant's whole instance — this is the strongest restore story the product has, and the reason some agencies will pay for a silo.
2. Confirm the resolver points the tenant at the restored instance and raises rather than falling back to pooled.
3. Run the isolation suite against it; a green pooled suite proves nothing here.
4. Separately rehearse a **logical export of one tenant from a pooled database** (`pg_dump` scoped by tenant or an application export), because that is what an exit request looks like. A restore is not an export, and a customer leaving is not an outage.

## 7. Schedule and triggers

| Trigger | Rehearsal |
|---|---|
| Before the first pilot record | Full backup restore, §5.1-§5.5 |
| Before production go-live | Repeat in the production project, under the BAA, with the real RTO |
| Quarterly | Full drill, rotating who runs it — a procedure only one person can execute is not a procedure |
| After a schema or policy migration | L1 isolation suite against a restored copy; no schedule change needed if green |
| After any provider or tier change | Full drill; restore behaviour is not guaranteed across shape changes |
| Before the first silo contract | Silo variant §6 |

## 8. Evidence record

One row per rehearsal, kept in the repository or a linked ticket — not a personal drive.

| Field | Example |
|---|---|
| Date and operator | 2026-12-04, owner |
| Result | **NOT RUN — blocked**: no staging instance exists (Terraform never applied); no GCP credentials in the authoring environment |
| Environment | staging |
| Backup id and window | `1234567890`, 2026-12-04T03:00Z |
| Restore method | backup / PITR / clone |
| Time to §5.3 step 1 pass | **measured** |
| RLS checks (3-6) | pass / fail, with the query output |
| Isolation suite | pass / fail, count of tests |
| Application boot | pass / fail |
| Surprises | free text |
| Follow-up actions | ticket references |

## 9. Failure handling

If a check fails, the rehearsal has succeeded at its job. Do not delete the instance until the failure is understood and recorded: a restored copy that lost its RLS policies is evidence, and destroying it destroys the only proof.

| Failure | Response |
|---|---|
| Policies missing after restore | Treat as a production-blocking defect: the backup mechanism does not preserve the security posture, and every restore to date would have leaked |
| Application cannot boot | Usually grants or connection string; record which, because it predicts the production restore |
| Restore slower than the target RTO | Re-measure with a larger tier before changing the promise; do not change the promise to match an untuned rehearsal |
| Backup missing or unlisted | Escalate immediately; a retention configuration that drops backups silently is worse than none |

## 10. Local procedural dry run, 2026-12-04

Not the Cloud SQL rehearsal. No Cloud SQL instance exists. This ran the procedure's *checks* against a local PostgreSQL 18.6 instance to prove the checks themselves work, and to measure the small-dataset floor.

| Step | Result |
|---|---|
| Backup of test database (`pg_dump -Fc`) | Succeeded |
| Restore into a fresh database (`pg_restore --no-owner`) | Succeeded in **1 second** on a 3-table, 5-row dataset. This number says nothing about production and must not be quoted as one |
| RLS after restore | `relrowsecurity` and `relforcerowsecurity` true on `person`, `plan_version`, `consent_grant` |
| Policies after restore | 3 tenant policies present |
| Row counts after restore | `person` 2, `consent_grant` 3 — matched the source |
| Role privileges after restore | `app_rw` retained no `BYPASSRLS`; grants came from the dump |
| Export trap | Reproduced; see §5.6 |

What this does not cover: Cloud SQL backup mechanics, point-in-time recovery, instance creation time, network path, `cloudsqlsuperuser` behaviour, or anything at production data size. RR-01 stands.

## 11. Rehearsal log

| Date | Environment | Result | Reason / note |
|---|---|---|---|
| 2026-12-04 | staging | **not run** | No instance exists; Terraform is validated but never applied. Script committed and guard tested; no restore attempted, so no duration, no evidence, and no claim |

The row stays until a real run replaces it. A log that only records successes is a marketing document.

## 12. Open items

| ID | Item |
|---|---|
| RR-01 | Restore time on a production-sized database is unknown until one exists; staging proves procedure, not duration |
| RR-02 | Whether `pg_dump` per tenant is fast enough to be a real exit path, or whether logical replication is needed |
| RR-03 | Who is authorised to run a production restore, and whether it needs two people |
