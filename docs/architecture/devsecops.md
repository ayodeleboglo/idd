# DevSecOps pipeline and the role of AI

> **Status:** design, partly implemented. What exists today is CI, a rules-and-model validator, a database workflow, Terraform format/validate and a security scan. Nothing deploys, because nothing is deployed to. This document says what the rest should be, in the order it should be built, and where AI helps and where it must not be allowed near a decision.

## 1. The pipeline is the product's argument

This product's claim is that an agency can prove who agreed, what was required, and what happened. A pipeline that cannot prove its own deploys undercuts that claim. So the target is not "CI/CD" as a checkbox: it is **evidence**, generated automatically and kept:

- every deploy traceable to a commit, a review and a passing test run;
- every artefact identified by digest and signed;
- no credential in a repository, ever;
- a human accountable for every production change, including the ones a model wrote.

That is also the cheapest security programme available: most of it is configuration, not products.

## 2. Toolchain, as decided

| Layer | Tool | Boundary |
|---|---|---|
| GUI | **Lovable** | Generates React/TypeScript components and screens that are **committed into this repository**. It is not the production runtime for PHI. Its security page claims SOC 2 Type II and ISO 27001 and offers a data protection agreement, and it does **not** claim HIPAA coverage or a BAA (S77) — so a Lovable-hosted app holding PHI would break [ADR-0006](adr/0006-hosting-and-phi-boundary.md). Generate there, review here, deploy on GCP |
| Backend | **Claude** as the main implementer | Writes code and tests in pull requests. No production credentials, no direct database access, no authority to merge. Rules and regulatory content are out of scope for it (§6) |
| Everything else | Human review | The owner is the only merge authority until there is a second engineer |

The practical consequence for Lovable: it needs an **export path into Git**, and the review checklist must treat generated UI as unreviewed code. A generated screen that looks right is not a tested screen, and Lovable has no view of `tenant_id`, consent scope or the rule set. It should never be given a database connection ([ADR-0005](adr/0005-lovable-frontend.md)).

## 3. Stages and gates

Cheap, GitHub-native, and staged so the pilot is not blocked by a wishlist. "Proof" is what the gate leaves behind.

### 3.1 On every commit, on the developer's machine

| Gate | Tool | Proof |
|---|---|---|
| Secret scan | GitHub push protection, `gitleaks` pre-commit | A secret never reaches the remote |
| Format and lint | `ruff`, `eslint`, `prettier`, `sqlfluff` | No style debate in review |
| Fast tests | `pytest -x`, `vitest` | The commit is not obviously broken |

### 3.2 On every pull request

| Gate | Tool | Proof |
|---|---|---|
| Unit and contract tests | `pytest`, `vitest`, `schemathesis` against the OpenAPI contract | Behaviour matches the contract, not the reviewer's memory |
| Migration and RLS tests | the existing `db.yml` workflow | A policy regression fails the build; the negative control proves the suite can fail |
| Model and rules validation | `validate_rules.py`, `check_sources.py` | Every rule cites a requirement and a source; every URL is registered |
| SAST | **CodeQL** (free for public repositories) and Semgrep rules | Query-level and injection classes of defect |
| Dependency review | Dependabot, `pip-audit`, `npm audit --omit=dev`, GitHub dependency review | A known-vulnerable package fails the PR, not the audit |
| IaC scan | `trivy config` or `checkov` on `infra/terraform` | A public bucket or an unencrypted instance fails before apply |
| Container scan | Trivy on the built image | Base-image CVEs are visible before deploy |
| SBOM and signing | Syft + `cosign` keyless (Sigstore) | Every image has a bill of materials and a signature tied to the workflow identity |
| UI tests | Playwright on the generated screens, synthetic data only | The generated screen actually works, and accessibility basics hold |
| Review | CODEOWNERS, required checks, one human approval | Accountability has a name on it |

### 3.3 On merge to `main`

| Gate | Tool | Proof |
|---|---|---|
| Build once | Cloud Build or GitHub Actions, push to Artifact Registry | One artefact, immutable digest |
| Deploy to staging | Cloud Run, **Workload Identity Federation** (no service-account keys) | GitHub's OIDC token is exchanged for a short-lived credential; there is no static cloud secret to steal (S78) |
| Migrate staging | Migration job, expand/contract only | A migration that breaks an old instance fails here, not in production |
| Smoke and isolation tests | the L2/L3 tests from [tenancy-isolation-tests.md](../quality/tenancy-isolation-tests.md) | A deployed instance is tested, not just a local database |
| Restore check | the weekly rehearsal status from the automation | Backup claims stay honest |

### 3.4 To production

| Gate | Tool | Proof |
|---|---|---|
| Manual approval | GitHub Environments, required reviewer | A human chose to ship |
| Gradual rollout | Cloud Run revisions with traffic split, automatic rollback on error rate | A bad revision affects a fraction, briefly |
| Post-deploy verification | synthetic checks, SLO burn alerts | The deploy is judged by the service, not by the pipeline's exit code |
| Observation window | 30 minutes before the next change | Nobody stacks deploys |

Deliberately excluded for now: Kubernetes, a service mesh, a self-hosted runner, a 20-stage pipeline. A pilot with two agencies does not need them, and each one is a thing to operate.

## 4. Non-negotiables

