# Developer Onboarding Guide

> **Who this is for:** You. Day one. You've just been given access to the GitHub org and you don't know what half the CI failures mean.  
> **Time to complete:** ~2 hours (including your first PR)  
> **Goal:** By the end of this guide, you'll have made a successful PR through the full pipeline and know what to do when something breaks.

---

## Step 1: Understand the System (20 minutes)

Read these in order. Don't skip to the tools.

1. **`docs/SDLC.md`** — How this team works. Why the rules exist. Read Section 7 (DevSecOps) carefully.
2. **`README.md`** then **`docs/architecture/README.md`** — What is being built, and the reading order for the design.
3. **`docs/architecture/ooad.md`** — Actors, domain model, rule base, lifecycles. If you touch `rules/`, read Section 5 first.
4. **`CONTRIBUTING.md`** — How to open a PR. Branch naming. Review expectations.
5. **`docs/SECURITY-RUNBOOK.md`** — What to do when a security scan fails on your PR.

**You will hit a failing security scan in your first week.** That is normal. This is not a failure on your part — it is the system working. The runbook tells you exactly what to do.

---

## Step 2: Set Up Your Local Environment (30 minutes)

### 2.1 Clone the Project

```bash
git clone https://github.com/[org]/[repo].git
cd [repo]
```

### 2.2 Install the Bootstrap Script

Every repo generated from this template includes a setup script:

```bash
chmod +x scripts/setup.sh
./scripts/setup.sh
```

This script installs:
- Project dependencies
- Pre-commit hooks (Gitleaks runs locally before you push — catches secrets before they reach GitHub)
- Required tooling for Layer 2 security extensions active on this project

### 2.3 Confirm Your Environment

```bash
# Run the health check
./scripts/healthcheck.sh

# Expected output:
# [OK] Dependencies installed
# [OK] Pre-commit hooks active
# [OK] Gitleaks installed
# [OK] Branch protection confirmed on remote
```

If anything returns `[FAIL]`, follow the fix instructions printed to the console. If they don't work, ping the Template Owner.

---

## Step 3: Run the Stack Locally with Docker (15 minutes)

This project ships as a container image. Docker is the development environment.

### 3.1 Prerequisites

Make sure `./scripts/setup.sh` has run and Docker is available:

```bash
./scripts/healthcheck.sh
# [OK] Docker x.x.x installed
# [OK] Docker daemon is running
# [OK] Docker Compose v2 available
```

If Docker is not installed: https://docs.docker.com/get-docker/

### 3.2 Start the Stack

```bash
# Start all services (app + database)
docker compose up

# Or in the background:
docker compose up -d

# Watch logs:
docker compose logs -f app
```

The app runs at `http://localhost:3000` (or the port in your `.env`).

### 3.3 Daily Workflow

```bash
# Start:   docker compose up -d
# Stop:    docker compose down
# Rebuild after code changes:  docker compose up --build
# Shell into running container: docker compose exec app sh
# Wipe DB (fresh state):        docker compose down -v
```

**Do not develop outside Docker** unless you have a specific reason. The container IS the environment — what runs here is what CI tests and what ships to production.

### 3.4 Environment Variables

Your `.env` file controls both the app and the Docker Compose services. The file is pre-created by `setup.sh` from `.env.example`. Review it and fill in any `your-*-here` placeholders before starting the stack.

---

## Step 4: Understand the CI Pipeline (15 minutes)

When you open a PR, this runs automatically:

```
1. Lint & Format check         → Fails if code style is wrong
2. Build                       → Fails if the code doesn't compile/import
3. Unit tests                  → Fails if tests fail
4. Secrets scan (Gitleaks)     → MERGE-BLOCKING. See below.
4b. Docker Build + Trivy scan  → MERGE-BLOCKING on HIGH/CRITICAL container CVEs
5. Dependency review           → MERGE-BLOCKING on HIGH/CRITICAL package CVEs
6. SAST (if activated)         → Depends on project config
7. Integration tests           → May take 5–10 minutes
```

**None of these can be skipped.** If a check fails, you fix it. The check exists because something broke without it.

### What Each Failure Means

