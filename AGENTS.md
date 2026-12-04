# AGENTS.md — orientation for AI assistants and outside contributors

This file exists because review is being invited from several models and people. Read it before proposing anything. It is not a summary of the project; it is the list of things that are already decided, already verified, or forbidden, so that a review spends its effort on what is actually open.

Human contributors should read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/ONBOARDING.md](docs/ONBOARDING.md) instead; this file is the short version of the constraints that apply to everyone.

## 1. What this repository is

Design-phase artifacts for a rule-based care-documentation platform for agencies supporting people with intellectual and developmental disabilities. There is **no product code yet**, by intent. The outputs are requirements, decisions, rule schemas, compliance traceability and test specifications.

**EIHAB Human Services is a case study, not a client.** No endorsement is implied and no EIHAB internal data appears here. This is a scenario used to keep the design concrete.

## 2. Non-negotiables

1. **No PHI, ever.** No real names, narratives, addresses or identifiers — not in tests, fixtures, examples, commit messages or screenshots. Synthetic people only. A committed incident narrative about a real person is a reportable breach.
2. **Rules never decide care.** They prompt, require, notify and escalate. A rule that selects a treatment, overrides a clinician or makes a safeguarding determination is out of scope and will be rejected.
3. **No compliance claims.** Never write "HIPAA compliant", "Part 11 compliant" or "FHIR compliant". This project maps requirements and cites sources; it does not certify. HIPAA and state obligations are legal questions for the agency's compliance team.
4. **Never invent a regulatory deadline.** Each claim carries a verification label: `verified`, `identified`, `unverified` or `not researched`. Unknown deadlines stay `TBD` and the rule stays disabled. Three states disagree about incident clocks; a plausible guess is worse than a gap.
5. **The repository is public.** Assume every commit is read by a prospective customer and a regulator. No secrets, no customer names in infrastructure names, no internal URLs.
6. **Decisions are not reopened by assertion.** If you think D1-D9 is wrong, write an ADR that supersedes it with reasons. Do not quietly redesign around it.
7. **Cite or omit.** Any factual claim about a regulation, a price or a product capability needs a source in [docs/architecture/sources.md](docs/architecture/sources.md) with a verification status. An assistant's confident memory is not a source.

## 3. Decisions already made