0. **Branch protection is on, and the rules are configuration rather than workflow.** See [branching-and-review.md](branching-and-review.md): Actions supplies checks, protection requires them, CODEOWNERS requires the review. None of the three does another's job.
1. **No long-lived cloud credentials** in GitHub, ever. WIF only (S78), and a break-glass service account that is logged when used.
2. **Humans merge.** Required checks plus one approval; a model may open a PR and may review one, but it never merges and never approves.
3. **Migrations are their own gate.** Expand, deploy, backfill, contract — never a destructive change in the same step as a deploy.
4. **Production data never reaches a laptop or a model prompt.** Synthetic fixtures in development; PHI only in the BAA-covered production configuration ([ADR-0006](adr/0006-hosting-and-phi-boundary.md)).
5. **Every deploy is attributable.** Commit, reviewer, workflow run, image digest, migration version, all recorded. If an inspector asks "who changed this and when", the answer is a link, not a memory.
6. **AI-written code gets no discount.** Same review, same tests, same gates. The only difference is that the reviewer should ask what the model was told, because the failure mode is confident code that never considered the tenant boundary.

## 5. Maturity ladder

| Stage | What is needed | Roughly |
|---|---|---|
| **Now (design phase)** | What exists: CI, model/rules validation, source registration, database tests, Terraform validate, security scan | Done |
| **Before the first line of product code** | Pre-commit hooks, CODEOWNERS, branch protection, Dependabot, `pip-audit`/`npm audit`, CodeQL | An afternoon |
| **Before staging exists** | WIF, Artifact Registry, staging deploy workflow, migration job, Playwright smoke, SBOM + signing | A few days, mostly wiring |
| **Before the first agency** | Production deploy with approval, Cloud Armor and IAP, uptime checks, SLO alerts, restore rehearsal green, incident response runbook tested | Weeks, and not all of it is code |
| **Before a second jurisdiction** | Rule regression suite in the pipeline, jurisdiction fixture matrix, tenant-isolation tests against the deployed instance | Ongoing |

The honest ordering: the pipeline can wait for the pilot; **branch protection and secret scanning cannot**, because they are the two controls that stop a small mistake becoming a permanent one. Both are free.

## 6. Where AI genuinely helps, and where it must not go

AI is a strong implementer and a weak authority. That distinction is the whole section.

### 6.1 Allowed, and worth it

| Use | Why it works | Guardrail |
|---|---|---|
| Backend implementation (Claude) | Fast at scaffolding, boring CRUD, test fixtures, migrations against a known schema | PR review, tests, no credentials, no merge |
| GUI generation (Lovable) | Turns a described screen into a working component | Exported into Git, reviewed as unreviewed code, synthetic data only |
| Test generation | Good at enumerating edge cases a tired human skips, especially for tenant isolation and expiry rules | A **second** model or a human must judge the tests; a model marking its own homework is not evidence |
| Adversarial review | Asking a different model to attack the RLS design or the consent model finds real gaps — this repository already has that pattern in `docs/reviews/` | Opinions only; every finding needs a source or a test before it becomes design |
| Regulatory reading (first pass) | Fast at finding the right instrument and quoting the clause | It never sets a rule's status. The verification label and the source row are human acts; `validate_rules.py` blocks `unverified` rules from being active |
| Documentation drift | Comparing `docs/`, migrations and the SysML model, flagging what disagrees | Advisory; the fix is a human edit |
| Log and alert triage | Summarising noisy alerts, grouping by likely cause | No PHI in a prompt unless the model is under a BAA and the data flow is documented |

### 6.2 Forbidden, at least for now

| Use | Why not |
|---|---|
| Deciding whether an incident is reportable | That is a safeguarding and legal decision. The system may suggest a level; a human confirms it, and the confirmation is recorded (REQ-010, REQ-012) |
| Deciding care, capacity or restriction | D6 and CRPD: the software does not decide. A model does not get to do what the software is forbidden from doing |
| Activating a rule | Rules change legal obligations. Activation is a reviewed, versioned human act (ADR-0001) |
| Merging or approving its own work | Removes the only control that catches confident nonsense |
| Holding production credentials or a production database connection | The blast radius is unbounded and the audit trail is a prompt log |
| Processing PHI outside a BAA-covered configuration | A model API is a third party. Default is no PHI in any prompt; writing a real incident narrative into a chat window is a disclosure |

### 6.3 If AI touches a decision, record it

If a model's output influences anything a regulator could ask about — a suggested incident level, a draft narrative, a triage summary — record the model, the version, the prompt reference and whether a human accepted or changed the output. That is not bureaucracy; it is the difference between "the system suggested it" and "nobody knows why this was filed as a Level B".

The blunt version: **AI writes code faster, and that is the whole benefit.** It does not get to be the reason a report was or was not filed, and it does not get to be the evidence that the code is correct.

## 7. Open items

| ID | Item |
|---|---|
| DSO-01 | Workload Identity Federation is described, not configured; no GCP project exists to configure it against |
| DSO-02 | Lovable's export path into Git is unverified and untested: no workspace exists here. Protocol and harness in [../quality/lovable-export-review.md](../quality/lovable-export-review.md); the boundary in ADR-0009 does not hold until one real screen exports cleanly |
| DSO-03 | CodeQL, SBOM signing and container scanning are recommendations until there is an image to scan |
| DSO-04 | Nobody has triaged a SAST finding yet; a scanner nobody reads is a compliance ornament |
| DSO-05 | AI provenance is optional (`Assisted-by:` trailer suggested, not required); decide before the first AI-written production commit |
| DSO-06 | Model use for anything touching PHI requires a BAA check that has not been done; default is no |
