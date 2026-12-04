# Migration Guide: Existing Projects → Standard SDLC

> **Owner:** Engineering Lead  
> **Purpose:** Track and coordinate the adoption of the standard SDLC across all pre-existing repositories.  
> **No permanent exemptions.** Projects get a dated transition window, not a free pass.

---

## Migration Timeline

| Phase | Timeline | Action |
|-------|----------|--------|
| 0 | Week 1 | Engineering Lead audits all existing repos |
| 1 | Weeks 2–3 | Layer 1 controls applied to all repos |
| 2 | Weeks 4–6 | Layer 2 extensions selected and activated per repo |
| 3 | Weeks 7–8 | CONTRIBUTING.md and ONBOARDING.md added |
| 4 | Week 9 | Full compliance sign-off |

---

## Migration Tracker

Engineering Lead updates this table as each repo is migrated. Add a row per repository.

| Repository | Phase 0 (Audit) | Phase 1 (Layer 1) | Phase 2 (Layer 2) | Phase 3 (Docs) | Phase 4 (Done) | Notes |
|-----------|-----------------|------------------|------------------|----------------|----------------|-------|
| _example-repo_ | ✅ 2026-05-13 | ⬜ | ⬜ | ⬜ | ⬜ | Node.js API — Semgrep activated |
| _add your repos here_ | | | | | | |

**Status key:** ✅ Complete · 🔄 In progress · ⬜ Not started · ⚠️ Blocked

---

## Phase 0: Audit Checklist (per repo)

Engineering Lead completes this for each existing repository:

- [ ] Repo identified and documented in tracker above
- [ ] Current branch protection rules documented (if any)
- [ ] Current CI/CD workflows inventoried
- [ ] Tech stack identified (language, framework, deployment target)
- [ ] Open PRs and active branches assessed — migration timing agreed with team
- [ ] Layer 2 extensions selected (see `docs/SDLC.md` Section 7)
- [ ] Migration window agreed with project team

---

## Phase 1: Layer 1 Controls (per repo)

These are applied by the Engineering Lead or a designated engineer. They do not require the project team to change their workflow significantly.

**Branch protection rules — apply via GitHub Settings > Branches:**

```
Branch name pattern: main
✅ Require a pull request before merging
  ✅ Require approvals: 1
✅ Require status checks to pass before merging
  ✅ Require branches to be up to date before merging
  Add status checks: [list your CI check names here]
✅ Do not allow bypassing the above settings
✅ Restrict who can push to matching branches (Engineering Lead only)
```

**Gitleaks secrets scan — add to `.github/workflows/`:**

Copy `ci.yml` from the template repo. The secrets scan job is included by default.

**Dependency review — enable in GitHub Settings:**

```
Security > Code security and analysis:
✅ Dependency graph
✅ Dependabot alerts
✅ Dependabot security updates
✅ Dependency review enforcement (requires GitHub Advanced Security or public repo)
```

**Validation:** Open a test PR with a dummy change. Confirm all Layer 1 checks run and are merge-blocking.

---

## Phase 2: Layer 2 Extensions (per repo)

Based on the Phase 0 audit, activate the relevant extension workflows:

1. Copy the relevant workflow file(s) from the template to `.github/workflows/`
2. Configure tool-specific settings (language version, ruleset, exclusions)
3. Run the scan against the existing codebase before enforcing as merge-blocking
4. Triage existing findings: accept, defer, or fix (document all)
5. Enable as merge-blocking once the backlog of pre-existing findings is resolved

**Important:** Do not enable SAST as merge-blocking on a repo with 200 unfixed pre-existing findings. Triage first, then enforce.

---

## Phase 3: Documentation (per repo)

Add the human layer. Copy and customise from the template:

- [ ] `CONTRIBUTING.md` — customise with project-specific setup steps
- [ ] `docs/ONBOARDING.md` — verify the setup script works for this project
- [ ] `docs/SECURITY-RUNBOOK.md` — link is sufficient if no project-specific additions
- [ ] `CODEOWNERS` — populated with actual team members
- [ ] `README.md` — includes CI badge, setup instructions, and link to SDLC

---

## Phase 4: Sign-off (per repo)

Engineering Lead completes this sign-off for each repository:

```
Repository: ___________________________
Date: _________________________________
Engineering Lead sign-off: ____________

Layer 1 controls active: ✅ / ⬜
Layer 2 controls active and merge-blocking: ✅ / ⬜ / N/A
CONTRIBUTING.md present: ✅ / ⬜
ONBOARDING.md verified working: ✅ / ⬜
CODEOWNERS populated: ✅ / ⬜
Existing security findings resolved or formally accepted: ✅ / ⬜

Exceptions approved (if any):
- [Exception 1: description + approval date]

Notes:
```

---

## Handling Resistance

Some teams will push back on adoption. The most common objections and responses:

**"This will slow us down."**
Layer 1 adds ~2 minutes to CI per PR. The first time it catches a secret before it reaches production, it saves days. The process was designed to be minimal — only what has actually prevented failures.

**"Our project is different / special."**
Use the formal exception process in `docs/SDLC.md` Section 12. If the standard genuinely doesn't fit, the exception is approved and documented. If the exception gets approved for half the projects, the standard needs updating.

**"We'll do it after the current release."**
Layer 1 can be applied without interrupting existing branches. The migration window exists for a reason — use it to time the rollout sensibly, not to defer indefinitely.

---

*"The template's value compounds only if existing work converges." — Council verdict*
