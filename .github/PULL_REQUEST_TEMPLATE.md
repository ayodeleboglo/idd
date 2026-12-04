## What does this PR do?

<!-- 
  One paragraph. What changed and why? If this is a feature, what does it enable?
  If this is a fix, what was broken and how is it now correct?
  If this is a security patch, reference the CVE or finding.
-->

## Related Issue

<!-- Link the issue this PR addresses. PRs without a linked issue will be questioned. -->
Closes #[issue-number]

## Type of Change

<!-- Check all that apply -->
- [ ] Feature (new capability)
- [ ] Bug fix (corrects broken behaviour)
- [ ] Security fix (addresses vulnerability — tag this PR with the `security` label)
- [ ] Performance improvement
- [ ] Refactor (no functional change)
- [ ] Documentation
- [ ] Dependency update
- [ ] Breaking change ⚠️

## How Has This Been Tested?

<!-- What did you test? How? A reviewer cannot assess your PR without this. -->
- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual smoke test on local/dev environment
- [ ] No testing required — explain why: _______________

## Security Checklist

<!-- 
  EVERY PR must complete this section. "N/A" is acceptable. Empty is not.
  These checks protect the team. They are not optional.
-->
- [ ] No secrets, API keys, tokens, or credentials in this PR
- [ ] No new dependencies with HIGH or CRITICAL CVEs (Dependency Review will catch this)
- [ ] Environment variables added to `.env.example` if new ones introduced
- [ ] User input is validated and sanitised where applicable
- [ ] SQL queries use parameterised inputs (no string concatenation)
- [ ] SAST scan passed — or findings dispositioned below ↓

**Security finding dispositions (if applicable):**

<!-- 
  If SAST, Gitleaks, or Dependency Review flagged anything:
  List each finding, its disposition (fix/accept/false-positive/defer), and your reasoning.
  Engineering Lead approval required for anything other than "fix".
  
  Example:
  - bandit B301 in tests/test_serializer.py — False positive: test uses a mock object, not live pickle.loads()
-->

## Definition of Done Checklist

- [ ] Acceptance criteria from the linked issue are met
- [ ] All CI checks pass
- [ ] Code coverage did not drop below project threshold
- [ ] No new linting errors
- [ ] Inline comments added for any non-obvious logic
- [ ] Relevant documentation updated (README, CHANGELOG, API docs)
- [ ] CHANGELOG.md entry added (for features and bug fixes)

## Deployment Notes

<!-- 
  Anything the team needs to know before or after deploying this?
  - Database migrations required?
  - New environment variables that need to be set in production?
  - Feature flag to enable/disable?
  - Rollback plan if something goes wrong?
  
  If none, write "No deployment considerations."
-->

## Screenshots / Evidence (if applicable)

<!-- 
  For UI changes: before/after screenshots.
  For API changes: curl examples or Postman output.
  For security fixes: scan results before and after.
-->
