# Cloud Services: Specification and Cost-Benefit for a Startup

> **Status:** recommendation, not commitment. Prices were checked on 2026-12-04 from Google's list pricing and third-party worked examples; they are list prices, exclude tax, and must be re-checked before any budget is signed. Nothing here is a quote.
>
> **Constraint inherited from [ADR-0006](adr/0006-hosting-and-phi-boundary.md):** synthetic data only until a BAA-covered, paid, production-configured environment exists.

## 1. What "mobile-first, cloud-native" should mean here

Two phrases that are often used to justify the wrong architecture.

- **Mobile-first** means the DSP's phone is the primary client, so the hard problems are offline capture, sync conflict, battery, and one-handed use. It does not mean a native app on day one; a PWA with an offline queue covers it and keeps one codebase.
- **Cloud-native** means managed services, infrastructure as code, horizontal runtime, and observable systems. It does **not** mean microservices. A modular monolith on Cloud Run is cloud-native, and splitting into twelve services would add operational cost to a one-person team with no scale problem ([ADR-0004](adr/0004-modular-monolith.md)).

The mobile constraint that actually shapes the cloud bill is offline sync: an incident captured at 23:50 must reach the server later, exactly once. That is a queue and idempotency problem, not a compute problem.

## 2. Product specification

### 2.1 Runtime and data

