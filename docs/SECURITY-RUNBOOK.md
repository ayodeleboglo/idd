# Security Finding Runbook

> **Who this is for:** Any developer who has a CI security check failure on their PR.  
> **Bottom line:** Every finding has a disposition. You pick one. You document it. Engineering Lead approves anything that isn't "Fix."

---

## Quick Reference: What Fired and What To Do

| Tool | Finding type | First action |
|------|-------------|-------------|
| Gitleaks | Potential secret | → Section 1 |
| Dependency Review | Vulnerable package | → Section 2 |
| Bandit / Semgrep / gosec | Code vulnerability | → Section 3 |
| Trivy | Container vulnerability | → Section 4 |
| OWASP ZAP | Runtime vulnerability | → Section 5 |

---

## Section 1: Gitleaks — Secret Detection

**What it detects:** API keys, tokens, passwords, private keys, connection strings embedded in code or commit history.

### Is it a real secret or a false positive?

**Real secret indicators:**
- It's an actual key/token you use in your environment
- It has the format of a known service (AWS `AKIA...`, GitHub `ghp_...`, Stripe `sk_live_...`)
- It was pulled from your `.env` file or shell environment

**False positive indicators:**
- It's a test placeholder string
- It's a constant that looks like a key format but isn't (e.g., a regex pattern)
- It's example documentation

### If Real: 5-Step Response

1. **Rotate immediately** — Go to the service dashboard and invalidate/regenerate the credential NOW. Do not wait.
2. **Assume compromised** — Treat the credential as having been read by a third party
3. **Remove from code** — Move to environment variable. See `.env.example` for the pattern.
4. **Clean git history:**
   ```bash
   # Option A: Interactive rebase (if secret is in last few commits)
   git rebase -i HEAD~3
   # Mark the commit with the secret as "edit", remove the secret, amend

   # Option B: git filter-branch (if secret is older)
   # Ask Engineering Lead — this is destructive and needs coordination
   ```
5. **Notify Engineering Lead** — They confirm rotation and add to incident log

### If False Positive: 2-Step Response

1. Add a comment to your PR explaining exactly why it's a false positive
2. Tag `@template-owner` — they will add the allowlist entry to `.gitleaks.toml`

**You do not edit `.gitleaks.toml` yourself.** It is CODEOWNERS-protected.

---

## Section 2: Dependency Review — Vulnerable Package

**What it detects:** Dependencies with known CVEs (Common Vulnerabilities and Exposures) at HIGH or CRITICAL severity.

### Decision Tree

```
Is there a fixed version available?
├── YES → Upgrade the package. Done.
└── NO → Is there an alternative package?
    ├── YES → Evaluate switching. Discuss with Engineering Lead.
    └── NO → Is the vulnerable code path reachable in our application?
        ├── NO (can be proven) → Accept finding with documented justification
        └── YES or UNKNOWN → Engineering Lead decides. Do not merge without approval.
```

### Upgrading a Dependency

```bash
# npm
npm update [package] --save

# pip
pip install [package]==NEW_VERSION

# Go
go get [module]@NEW_VERSION

# Then: run your tests. Dependency upgrades can introduce breaking changes.
```

### Accepted CVE Documentation Format

If Engineering Lead approves accepting a CVE, add this to your PR description:

```
## Accepted Security Finding
- CVE: [CVE-YYYY-NNNNN]
- Package: [name@version]
- Severity: HIGH / CRITICAL
- Reason not upgraded: [explanation]
- Code path reachable: NO — [evidence]
- Approved by: @engineering-lead
- Review date: [date] — will be re-evaluated if fix becomes available
```

---

## Section 3: SAST — Static Analysis Finding

SAST tools (Bandit, Semgrep, gosec, ESLint security rules) flag code patterns that match known vulnerability classes. Not all findings are exploitable in your context.

### Common Finding Types and What They Mean

