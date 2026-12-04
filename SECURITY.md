# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| Latest release | ✅ |
| Previous minor | ✅ (security patches only) |
| Older versions | ❌ |

## Reporting a Vulnerability

**Do not open a public GitHub Issue for security vulnerabilities.**

Public issues expose vulnerabilities to everyone, including malicious actors, before a fix is available.

### How to Report

1. **Email:** Send a report to `security@[your-domain]` (or the Engineering Lead directly)
2. **Subject line:** `[SECURITY] Brief description`
3. **Include:**
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact assessment
   - Any suggested mitigations (optional)

### What Happens Next

| Timeline | Action |
|----------|--------|
| 24 hours | Acknowledgement of receipt |
| 72 hours | Initial triage and severity assessment |
| 7 days | Status update on remediation plan |
| 30 days | Target for fix delivery (may vary by severity) |

We will coordinate with you on disclosure timing. We do not pursue legal action against good-faith security researchers.

### Severity Classifications

| Severity | Examples |
|----------|---------|
| **Critical** | Remote code execution, authentication bypass, data breach |
| **High** | Privilege escalation, significant data exposure, SSRF |
| **Medium** | Limited data exposure, CSRF, stored XSS |
| **Low** | Information disclosure, minor configuration issues |

## Internal Security Processes

For internal team members: all security-related work follows the process in `docs/SECURITY-RUNBOOK.md`. Security findings from CI scans are dispositioned per that runbook. Security patches follow the hotfix process in `docs/SDLC.md` Section 10.