| Capability | Service | BAA-covered | Why this one |
|---|---|---|---|
| API and web app hosting | **Cloud Run** | Yes | Scale to zero, container-based, no cluster to operate. GKE is the wrong cost/complexity for this team |
| PostgreSQL | **Cloud SQL for PostgreSQL** | Yes | Managed backups, PITR, private IP. The default tenancy is pooled + RLS ([ADR-0007](adr/0007-tenancy-model.md)) |
| Documents and exports | **Cloud Storage** | Yes | Plan PDFs, filed-incident evidence, exports. Object lifecycle rules keep cost down |
| Offline sync and async work | **Cloud Tasks** (or Pub/Sub) | Yes | Deadline-bearing obligations need durable retry. Cloud Tasks gives per-task scheduling, which suits notification deadlines; Pub/Sub suits fan-out |
| Scheduled deadline monitoring | **Cloud Scheduler** | Yes | Runs the deadline sweep (REQ-004 E-7); a missed regulatory deadline is a system defect, so it must not depend on a user action |
| Secrets | **Secret Manager** | Yes | No credentials in env files or images |
| Encryption keys | **Cloud KMS** | Yes | Required for a credible key-management answer in an agency security review |
| Identity | **Identity Platform** | **Yes — verified 2026-12-04** | MFA, tenant-aware, and on the covered list. Constraints from footnote 22 apply: no PHI in attributes, claims, display names or photo URLs; no PHI from federated IdPs; no anonymous accounts; and do not use its client SDKs when interacting with PHI. So the token carries `tenant_id` and roles only, and the SDK authenticates but never touches a record ([covered services terms](https://cloud.google.com/terms/secops/hipaacoveredservices)) |
| Identity (rejected) | Firebase Authentication | **No — verified absent from the covered list** | The convenient default for a mobile app, and not on the list. "Firebase" appears on that page only as a footer link. A product that reaches for it has a BAA problem on day one |
| Analytics and reporting | Defer — start with SQL views | n/a | BigQuery is powerful and premature. Add it when reporting queries start hurting, not before |

### 2.2 Client and edge

| Capability | Service | Note |
|---|---|---|
| Mobile client | PWA (React/TypeScript) | Offline queue, idempotency keys, no direct database access |
| UI prototypes | Lovable, synthetic only | Scoped by [ADR-0005](adr/0005-lovable-frontend.md); never a runtime dependency |
| Push notifications | Firebase Cloud Messaging | Treat as **untrusted**: a push payload must carry no PHI, only "you have something to review". FCM is not a covered channel for content |
| Email and SMS | Third-party (e.g. transactional provider) | **Never put PHI, names or incident detail in SMS or email.** The two-hour guardian obligation (REQ-011) is a phone call by a person, recorded in the system — not an SMS with details |
| Static assets / CDN | Cloud Storage + Cloud CDN | Documents must not be publicly readable; use signed URLs |

### 2.3 Delivery and operations

| Capability | Service | Note |
|---|---|---|
| CI/CD builds | Cloud Build, Artifact Registry | Both covered |
| Containers | Cloud Run revisions | Trivial rollback is a governance requirement for rule changes |
| Logging and monitoring | Cloud Logging, Cloud Monitoring | Covered, but **logging is the top silent cost and a PHI leak path**. Exclusions and retention set on day one; never log request bodies containing narratives |
| Budget guardrails | Billing budgets and alerts | Set before the first real user |
| IaC | Terraform | Environments reproducible; a hand-built console project is an audit finding waiting to happen |

### 2.4 What is verified, and what is only written

A service list is cheap; evidence is not. This table separates the two, because "we designed it" and "it works" are different claims and the gap between them is where pilots fail.

| Item | Status | Evidence |
|---|---|---|
| Terraform module and both environments parse and validate | **Verified 2026-12-04** | `terraform validate` against provider `hashicorp/google` 8.12.0, `terraform fmt -check -recursive` clean, for `envs/staging` and `envs/production` |
| Provider schema assumptions | **Verified by failure, twice** | The first draft put `edition` at instance level and `retained_backups` inside `backup_configuration`; provider 8.x moved both. `validate` caught them before any apply. Had this been trusted from memory, the first `apply` would have failed |
| Terraform applied | **Not done** | No credentials, no project, no `plan`. The module describes infrastructure that does not exist |
| CI enforcement of the above | **In place** | [`.github/workflows/terraform.yml`](../../.github/workflows/terraform.yml): format and validate per environment, no credentials. Deliberately **not** a plan gate, because a plan needs workload identity federation that does not exist yet |
| Tenant isolation test specification | **Written, not executed** | [tenancy-isolation-tests.md](../quality/tenancy-isolation-tests.md): six levels from schema conformance to canary scanning; no suite exists to run |
| Row-level security enforced | **Designed, not enforced** | Policies and triggers are specified in [ooad-l4.md](ooad-l4.md); migrations do not exist |
| Restore procedure | **Written, not rehearsed** | [restore-rehearsal.md](../quality/restore-rehearsal.md): ten verification checks including RLS survival, which a green restore command does not prove |
| Identity Platform BAA coverage and constraints | **Verified 2026-12-04** | Google's covered list plus footnote 22 (S63, S63a) |
| Cloud Run per-request pricing | **Unverified** | Structural cost is low at pilot scale; no number quoted |

The pattern worth noticing: three of the four items above that are "written, not executed" are the ones a founder is most tempted to describe as done. They are listed here so that no one, including an AI reviewer, mistakes a specification for a working system.

## 3. Cost-benefit by stage

Prices below are Cloud SQL list prices and are the dominant fixed cost. Worked examples: `db-f1-micro` at $0.0105/hour is about **$7.67/month**, roughly **$9.37** with 10 GiB of SSD; `db-g1-small` at $0.035/hour is about **$25.55/month**; the smallest dedicated-core instance (1 vCPU, 3.75 GiB) is about **$51/month**; HA roughly doubles the instance charge ([Cloud SQL pricing](https://developers.google.com/sql/pricing), [worked examples](https://exodus.elim.io/blog/cloud-sql-smallest-instances-and-what-they-cost)). SSD storage is about $0.17/GiB-month and internet egress about $0.19/GiB.

Critically: shared-core instances are **not covered by the SLA**, and Google's own guidance treats them as development machines. A production agency database on `db-f1-micro` is a false economy.

| Stage | Data | Shape | Approximate monthly | What it buys |
|---|---|---|---|---|
| **0 — Prototype** | Synthetic | Cloud Run scale-to-zero, one `db-f1-micro`, one bucket, no HA | Single-digit to low tens of dollars | Learning, demos, UI prototypes. Zero PHI |
| **1 — First pilot (1 agency)** | Real PHI | Cloud Run, smallest **dedicated-core** Cloud SQL with backups and PITR, single zone, Identity Platform, KMS, logging with exclusions | Order of **$100-150** plus egress and any notification vendor | A defensible single-agency pilot under a BAA. Gated by a successful [restore rehearsal](../quality/restore-rehearsal.md) and a green [isolation suite](../quality/tenancy-isolation-tests.md) |
| **2 — Production (a few agencies)** | Real PHI | Same plus HA, read replica if reporting hurts, WAF/Cloud Armor, staging environment | Order of **$250-450** | Availability expectation, rollback, staged rule changes |
| **3 — Growth** | Real PHI | Silo databases for tenants that require them, BigQuery for analytics, observability spend | Scales with tenants | Contractual isolation, product analytics |

These are estimates for infrastructure only, and deliberately rounded. They exclude engineering time, which dominates the real cost, and exclude vendor products outside the BAA.

**Where the money actually goes.** Not compute: Cloud Run at low traffic is near-free. The fixed costs are Cloud SQL (always on), a staging database (a second always-on instance), and logging volume. A team that watches compute and ignores logging will be surprised; a team that logs every request body will be surprised twice, once on the bill and once in a breach review.

## 4. Alternatives, honestly

| Option | Cheapest real cost | BAA reality | Verdict for this product |
|---|---|---|---|
| **Google Cloud** (this spec) | ~$10-50 prototype, ~$100-150 pilot | BAA covers infrastructure plus a long product list including Cloud Run, Cloud SQL, Cloud Storage, Logging, KMS, Secret Manager, Identity Platform | **Recommended.** Matches the stated intent, no cluster to run, clear covered list, cheapest credible HIPAA path |
| Supabase | Low, pleasant DX | BAA reportedly requires a paid plan or add-on; still a second vendor in the PHI path | Fine for a prototype with synthetic data; adds a vendor and a second BAA conversation later |
| Firebase-only (Firestore + Firebase Auth) | Very low | Firebase Auth reportedly **not** on the covered list; Firestore is | A trap for this use case: the easy default is the uncovered one |
| AWS | Comparable, sometimes higher | Mature BAA, broad service coverage | Credible alternative; no reason to switch if GCP is already familiar. The cost difference at this scale is noise |
| Render / Vercel / Fly.io | Low | BAA generally unavailable or enterprise-tier | Prototype only. A DSP product handling PHI cannot live here |
| Self-hosted VM + Postgres | Low cash, high time | You become the operator, patching, backups, on-call | Cheapest on paper, most expensive in defects for a one-person team |

**Cost-benefit conclusion.** At this scale the difference between clouds is small compared with the cost of a compliance mistake or an outage during a shift. Choose the provider whose covered-services list and managed Postgres you can defend, keep the architecture portable, and spend the savings on V&V rather than on a cheaper uncovered platform.

## 5. What would change this recommendation

- A prospective agency contractually requiring self-hosting: forces a single-tenant deployment story, which the tenancy ADR already anticipates.
- Real EVV obligations: adds location capture, mobile background behaviour, and state aggregator integration — a materially different client.
- Analytics demand from a funder: BigQuery arrives earlier than planned.
- Cloud SQL cost growing faster than tenants: a pooled instance is cheaper than silos until it is not; the review trigger in ADR-0007 says when.

## 6. Open items

Tracked here because they are service and cost questions, not design opinions. Each one changes a number or a claim in this document.

| ID | Item | Why it blocks | Links |
|---|---|---|---|
| CS-01 | Isolation suite has never run against Cloud SQL; only against a local PostgreSQL | A green local run says nothing about the managed instance's role setup, `cloudsqlsuperuser` membership or connection pooling behaviour | [tenancy-isolation-tests.md](../quality/tenancy-isolation-tests.md), ADR-0007 |
| CS-02 | RLS performance on the busiest tables is unmeasured | Pooled tenancy is cheap only if policies do not cost more than a second instance; if they do, silo economics change | R-01 |
| CS-03 | Restore has never been rehearsed, so no restore duration exists | The pilot gate is a green rehearsal; the RTO quoted to an agency must come from a measured run, not this document | [restore-rehearsal.md](../quality/restore-rehearsal.md), RR-01 |
| CS-04 | Restore of a pooled database is all-or-nothing per instance | A single-tenant restore requires an export path that does not exist yet; this is also the exit-path rehearsal | RR-02, ADR-0007 exit path |
| CS-05 | Export path under forced RLS is broken by default and silently wrong if "fixed" carelessly | Measured: `pg_dump` as a non-superuser owner fails loudly ("query would be affected by row-level security policy"); with `--enable-row-security` it exits 0 and exports **zero rows** with no warning. Exports need an audited `BYPASSRLS` role, not a flag | restore-rehearsal §5.6 |
| CS-06 | Silo cost per tenant is modelled, not measured | One dedicated instance per silo tenant changes the margin story; quote it only after a real instance exists | ADR-0007 |
| CS-07 | Cloud Run request and CPU-second rates still uncaptured | Structural cost is low; no number should be quoted to a customer until checked | §2.4 |
| CS-08 | Production restore authorisation is undefined | A drill that anyone can run against production is a liability, not a capability | RR-03 |
| CS-09 | Backup retention versus the agency's record-retention obligation | Seven or fourteen days of backups is not a records-retention policy; those are different obligations | ADR-0006 H-04 |

## 7. Verification debt

Recorded rather than glossed:

| Item | Status |
|---|---|
| Exact Cloud Run per-request and CPU-second rates | Not captured here; structural cost is low at pilot scale, but do not quote a number without checking |
| Identity Platform versus Firebase Auth BAA status | **Resolved 2026-12-04:** Identity Platform is on the covered list; Firebase Authentication is not. Verified by inspecting Google's covered-services list, not by trusting a third party (S63) |
| Identity Platform PHI constraints | **Resolved:** footnote 22 forbids PHI in custom attributes and claims, forbids PHI from federated IdPs, forbids anonymous accounts, and forbids using its client SDKs for PHI. The design already satisfies this, but it is now a binding constraint rather than an assumption |
| Terraform correctness | Module and both environments pass `terraform validate` against provider 8.x (2026-12-04). Never applied; no `plan` has run against a real project |
| Cloud Logging cost at realistic narrative volume | Unknown until real traffic; set retention and exclusions before pilot |
| Whether "free tier" usage is inside the BAA | Account-level BAA covers listed products, but free-tier has no SLA or support. The safe rule stands regardless: no PHI on a prototype stack |
| Actual monthly cost of stage 1 and 2 | Estimate only, until a project is built and billed |
