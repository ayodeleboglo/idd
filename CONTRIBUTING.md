# Contributing Guide

> This document exists for one reason: to give you everything you need to open a PR that gets merged on the first try. Read it once. Refer back to specific sections as needed.

---

## If You Are an AI Assistant

Read [AGENTS.md](AGENTS.md) first. It lists the decisions that are closed, the facts that are verified and dated, the claims that are forbidden, and where an outside opinion is actually useful. A review that reopens D1-D9 without an ADR, or adds a rule whose source is `unverified`, will be closed without discussion.

Outside opinions go in `docs/reviews/contributions/` as a pull request, one file per reviewer, using the template there. Do not push directly to `main`, and do not add a GitHub wiki: the wiki is a separate repository outside review, CI and CODEOWNERS, so it would become a second, unaudited source of truth for a project whose value is traceability.

## Before Your First PR

1. Read `docs/ONBOARDING.md` — it walks you through environment setup and your first PR exercise
2. Run `./scripts/setup.sh` — this installs pre-commit hooks that run Gitleaks locally before you push
3. Confirm `./scripts/healthcheck.sh` passes

---

## Branch Naming

```
<type>/<issue-number>-<short-description>

feature/123-user-authentication
fix/456-payment-timeout
hotfix/critical-cve-patch
chore/789-update-dependencies
docs/012-api-documentation
security/345-rotate-jwt-secret
```

**Rules:**
- Always include an issue number (open one first if it doesn't exist)
- Use hyphens, not underscores or spaces
- Keep descriptions short — 3–5 words maximum
- Use lowercase only

---

## Commit Messages

We follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <short description>

<optional body: why this change, not what>

<optional footer: BREAKING CHANGE, closes #issue>
```

**Types:** `feat` · `fix` · `docs` · `chore` · `test` · `security` · `refactor` · `perf`

**Examples:**
```
feat(auth): add JWT refresh token rotation
fix(payment): handle gateway timeout gracefully
security(deps): upgrade axios to 1.6.0 (CVE-2023-45857)
docs(api): add endpoint documentation for /users
```

**Rules:**
- Present tense ("add" not "added")
- No period at the end of the description
- Keep the description under 72 characters
- Body explains **why**, not **what** — the diff shows what

---

## Opening a Pull Request

### Step 1: Check the basics

- [ ] Your branch is up to date with `main`
- [ ] `./scripts/healthcheck.sh` passes
- [ ] All local tests pass
- [ ] No secrets in your commits (pre-commit hook confirms this — trust it)

### Step 2: Open the PR

Use the PR template. Every section must be filled in — "N/A" is acceptable, empty is not.

### Step 3: CI passes

All checks must pass before requesting review. If a check fails, fix it before pinging a reviewer. If you don't understand a failure, see `docs/SECURITY-RUNBOOK.md` or ask in the team channel.

### Step 4: Request review

- Tag the appropriate reviewer based on `CODEOWNERS`
- For architectural changes: Engineering Lead review required
- For security-tagged PRs: Engineering Lead or designated security reviewer required

---

## Review Expectations

**As a PR author:**
- Respond to all review comments within 1 business day
- If you disagree with a comment, say so and explain why — don't just quietly ignore it
- Mark conversations as resolved only when the underlying concern is addressed (not just acknowledged)

**As a reviewer:**
- Complete reviews within 1 business day
- "LGTM" alone is not acceptable for logic changes — say what you reviewed and that it's correct
- Distinguish between blocking concerns (must fix) and suggestions (nice to have) — use GitHub's "Request changes" vs "Approve with comments"

---

## CI Security Checks

Our CI runs security scans on every PR. These are not optional. If a check blocks your PR:

| Check | What to do |
|-------|-----------|
| Gitleaks (secrets) | `docs/SECURITY-RUNBOOK.md` Section 1 |
| Dependency review | `docs/SECURITY-RUNBOOK.md` Section 2 |
| SAST | `docs/SECURITY-RUNBOOK.md` Section 3 |
| Container scan | `docs/SECURITY-RUNBOOK.md` Section 4 |

The runbook tells you exactly what each finding means and what your options are.

---

## Definition of Done

Your PR is ready to merge when:

- [ ] All CI checks pass (no exceptions for Layer 1 controls)
- [ ] All security findings resolved or formally dispositioned (see runbook)
- [ ] At least 1 approved review from a required reviewer
- [ ] All review comments resolved
- [ ] PR template complete
- [ ] Branch up to date with `main`
- [ ] For features: acceptance criteria from the issue are met and confirmed by PO

---

## What Gets Rejected

PRs will be sent back (not closed — sent back for fixes) if they:

- Skip the PR template
- Have CI checks failing
- Have unsuppressed security findings without a documented disposition
- Add dependencies with HIGH/CRITICAL CVEs without Engineering Lead approval
- Include commented-out code without a linked issue and explanation
- Have no tests for new business logic
- Have commits that mix multiple unrelated changes (split them)

These aren't arbitrary rules. Each one exists because of a specific failure mode.

---

## Review Contributions (Outside Reviewers, Including Models)

Review input is welcome before any code exists, and it is recorded in the repository rather than in a chat thread. This applies to humans and to AI reviewers alike.

1. Read [`docs/reviews/ai-handoff.md`](docs/reviews/ai-handoff.md) first — it states what is under review and what is already decided.
2. Copy [`docs/reviews/contributions/_TEMPLATE.md`](docs/reviews/contributions/_TEMPLATE.md) to `docs/reviews/contributions/YYYY-MM-<reviewer>.md`.
3. Fill every section. `Files actually read:` is mandatory: a review of a file you could not open is not a review.
4. Label factual claims `verified`, `plausible` or `unsourced`, and cite regulations with a URL. Register every URL in [docs/architecture/sources.md](docs/architecture/sources.md) in the same commit; CI checks it.
5. Open a PR, or paste the file into an issue and the owner commits it unmodified with attribution.

Constraints that apply to review contributions:

- **Do not edit another reviewer's file**, and do not rewrite the design documents in a review PR.
- **Challenge accepted decisions explicitly** ([ADR-0001 to 0006](docs/architecture/adr/)) rather than designing around them.
- **Never include real personal data** — no client, family member or staff names, even as examples.
- **Agreement is not a contribution.** "Looks good" tells us nothing; the design has already had internal review.

---

## Exceptions to Standard

[This section is populated by the Template Owner when formal exceptions are approved. See `docs/SDLC.md` Section 12.]

---

## Questions

| Question | Resource |
|----------|---------|
| Why does this rule exist? | `docs/SDLC.md` |
| What does this CI failure mean? | `docs/SECURITY-RUNBOOK.md` |
| How do I request an exception? | `docs/SDLC.md` Section 12 |
| Who reviews what? | `CODEOWNERS` |
| General process questions | Engineering Lead |
