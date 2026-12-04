# Software Development Lifecycle (SDLC)
## Agile + DevSecOps Edition

> **Version:** 1.0 · **Effective:** 2026-05-13 · **Owner:** Engineering Lead  
> **Review cadence:** Quarterly — reviewed against actual failure modes, not best-practice checklists.  
> **This is a living document.** If a section does not match how the team works, that section is wrong — update it.

---

## 0. Core Principle

The SDLC exists for one reason: **to prevent teams from making the same category of mistake twice, without slowing them down.**

That means this document is not a compliance artifact. It is not a process tax. Every rule here was written because something broke without it — or will. If you cannot understand why a rule exists, read the inline rationale. If the rationale no longer applies, open a PR and remove the rule.

---

## 1. Philosophy: Agile + DevSecOps

### 1.1 Agile Tenets We Actually Follow

- **Working software over comprehensive documentation.** Docs matter; running code matters more.
- **Responding to change over following a plan.** The sprint plan is a commitment to direction, not a contract.
- **Individuals and interactions over processes and tools.** Ceremonies serve the team — the team does not serve ceremonies.
- **Customer collaboration over contract negotiation.** Demos beat status reports.

### 1.2 DevSecOps Tenets We Actually Follow

- **Security is everyone's job, not a final gate.** Security checks run on every PR, not before deployment.
- **Shift left.** Catching a vulnerability at code review costs 10× less than catching it in production.
- **Automate the mundane, humans decide the ambiguous.** Scanners flag; engineers triage; leads decide.
- **Fail loudly, fix fast.** A broken build that is visible beats a hidden vulnerability that is not.

---

## 2. Team Structure

### 2.1 Roles

| Role | Responsibility |
|------|---------------|
| **Product Owner (PO)** | Owns the backlog. Defines acceptance criteria. Prioritises. Signs off on Done. |
| **Engineering Lead** | Owns the SDLC and GitHub template. Approves architectural decisions. Final merge authority on core repos. |
| **Developers** | Own their code from branch to production. Responsible for resolving security findings on their PRs. |
| **Template Owner** | A named engineer who maintains the GitHub org template. Reviews it quarterly. Approves template exceptions. |

### 2.2 Template Owner

The template is a first-class responsibility. Without an owner, templates drift into irrelevance.

**Duties of the Template Owner:**
- Reviews all PRs against the template repository
- Runs quarterly template health reviews
- Approves (and documents) formal exceptions from the standard
- Maintains the `MIGRATION.md` tracker for existing projects

---

## 3. Project Lifecycle

```
  IDEA → BACKLOG → SPRINT PLANNING → SPRINT → REVIEW → RETROSPECTIVE
           ↑                                                    ↓
           └──────────────── (next sprint) ────────────────────┘
```

### 3.1 Phases

#### Phase 0: Project Kickoff
Every new project starts with a kickoff checklist before any code is written:

- [ ] Repository created from org template
- [ ] CODEOWNERS file populated with real names
- [ ] Layer 1 non-negotiables confirmed active (branch protection + secrets scan)
- [ ] Layer 2 extensions selected for this project's stack (see `docs/SECURITY-RUNBOOK.md`)
- [ ] PO identified and backlog stub created
- [ ] Onboarding doc reviewed by at least one team member who did not write it

#### Phase 1: Discovery & Backlog
- PO writes user stories to the format: *"As a [persona], I want [action] so that [outcome]."*
- Engineering provides t-shirt size estimates (XS/S/M/L/XL) within 48 hours of story creation
- Stories without acceptance criteria are **blocked** from sprint planning
- Spike tasks (research with no defined output) are time-boxed to a maximum of 3 days

#### Phase 2: Sprint Planning
- Sprint length: **2 weeks** (default — project teams may agree 1-week for early exploration)
- Capacity = (working days × team members × 0.7) — the 0.7 accounts for review, meetings, and unexpected interruptions
- Sprint goal: one sentence that defines what success looks like at the end of the sprint
- Stories pulled into sprint must have: title, acceptance criteria, and assignee

#### Phase 3: Sprint Execution
- Daily standup: 15 minutes maximum. Format: what I did, what I'm doing, what's blocking me
- Blockers raised in standup are resolved same-day or escalated within 4 hours
- All code lives in feature branches; nothing is committed directly to `main` or `develop`
- PRs are opened early (draft PRs welcome) and reviewed within **1 business day**

#### Phase 4: Sprint Review (Demo)
- Live demo of working software — not slides, not screenshots
- PO accepts or rejects stories against acceptance criteria
- Stakeholders invited; feedback captured in next sprint's backlog

