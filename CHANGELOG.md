# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

<!-- 
  Add changes here as you work. Move to a versioned section on release.
  
  Categories:
  - Added: New features
  - Changed: Changes to existing functionality (breaking changes marked ⚠️ BREAKING)
  - Deprecated: Features that will be removed in upcoming releases
  - Removed: Features removed in this release
  - Fixed: Bug fixes (include issue reference #NNN)
  - Security: Security fixes (include CVE if applicable)
-->

### Added

- Architecture documentation set: `docs/architecture/` with OOAD, source register, index and four ADRs
- Regulatory traceability matrix (`docs/compliance/regulatory-matrix.md`) with requirement IDs REQ-001..REQ-009
- Review handoff brief and per-reviewer sections (`docs/reviews/ai-handoff.md`)
- SysML v2 textual requirements model (`model/sysml/idd-platform.sysml`), draft, untested import
- Illustrative VDML value model (`model/vdml/idd-value-model.xml`), explicitly not OMG-conformant
- Rule base: JSON Schema (`rules/schema/rule.schema.json`) and New York draft rules (`rules/NY/incident.rules.yaml`)
- Rule validator (`scripts/validate_rules.py`) enforcing schema, traceability and no-active-rule-on-unverified-source
- `model-validate.yml` CI workflow for rules and models
- Project README describing scope, boundaries and repository structure

### Changed

- README replaced the org template placeholder with project content
- CODEOWNERS placeholders resolved to a real account; `rules/` and `docs/compliance/` flagged as compliance-owned
- ONBOARDING reading order extended with the architecture set
- Removed template `intro` placeholder files from `.github/`, `docs/` and `scripts/`

### Fixed

- Rule schema field renamed `on` -> `trigger`: YAML 1.1 parses a bare `on` key as boolean `true`
- Rule dates quoted so YAML does not coerce them to date objects

### Security

- No security-specific changes in this entry

---

<!-- 
  RELEASE ENTRY FORMAT:
  
  ## [X.Y.Z] - YYYY-MM-DD
  
  ### Added
  - Description of new feature (#issue-number)
  
  ### Changed
  - ⚠️ BREAKING: Description of breaking change
  - Description of non-breaking change
  
  ### Fixed
  - Description of bug fix (#issue-number)
  
  ### Security
  - Upgraded [package] to [version] to address CVE-YYYY-NNNNN
  - Rotated [credential type] after exposure (see incident report)
-->

## [0.1.0] - YYYY-MM-DD

### Added
- Initial project setup from org template
- CI pipeline with Gitleaks secrets scanning and dependency review
- Branch protection rules and CODEOWNERS
- Contributing guide, security policy, and developer onboarding documentation
