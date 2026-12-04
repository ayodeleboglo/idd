# Infrastructure as Code

> **Status:** statically validated, never applied. `terraform validate` passes against provider 8.x on 2026-12-04; no `plan` has run against a real project, and no resource in here exists yet.

## What is here

```
infra/terraform/
├── modules/cloud-sql/     # one instance, private IP, PITR, no public exposure
└── envs/
    ├── staging/           # first agency pilot; synthetic data
    └── production/        # real PHI; requires a signed BAA first
```

The module is the same in both environments on purpose. The differences live in the environment files, where a reviewer can see them, rather than in a variable that drifted.

| | Staging | Production |
|---|---|---|
| Data | Synthetic ([ADR-0006](../../docs/architecture/adr/0006-hosting-and-phi-boundary.md)) | Real PHI |
| Tier | `db-g1-small` (shared-core) | `db-custom-1-3840` (smallest dedicated core) |
| Availability | ZONAL | REGIONAL (HA) |
| Backups | 7 retained, PITR on | 14 retained, PITR on |
| Deletion protection | On | On |
| Subnet | `10.20.0.0/24` | `10.10.0.0/24` |

Shared-core is acceptable in staging precisely because staging holds no real record; it is outside the SLA, which is why production does not use it.

## What the module guarantees

- **No public IP.** `ipv4_enabled = false` plus private services access. An authorised-networks public instance is the most common Cloud SQL exposure and there is no reason for one here.
- **TLS only** at the connection layer (`ssl_mode = ENCRYPTED_ONLY`).
- **Point-in-time recovery** and a bounded backup retention window.
- **Deletion protection**, in staging too — the habit is the point.
- **Disk autoresize with a hard cap.** Autoresize without a cap turns a runaway log table into a budget incident.
- **Audit-relevant flags** (`log_connections`, `log_disconnections`, `pgaudit.log = ddl,role`, IAM database authentication) while deliberately not logging statement text that could capture narratives. Logging is inside the PHI boundary, not beside it.

## What the module deliberately does not do

- **No row-level security.** RLS must travel with the schema, so migrations own it. Terraform's job is to guarantee the instance is private, recoverable and protected before anything connects. The policies and their tests are specified in [tenancy-isolation-tests.md](../../docs/quality/tenancy-isolation-tests.md).
- **No application user provisioning.** IAM database authentication is enabled; static passwords are not created here.
- **No Cloud Run, Secret Manager or IAM bindings yet.** They belong in this directory when the API exists; adding them now would describe a deployment that has no code.
- **No state bucket.** Bootstrap it once, with versioning and restricted access, then supply it at init. Terraform state contains no PHI, but it does contain resource names and should still not be world-readable.

## Using it

```bash
cd infra/terraform/envs/staging
terraform init -backend-config="bucket=<state-bucket>" -backend-config="prefix=idd/staging"
terraform plan  -var="project_id=<staging-project>"
```

`terraform init -backend=false && terraform validate` is what CI runs. It needs no credentials and catches schema drift, which is not theoretical: the first version of this module used `edition` at the instance level and `retained_backups` inside `backup_configuration`, both of which provider 8.x moved. `validate` caught both before anything was applied.

## Before the first `apply`

1. A signed BAA covering the services in [cloud-services.md](../../docs/architecture/cloud-services.md) — for production, not for staging.
2. Billing budgets and alerts on the project.
3. A restore rehearsal: take a backup, restore it, record the time. An untested backup is a hope.
4. Someone other than the author reads the `plan` output, particularly anything marked for replacement.