#### Phase 5: Retrospective
- Format: What went well / What went wrong / What we do differently
- Every retro produces **at least one concrete action item** with an owner and a deadline
- If the same issue appears in two consecutive retros, it is escalated to Engineering Lead

---

## 4. Definition of Done (DoD)

A story is **Done** when ALL of the following are true. PO signs off; Engineering Lead spot-checks.

### Code Quality
- [ ] Feature code written and peer-reviewed (minimum 1 approved review)
- [ ] No new linting errors introduced (failing lint blocks merge)
- [ ] Code coverage does not drop below the project's defined threshold (default: 70%)
- [ ] No `TODO` or `FIXME` without a linked issue

### Security
- [ ] Secrets scan passes (Gitleaks — zero tolerance, no false-positive suppression without documented justification)
- [ ] Dependency review passes (no known HIGH or CRITICAL CVEs introduced)
- [ ] SAST scan passes or all findings triaged and dispositioned per `docs/SECURITY-RUNBOOK.md`
- [ ] No hardcoded credentials, API keys, or PII in code or commit history

### Documentation
- [ ] Public-facing changes reflected in relevant docs or CHANGELOG
- [ ] Complex logic has inline comments explaining **why**, not **what**
- [ ] New environment variables documented in `.env.example`

### Testing
- [ ] Unit tests written for new business logic
- [ ] Integration tests updated if API contracts changed
- [ ] Manual smoke test completed on staging environment

### Deployment
- [ ] Feature flag implemented for high-risk changes (optional for low-risk)
- [ ] Rollback plan documented in PR description if deployment is non-trivial
- [ ] Monitoring/alerting confirmed active for new functionality

---

## 5. Branching Strategy

We follow **GitHub Flow** (simplified trunk-based development):

```
main ──────────────────────────────────────────────────── (always deployable)
  └─── feature/ISSUE-123-short-description
  └─── fix/ISSUE-456-bug-name
  └─── hotfix/critical-security-patch
  └─── release/v1.2.0 (only if release cadence requires staging)
```

### Branch Rules (enforced by branch protection — non-negotiable):

| Rule | Reason |
|------|--------|
| No direct push to `main` | Every change gets a review. No exceptions, including the Engineering Lead. |
| Require 1 approving review | Minimum. Senior developers or leads required for architectural changes. |
| Require status checks to pass | CI must be green before merge. |
| Require branches to be up to date | Prevents merge conflicts and stale code reaching main. |
| No force push | Preserves audit trail. |
| Delete branches after merge | Keeps the repo clean. |

### Branch Naming Convention

```
<type>/<issue-number>-<short-description>

Types: feature | fix | hotfix | chore | docs | security
Example: feature/123-user-authentication
         fix/456-payment-gateway-timeout
         security/789-rotate-jwt-secret
```

---

## 6. Pull Request Process

### PR Template (see `.github/PULL_REQUEST_TEMPLATE.md`)

PRs that skip the template will be sent back. This is not bureaucracy — it is the minimum information a reviewer needs to do their job.

### Review Standards

- Reviews must be **substantive** — "LGTM" alone is not an acceptable review for logic changes
- Security-tagged PRs require review from Engineering Lead or designated security reviewer
- PRs open for more than **3 business days** without action are escalated to Engineering Lead
- PR authors respond to review comments within **1 business day**

### Merge Conditions

1. All CI checks pass
2. All security scans pass (or findings dispositioned per runbook)
3. At least 1 approved review
4. PR description is complete
5. Branch is up to date with `main`

---

## 7. DevSecOps: Three-Layer Security Architecture

The council decision was clear: uniform security gates across all projects create disparate pain. We use a tiered model.

### Layer 1 — Non-Negotiable Core (ALL projects, no exceptions)

| Control | Tool | Gate |
|---------|------|------|
| Secrets detection | Gitleaks | **Merge-blocking** — zero tolerance |
| Branch protection | GitHub native | **Enforced on all protected branches** |
| Dependency review | GitHub Dependency Review | **Merge-blocking on HIGH/CRITICAL CVEs** |
| PR review | GitHub native | **1 required approving review** |

### Layer 2 — Configurable Extensions (opt-in by project, documented in repo)

Projects select the extensions that apply to their stack and risk profile:

| Extension | When to activate | Tool |
|-----------|-----------------|------|
| SAST — Python | Python projects | Bandit or Semgrep |
| SAST — JavaScript/TypeScript | JS/TS projects | ESLint security rules + Semgrep |
| SAST — Java/Kotlin | JVM projects | SpotBugs + Semgrep |
| SAST — Go | Go projects | gosec + Semgrep |
| Container scanning | Projects with Dockerfiles | Trivy |
| DAST | Public-facing APIs | OWASP ZAP (staging environment) |
| License compliance | All production services | FOSSA or similar |