| Failure | What it means | What to do |
|---------|--------------|-----------|
| Lint | Code style violation | Run `npm run lint --fix` (or language equivalent) |
| Build | Compile error | Fix the error shown in logs |
| Unit tests | Test failed | Fix the test or the code — never delete the test |
| Secrets scan | Potential secret detected | See Section 5 below |
| Docker Build | Container won't build | Fix the Dockerfile or dependency that broke the build |
| Trivy scan | Vulnerable package in container | Upgrade the base image or package — see `docs/SECURITY-RUNBOOK.md` Section 4 |
| Dependency review | Vulnerable package added | Upgrade the package or get Engineering Lead approval |
| SAST | Security finding | See `docs/SECURITY-RUNBOOK.md` |

---

## Step 5: What To Do When Gitleaks Fails (Read This Now)

Gitleaks scans every commit for secrets — API keys, tokens, passwords. If it fires on your PR, **don't panic and don't close the PR.**

### If it's a real secret:

1. **Rotate the secret immediately** — assume it is compromised the moment it touches a commit, even in a branch
2. Remove it from the code (use environment variables — see `.env.example`)
3. Clean the git history: `git rebase -i` or `git filter-branch` (ask Engineering Lead if unsure)
4. Ping Engineering Lead to confirm the secret has been rotated

### If it's a false positive:

1. Add a comment to the PR explaining why it's a false positive (what the string is, why it's not a secret)
2. Engineering Lead reviews and confirms
3. Engineering Lead adds the allowlist entry to `.gitleaks.toml`

**Never add something to `.gitleaks.toml` yourself.** That file is CODEOWNERS-gated.

---

## Step 6: Your First PR (30 minutes)

Your first PR is a structured exercise, not a feature. This is intentional.

### The First PR Checklist

1. Create a branch: `git checkout -b docs/onboarding-[your-name]-verification`
2. Add a line to `docs/TEAM.md` with your name and join date (create the file if it doesn't exist)
3. Commit: `git commit -m "docs: add [your name] to team roster"`
4. Push and open a PR using the PR template
5. Fill out **every section** of the PR template — even the ones that say N/A
6. Watch the CI pipeline run and pass
7. Request review from your Engineering Lead

Your Engineering Lead will review this PR and leave comments. Some will be style nits, some will be substantive. This is the learning moment — respond to every comment.

---

## Step 7: Security Awareness Baseline (15 minutes)

These are the failure modes our process is designed to catch. Understanding them makes the rules make sense.

### Why we block secrets in commits
Git history is permanent. A secret committed and later deleted is still readable in `git log`. It takes one public repo exposure for credentials to be swept by automated scrapers within minutes.

### Why we require PR reviews
Code review catches logic bugs that tests don't. It also distributes knowledge — if only one person understands a component, that's a risk.

### Why we block HIGH/CRITICAL CVEs
A dependency with a known critical vulnerability is an open door. Updating takes minutes. Incident response takes days.

### Why we run SAST
Static analysis catches classes of vulnerability (injection, hardcoded credentials, insecure deserialisation) before they reach code review. False positives are a tradeoff; the runbook helps you deal with them.

---

## Common Gotchas

| Situation | Don't | Do |
|-----------|-------|----|
| Gitleaks fails on a test file | Delete the test value | Replace with `os.environ.get("TEST_KEY", "test-only-placeholder")` |
| Your PR is waiting for review 2 days | Wait indefinitely | Ping the reviewer directly in Slack |
| CI is flaky (test passes locally, fails in CI) | Merge anyway | File a bug on the test; it is a P1 |
| You don't understand a SAST finding | Suppress it | Read `docs/SECURITY-RUNBOOK.md`, then ask |
| You need to push to main quickly | Force push | Create a hotfix branch and fast-track the PR |

---

## Who To Ask

| Question | Ask |
|----------|-----|
| Why does this SDLC rule exist? | `docs/SDLC.md` first, then Engineering Lead |
| What does this Gitleaks finding mean? | `docs/SECURITY-RUNBOOK.md` first, then Template Owner |
| Can we skip this check just this once? | Engineering Lead — and the answer is no for Layer 1 |
| Should this be a feature or a fix branch? | CONTRIBUTING.md |
| How do I request an exception from a standard? | `docs/SDLC.md` Section 12 |

---

*Welcome to the team. Your first job is to make a PR that passes. Everything else follows from that.*