| Finding | Plain English | Typical fix |
|---------|--------------|------------|
| SQL Injection risk | String concatenation in a database query | Use parameterised queries |
| Command injection | `os.system()` with user input | Use `subprocess.run()` with argument list |
| Hardcoded password | Literal string in an auth check | Use environment variable |
| Insecure random | `Math.random()` or `random.random()` in security context | Use `crypto.randomBytes()` or `secrets.token_hex()` |
| Path traversal | User-controlled file path without validation | Validate and sanitise the path |
| Insecure deserialization | `pickle.loads()` or `eval()` on untrusted data | Use safe alternatives |
| Missing TLS verification | `verify=False` in requests | Remove the override |
| Weak cipher | MD5 or SHA1 in security context | Use SHA-256 or stronger |

### Finding Dispositions (choose one, document it in PR)

**Fix (default):** Fix the code. If you don't know how, this runbook, Google, and your team are here.

**False positive:** The tool is wrong. Your PR comment must include:
- The specific finding (file + line + rule ID)
- Why it is wrong (e.g., "This MD5 is used for cache key generation, not authentication")
- Engineering Lead must confirm

**Accept:** The vulnerability is real but the risk is acceptable. Engineering Lead must approve. Document:
- The finding
- Why the code path is not exploitable in your context
- What monitoring or mitigating control compensates

**Defer:** Fixing requires architectural change beyond this PR scope. Must include:
- A linked GitHub Issue for the remediation
- A sprint milestone
- Engineering Lead approval

### Suppressing a Finding in Code

If a finding is a false positive AND Engineering Lead has confirmed it, you may add a suppression comment:

```python
# Bandit
result = hashlib.md5(cache_key.encode()).hexdigest()  # nosec B303 — cache key only, not security use

# ESLint
eval(expression); // eslint-disable-line no-eval -- evaluated expression is build-time constant, see issue #123

# Semgrep
query = f"SELECT * FROM cache WHERE key = '{key}'"  # nosemgrep: sql-injection -- parameterised in ORM layer
```

**No suppression comment without an explanation.** Comments that just say `# nosec` or `// eslint-disable-line` without a reason will be rejected in code review.

---

## Section 4: Trivy — Container Scanning

**What it detects:** Vulnerabilities in base images and installed OS packages within Docker containers.

### Triage Priority

1. **OS package vulnerabilities in the base image** — Update to a newer base image tag or switch to a minimal distro (e.g., `alpine`, `distroless`)
2. **Application dependency vulnerabilities** — Same as Section 2 above
3. **Configuration issues** — Running as root, exposed secrets in ENV, unnecessary capabilities

### Updating a Base Image

```dockerfile
# Before
FROM node:18

# After (pin to minor version for reproducibility, update regularly)
FROM node:18.20-alpine3.19
```

Run `trivy image [your-image]` locally before pushing.

### Accepted Container Findings

Follow the same documentation format as Section 2. Engineering Lead approval required.

---

## Section 5: OWASP ZAP — Dynamic Analysis (Staging)

DAST runs against the deployed staging environment. Findings here are runtime vulnerabilities — things that only appear when the application is actually running.

### Common DAST Findings

| Finding | What it means | Fix |
|---------|--------------|-----|
| Missing security headers | HTTP response doesn't include Content-Security-Policy, X-Frame-Options, etc. | Add to web server or app middleware config |
| Cookie without Secure/HttpOnly | Session cookies can be intercepted or read by JavaScript | Set `Secure; HttpOnly; SameSite=Strict` on all auth cookies |
| CORS misconfiguration | API allows requests from arbitrary origins | Whitelist specific allowed origins |
| Information disclosure | Error messages or stack traces returned to client | Suppress in production; log server-side |
| Open redirect | User-controlled URL in redirect | Validate against allowlist |

### DAST findings are always reviewed before production deployment.

If DAST fires on a staging deploy, Engineering Lead reviews before the production promotion is approved.

---

## Escalation

If you are unsure about a finding disposition — don't suppress it. Escalate.

| Situation | Contact |
|-----------|---------|
| Real secret exposed | Engineering Lead — immediately |
| Unsure if finding is exploitable | Engineering Lead |
| Need `.gitleaks.toml` updated | Template Owner |
| Finding suggests architectural issue | Engineering Lead |
| DAST finding in staging | Engineering Lead before production deploy |

---

*"Scanners flag; engineers triage; leads decide."*