**How to activate:** Add the relevant workflow file from `.github/workflows/extensions/` to your repo's `.github/workflows/` directory.

### Layer 3 — The Human Layer (adoption depends on this)

- Every SAST finding links to a runbook entry in `docs/SECURITY-RUNBOOK.md`
- Every workflow failure message ends with: *"Unsure what to do? See docs/SECURITY-RUNBOOK.md or ping @template-owner"*
- CODEOWNERS explicitly names who reviews security-tagged PRs
- New developers complete the security onboarding in `docs/ONBOARDING.md` before their first PR

### Security Finding Disposition

When a security scan flags a finding, the developer has four options:

| Disposition | When appropriate | Process |
|------------|-----------------|---------|
| **Fix** | Vulnerability is real and fixable | Fix it. Default path. |
| **Accept** | Risk is understood and accepted | Engineering Lead approval required. Document in PR. |
| **False positive** | Tool is wrong | Document evidence in PR. Engineering Lead confirms. |
| **Defer** | Fix requires architectural change | Create issue. Set sprint milestone. Engineering Lead approval. |

No finding may be silently suppressed (e.g., added to `.gitleaksignore` without a PR comment and approval).

---

## 8. Container-First Deployment

Docker images are the **primary deployment vehicle** for all projects. Every application ships as a container image. This is not optional — it is the baseline.

### Why Container-First

| Concern | What it solves |
|---------|---------------|
| Environment consistency | The container IS the environment. "Works on my machine" is not a valid failure mode |
| Security boundary | Non-root user, minimal OS surface, immutable image digest per release |
| Auditability | Every image is tagged with its git SHA and version. You know exactly what code is running |
| Rollback | A previous image digest is always available. Rollback = redeploy previous digest |
| Parity | Developers run the same image locally that CI tests and production runs |

### The Container Workflow

```
Developer machine:            docker compose up
                              └─ app + postgres + services — same stack, local data

PR opened:                    ci.yml → docker-build job
                              └─ builds image → Trivy scan → MERGE-BLOCKING on HIGH/CRITICAL CVEs

Tag pushed (vX.Y.Z):          release.yml → docker-build-push job
                              └─ builds image → pushes to GHCR with semver tags + sha tag
                              └─ outputs image DIGEST (immutable)

Deploy staging:               pull image by DIGEST (not :latest)
Deploy production:            pull SAME DIGEST as staging → identical bytes in both envs
```

### Container Standards

**Dockerfile rules:**
- Multi-stage builds are required — builder stage separate from runtime stage
- Runtime stage runs as a non-root user (uid 1001)
- `HEALTHCHECK` instruction is required — orchestrators use this to determine readiness
- Build args `APP_VERSION`, `GIT_SHA`, and `BUILD_DATE` must be passed and applied as OCI labels
- `.dockerignore` must exist — no `.env` files, `node_modules`, `.git`, or test artefacts in the image

**Image tagging (enforced by `release.yml`):**
```
ghcr.io/org/repo:1.2.3       ← exact version tag — USE THIS for deployments
ghcr.io/org/repo:1.2         ← minor version alias
ghcr.io/org/repo:latest      ← points to latest release (do not depend on this in prod)
ghcr.io/org/repo:sha-abc1234 ← git sha (for debugging)
```

**Deploy by digest, never by tag:**
```bash
# CORRECT — immutable, verifiable
docker pull ghcr.io/org/repo@sha256:abc123def456...

# WRONG — :latest could be overwritten between staging and prod deploy
docker pull ghcr.io/org/repo:latest
```

### Local Development with Docker

Every repo includes a `docker-compose.yml`. Start the full stack with:

```bash
docker compose up          # Start app + database
docker compose up --build  # Rebuild after code changes
docker compose down -v     # Wipe state (fresh database)
```

See `.env.example` for all required variables. The `DB_*` variables control the Compose database service. The `CONTAINER_REGISTRY` and `IMAGE_NAME` variables are used by CI workflows.

---

## 9. CI/CD Pipeline

### Pipeline Stages (in order)

```
Trigger: PR opened or updated
│
├── 1. LINT & FORMAT              (fail fast — catches style issues immediately)
├── 2. BUILD                      (fail fast — catches compilation errors)
├── 3. UNIT TESTS                 (fail fast — runs fastest tests first)
├── 4a. SECRETS SCAN (Gitleaks)   (Layer 1 — merge-blocking)
├── 4b. DOCKER BUILD + TRIVY      (Layer 1 — merge-blocking on HIGH/CRITICAL CVEs)
├── 5. DEPENDENCY REVIEW          (Layer 1 — merge-blocking on HIGH/CRITICAL)
├── 6. SAST                       (Layer 2 — merge-blocking if activated)
└── 7. INTEGRATION TESTS          (may be skipped for draft PRs)

Trigger: Tag pushed (vX.Y.Z)
├── 1–7 (all checks repeated)
├── 8. BUILD & PUSH IMAGE TO GHCR
├── 9. TRIVY SCAN ON RELEASED IMAGE
├── 10. CREATE GITHUB RELEASE
├── 11. DEPLOY to staging (auto — uses image digest)
└── 12. DEPLOY to production (manual approval gate)
```