| ID | Decision | Where |
|---|---|---|
| D1 | Rule-based architecture: neutral core plus versioned jurisdiction rule sets | [ADR-0001](docs/architecture/adr/0001-rule-based-architecture.md) |
| D2 | SysML v2 text is the model source of truth; XMI is a build product | [ADR-0002](docs/architecture/adr/0002-sysml-v2-text-as-source.md) |
| D3 | Jurisdiction and programme are configuration; a fourth jurisdiction must work by configuration alone | [ADR-0003](docs/architecture/adr/0003-jurisdiction-configuration.md) |
| D4 | Modular monolith; plan versions are append-only | [ADR-0004](docs/architecture/adr/0004-modular-monolith.md) |
| D5 | Standards baseline: HIPAA Security Rule plus NIST SP 800-66, Part 11-style audit as benchmark, FHIR-shaped data, CRPD as rights baseline | [ooad §9](docs/architecture/ooad.md#9-standards-baseline) |
| D6 | Rules prompt, require, notify, escalate; never decide care | [rules/README.md](rules/README.md) |
| D7 | Lovable is for GUI prototypes only: synthetic data, no direct database access | [ADR-0005](docs/architecture/adr/0005-lovable-frontend.md) |
| D8 | Free-tier hosting for synthetic prototypes only; PHI only on a paid, BAA-covered configuration | [ADR-0006](docs/architecture/adr/0006-hosting-and-phi-boundary.md) |
| D9 | Tenancy: pooled schema with row-level security by default, dedicated database on demand; environments always separate | [ADR-0007](docs/architecture/adr/0007-tenancy-model.md) |

Two distinctions that reviews keep collapsing, so they are stated plainly:

- **Environment is not tenancy.** Development, staging and production are separate projects and databases. Tenant isolation is a different axis. "One schema per client" is neither an environment strategy nor an isolation boundary.
- **Cloud-native is not microservices.** A containerised modular monolith on Cloud Run is cloud-native. Splitting it up would add operational cost with no scale problem to solve.

## 4. Verified facts, as of 2026-12-04

Recorded so that no reviewer has to re-derive them, and so that a stale claim is visible rather than plausible.

| Fact | Status | Source |
|---|---|---|
| Google's BAA covers infrastructure plus a listed set of products, including Cloud Run, Cloud SQL, Cloud Storage, Pub/Sub, Cloud Tasks, Cloud Scheduler, Cloud KMS, Secret Manager, Cloud Logging, Cloud Monitoring, Cloud Build, Artifact Registry and **Identity Platform** | `verified` — list dated 2026-11-11 | [Google HIPAA page](https://cloud.google.com/security/compliance/hipaa/), [sources S63](docs/architecture/sources.md) |
| **Firebase Authentication is not on the covered list.** "Firebase" on that page appears only as a footer link | `verified` by inspection of the covered list | same page |
| Identity Platform coverage comes with constraints: no PHI in attributes, custom claims, display names or photo URLs; no PHI from federated IdPs; no anonymous accounts; **don't use Identity Platform SDKs and client libraries when interacting with, managing, or storing PHI** | `verified` — quoted footnote | [Google covered services terms](https://cloud.google.com/terms/secops/hipaacoveredservices), footnote 22 |
| Cloud SQL smallest dedicated-core instance is roughly $51/month list; shared-core instances are outside the SLA | `identified` — list pricing, not a quote | [Cloud SQL pricing](https://developers.google.com/sql/pricing) |
| New Jersey Level B incident clock: agency and state guidance conflict (`same business day` versus `within 24 hours of learning`) | `unverified`, deliberately unresolved | [sources S32, S33](docs/architecture/sources.md), [rules/NJ/README.md](rules/NJ/README.md) |

The Identity Platform footnote is the reason the mobile auth design is what it is: identity holds no PHI, the token carries `tenant_id` and roles and nothing else, and the client SDK authenticates but never reads or writes records.

## 5. Where to put a contribution

| Kind of input | Where |
|---|---|
| A design opinion, a critique, a standards review | [docs/reviews/contributions/](docs/reviews/contributions/) using [_TEMPLATE.md](docs/reviews/contributions/_TEMPLATE.md) |
| A source, link or citation | A row in [docs/architecture/sources.md](docs/architecture/sources.md), **in the same commit** as the claim that uses it. `scripts/check_sources.py` fails CI on an unregistered URL, and it does not care that you meant to add it later |
| A regulatory claim | [docs/compliance/regulatory-matrix.md](docs/compliance/regulatory-matrix.md) plus a row in [sources.md](docs/architecture/sources.md) with a verification label |
| A decision that changes the design | A new ADR that supersedes an existing one; never an edit in place |
| A change to `main` | Short-lived branch and a pull request. `main` is protected; required checks and a CODEOWNERS review gate it ([branching-and-review.md](docs/architecture/branching-and-review.md)) |
| Toolchain or AI-boundary question | [docs/architecture/devsecops.md](docs/architecture/devsecops.md) and [ADR-0009](docs/architecture/adr/0009-toolchain-and-ai-boundaries.md) |
| A schema or policy change | `db/migrations/` with a matching assertion in `db/tests/`; CI runs both against PostgreSQL 16 |
| A testable behaviour | [docs/quality/](docs/quality/) and a requirement ID in [model/sysml/idd-platform.sysml](model/sysml/idd-platform.sysml) |
| A rule | `rules/<state>/` with a requirement ID and a source citation — the validator enforces both |

**If you add a URL anywhere in `docs/`, `rules/` or `model/`, register it in the same commit.** The register is not a bibliography; it is the audit trail for every factual claim. A link with no row fails the build, which is cheaper than a reviewer discovering three months later that nobody knows where a number came from.

Contributions arrive as pull requests. Do not push to `main`, do not rewrite an ADR you disagree with, and do not add a rule whose source is `unverified` and enable it anyway; `scripts/validate_rules.py` rejects that, and the check is the point.

## 6. Currently open, and worth a reviewer's attention

- **O-02 / O-10:** NY and NJ incident deadlines are unresolved; both rule sets stay inactive until a compliance owner signs off.
- **O-11 / O-05:** no documented filing API in either state; assisted filing is assumed. A reviewer who knows an API exists is genuinely useful.
- **O-01:** Pennsylvania is unresearched.
- **R-01 to R-04** in [tenancy-isolation-tests.md](docs/quality/tenancy-isolation-tests.md): RLS performance, the analytics path, independent adversarial testing, silo migration parity.
- **EA-01 to EA-04** in [enterprise-architecture.md](docs/architecture/enterprise-architecture.md#8-open-items): billing is L3 only, local regulatory response unresearched, tenant onboarding runbook, no cycle-time baseline.
- **L4-01 to L4-04** in [ooad-l4.md](docs/architecture/ooad-l4.md#8-open-items): scheduling DDL deferred, audit snapshot versus diff, FHIR content shape, per-tenant limits.
- **RR-01 to RR-03** in [restore-rehearsal.md](docs/quality/restore-rehearsal.md#11-open-items): restore duration at production size, export speed as an exit path, who may authorise a production restore. The rehearsal has **never run** — see the log in that file; do not quote a restore time.
- **SD-01 to SD-06** in [stakeholders.md](docs/architecture/stakeholders.md#7-open-items): who may consent for what, shared-address tenancy, family access without the participant's agreement, non-clinical staff access, external provider onboarding, interpreter coverage. These are consent and access questions, not features.
- **CS-01 to CS-09** in [cloud-services.md](docs/architecture/cloud-services.md#6-open-items): isolation on the managed instance, restore duration, silo cost, the `pg_dump`-under-RLS trap.
- **No staging environment exists.** Terraform is fmt-clean and validates, but has never been applied, so nothing here has run against Cloud SQL. Anyone claiming otherwise is guessing.
- **T-01 to T-04** in [ADR-0007](docs/architecture/adr/0007-tenancy-model.md): tenant claim shape, RLS test suite, silo rule pinning, whether agencies actually require physical separation.
- **Toolchain:** Lovable generates the GUI into Git; GCP hosts it. Claude writes backend code in pull requests. Neither holds production credentials; the owner merges (ADR-0009). Lovable's security page claims SOC 2 and ISO 27001 but **not** HIPAA or a BAA (S77), so a Lovable-hosted app holding PHI would breach ADR-0006.
- **Pipeline:** the remaining DevSecOps stages are staged by maturity in [devsecops.md](docs/architecture/devsecops.md), with DSO-01..DSO-06 open. Nothing deploys yet; there is nowhere to deploy to.
- **Naming clearance:** Cairn is accepted (ADR-0008) but not cleared. Knockout search in classes 9 and 42, domain, handles, and a say-it test with DSPs and families remain outstanding before any spend.
- **Verification independence:** the author writes the design and the tests. That is a real limitation, stated in [vv-plan.md](docs/quality/vv-plan.md), not a footnote anyone should assume away.

## 7. Why this is a file and not a wiki

GitHub wikis are a separate git repository: outside pull-request review, outside CI, outside CODEOWNERS, with no link checking and no diff discipline. For a project whose entire value is traceability — every rule citing a requirement and a source — that is the wrong container, and it would drift within a month.

What replaces it:

- **This file** for orientation and constraints.
- **`docs/`** for the substance, reviewed like code.
- **`docs/reviews/contributions/`** for outside opinions, one file per reviewer, so contributions are attributable and diffable.
- **`docs/reviews/synthesis.md`** for what the author did with them.

If a wiki is ever wanted, it should be a thin landing page pointing at `docs/`, never a second copy of the truth. **The GitHub wiki feature is disabled on this repository**, not merely discouraged: the decision is enforced in settings, so nobody can start one by accident. Discussions are off for the same reason.

## 8. House style

- Markdown, Mermaid in fenced blocks, no binary diagrams. Diagrams are reviewed in diffs.
- Prose that states a position and its cost. Hedging that hides a trade-off is worse than being wrong in public.
- Tables for enumerable things; prose for reasoning. No bullet-point fog.
- Conventional Commits; `scripts/validate_rules.py` and the model workflow must pass before merge.
- Every price, deadline and product claim carries a date or a verification label. A claim without one is a rumour with formatting.
