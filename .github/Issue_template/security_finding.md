---
name: Security Finding (Internal)
about: Track a security finding from CI, a code review, or internal audit. NOT for external vulnerability reports — see SECURITY.md for those.
title: "security: [brief description]"
labels: security, triage
assignees: ""
---

<!--
  ⚠️ INTERNAL USE ONLY
  
  This template is for tracking security findings discovered internally
  (from CI scans, code reviews, or internal audits).
  
  If you've found a vulnerability and you're NOT a team member, 
  DO NOT use this template. See SECURITY.md for responsible disclosure.
-->

## Finding Summary

**Tool / Source:** [e.g. Gitleaks, Bandit, Dependency Review, code review]  
**Severity:** Critical / High / Medium / Low  
**CVE (if applicable):** CVE-YYYY-NNNNN  
**Affected component:** [file, package, or system]  

## Description

<!-- What is the vulnerability? Explain in plain terms what an attacker could do. -->

## Reproduction / Evidence

<!-- How was this found? How can it be confirmed? -->

## Proposed Disposition

<!-- Choose one and explain the reasoning -->
- [ ] **Fix** — remediate the vulnerability
- [ ] **Accept** — risk accepted, documented justification below
- [ ] **False positive** — tool is wrong, evidence below
- [ ] **Defer** — architectural change required, milestone set below

**Justification:**

## Remediation Plan

<!-- If fixing or deferring: what needs to change and by when? -->

- [ ] Fix PR: #
- [ ] Target sprint / milestone:
- [ ] Engineering Lead approval: @

## Impact Assessment

- [ ] Is this vulnerability currently exploitable in production?
- [ ] Has any data been accessed or exfiltrated?
- [ ] Is credentials rotation required?
- [ ] Does this require external disclosure?

<!-- 
  If yes to any of the above: escalate to Engineering Lead immediately.
  Do not wait for the next sprint cycle.
-->