### Pipeline Rules

- **Fast stages first** — developers get feedback within 2 minutes on the most common failure modes
- **No skipping checks** — CI must pass. There is no "I'll fix it in the next commit"
- **Flaky tests are bugs** — any test that fails non-deterministically is tracked as a P1 bug on the test itself
- **Build artefacts are immutable** — the image digest pushed by `release.yml` is what deploys to staging, then to production. No rebuilding on deploy.

---

## 10. Release Management

### Versioning: Semantic Versioning (SemVer)

```
MAJOR.MINOR.PATCH

MAJOR: Breaking changes (API incompatibility, destructive migrations)
MINOR: New features (backwards compatible)
PATCH: Bug fixes, security patches (backwards compatible)
```

### Release Process

1. Ensure all features for the release are merged to `main` and CI is green
2. Update `CHANGELOG.md` with the release version entry
3. Push a SemVer tag from `main`: `git tag -a vX.Y.Z -m "Release vX.Y.Z" && git push origin vX.Y.Z`
4. `release.yml` triggers automatically — it validates, builds the container image, pushes to GHCR, and creates the GitHub Release
5. Staging is deployed automatically using the image digest output by the workflow
6. Engineering Lead approves production deploy in GitHub (Settings > Environments > production)
7. Monitor for 24 hours; rollback by redeploying the previous image digest

**Rollback:** `git tag -d vX.Y.Z` does not undo a release. To roll back, redeploy the previous release's image digest from GHCR. The digest is recorded in the GitHub Release notes.

### CHANGELOG Format

```
## [X.Y.Z] - YYYY-MM-DD

### Added
- Brief description of new features

### Changed
- Breaking changes noted with ⚠️ BREAKING

### Fixed
- Bug fixes with issue references (#123)

### Security
- Security fixes always listed separately with CVE reference if applicable
```

---

## 11. Incident & Hotfix Process

### Severity Levels

| Severity | Definition | Response Time |
|----------|-----------|--------------|
| P0 | Production down or data breach | Immediate — all hands |
| P1 | Major feature broken in production | 2 hours |
| P2 | Minor feature broken, workaround exists | 1 business day |
| P3 | Cosmetic or low-impact issue | Next sprint |

### Hotfix Process (P0/P1)

1. Branch from `main`: `hotfix/<description>`
2. Fix and write a regression test
3. PR with Engineering Lead as required reviewer
4. Skip the queue — hotfixes are reviewed immediately
5. Merge, tag as patch release, deploy
6. Blameless post-mortem within 48 hours

---

## 12. Migration Path for Existing Projects

Projects that existed before this SDLC was introduced are not exempt — they are on a transition timeline.

### Migration Phases

| Phase | Timeline | Action |
|-------|----------|--------|
| 0 | Week 1 | Engineering Lead audits all existing repos |
| 1 | Weeks 2–3 | Layer 1 controls applied to all existing repos (branch protection + secrets scan) |
| 2 | Weeks 4–6 | Layer 2 extensions selected and activated per repo |
| 3 | Weeks 7–8 | Onboarding docs and CONTRIBUTING.md added to each repo |
| 4 | Week 9 | Full compliance. No permanent exemptions. |

Tracked in `docs/MIGRATION.md`. Engineering Lead signs off on each repo's completion.

---

## 13. Escape Hatch: Formal Exception Process

Projects may formally deviate from non-core standards (Layer 2 and process steps). **Layer 1 has no exception process.** It is always on.

### Exception Request

1. Developer opens an issue in the template repository titled: `EXCEPTION: [project] — [what] — [why]`
2. Engineering Lead reviews within 5 business days
3. If approved: exception is documented in the project's `CONTRIBUTING.md` under "Exceptions to Standard"
4. Exception is reviewed quarterly — it expires unless renewed

---

## 14. SDLC Health Review (Quarterly)

The Engineering Lead runs a quarterly review. Agenda:

1. Which failure modes has the SDLC prevented this quarter?
2. Which rules generated friction without preventing failure?
3. Are any templates or workflows outdated?
4. Are exception requests accumulating? (If yes: the standard is wrong, not the projects.)
5. Update SDLC version and document changes

---

*"The template is infrastructure. Culture is the actual system."*
