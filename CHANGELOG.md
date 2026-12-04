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

- `AGENTS.md`: orientation for AI assistants and outside contributors — closed decisions, dated verified facts, forbidden claims, contribution routes, and why the project does not use a GitHub wiki
- `docs/quality/tenancy-isolation-tests.md`: tenant isolation test specification with a twelve-item threat model, six test levels (schema conformance through adversarial canary scanning), fixtures, exit criteria and anti-patterns
- `infra/terraform/`: Cloud SQL module plus staging and production environments — private IP only, TLS enforced, PITR, deletion protection, capped disk autoresize, audit flags
- `Terraform` workflow: format check and `terraform validate` per environment, no credentials required; explicitly not a plan gate
- Identity Platform versus Firebase Authentication resolved by direct inspection of Google's covered list: Identity Platform is covered, Firebase Authentication is not
- Source rows S63a (Identity Platform footnote 22 constraints) and S65 status corrected from unverified secondary to confirmed
- ADR-0007: tenancy model — pooled schema with row-level security by default, dedicated database on demand, environments always separate
- `docs/architecture/cloud-services.md`: managed-service specification with BAA status per service, staged cost model for prototype, pilot and production, and an honest comparison against Supabase, Firebase-only, AWS and PaaS hosts
- `Tenant` added to the domain model with a tenancy section (§4.4), decision D9, and open item O-14
- Source register rows S63-S65: Google BAA coverage, Cloud SQL pricing, and the unverified report that Firebase Authentication is not covered
- New Jersey DDD incident research (S30-S44) and nine matrix rows: level-based deadlines, two-hour guardian notice, hotline duty, UpDoc/NJIRMS channels, DT101 death reporting, county routing, and the N.J.A.C. 10:44A-2.2 organisational obligation
- Requirements REQ-010 (level classification), REQ-011 (notification fan-out) and REQ-012 (filing channel adapter), forced by the NJ research
- REQ-004 expanded in the SysML model into eight shall-clauses with rationale and verification cases
- `docs/quality/`: standards map (ISO/IEC/IEEE 15288, 12207, 29148, 42010, IEEE 1012, 29119, ISO/IEC 25010), V&V plan with integrity levels, and regression strategy covering code and rule regression
- ADR-0005 (Lovable scoped to prototypes) and ADR-0006 (free tier versus PHI boundary)
- `docs/reviews/contributions/` intake mechanism with template, rules and synthesis log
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

- ADR-0006 H-01 and H-02 resolved; Identity Platform constraints recorded as binding rather than assumed
- ADR-0006 corrected: a BAA is account-level over listed products, not simply unavailable on free tiers; the no-PHI-on-free-tier rule is retained for four independent reasons (no SLA, quota suspension, uncovered neighbours, unreviewed logging)
- README documents the quality set, review intake and the prototype-hosting boundary
- `rules/NJ/README.md` records NJ research, five blockers and planned rule IDs
- Handoff gains questions 9 and 10 on the PHI boundary and verification independence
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
