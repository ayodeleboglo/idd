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

- Branch protection on `main`: pull request required, one approval, CODEOWNERS review, four required check aggregates, stale approvals dismissed, force pushes blocked, secret-scanning push protection on
- `.github/CODEOWNERS` and `.github/dependabot.yml` (weekly, grouped, five ecosystems)
- `docs/architecture/branching-and-review.md`: branches belong to changes not tools, the gate is checks plus a human, and a model-by-artifact reviewer table with calibration rules
- `docs/quality/lovable-export-review.md` and `scripts/check_generated_ui.sh`: the export test protocol, five review questions, and a harness proven against seeded bad code — not against Lovable, which remains untested
- **ADR-0009: toolchain and AI boundaries.** Lovable generates the GUI into Git and does not host PHI; Claude writes backend code in pull requests; the owner merges; AI may not decide care, capacity, reportability or rule activation
- `docs/architecture/devsecops.md`: pipeline stages and gates from pre-commit to production, the non-negotiables, a maturity ladder, and an explicit allowed/forbidden table for AI
- Source rows S77 (Lovable security page: SOC 2 and ISO 27001 claimed, no HIPAA/BAA) and S78 (GitHub Actions OIDC)
- **ADR-0008: the product is Cairn.** Brand accepted; repository slug stays `idd`; "IDD" remains a keyword, never the brand. Adoption is conditional on a knockout search in classes 9 and 42 before external use
- `scripts/check_sources.py` and a CI step: any URL in `docs/`, `rules/` or `model/` without a row in the source register fails the build
- Source rows S66..S75 for the vendor category audit behind the naming study
- SysML requirements REQ-013 (scoped consent), REQ-014 (authority domain configuration), REQ-015 (facilities access isolation), REQ-016 (home and work order), with satisfy links, matrix rows and INV-13/14
- `docs/product/naming.md`: category audit, weighted criteria, scored shortlist, recommendation (Cairn, runner-up Probity, fallback Attesta) and the clearance steps that must happen before any spend
- `db/migrations/0003_consent_grant.sql` and `db/tests/rls_consent_grant.sql` (C-01..C-12): scoped grants with write-once scope, immutable basis, forward-only status, withdrawal kept, guardian grants requiring evidence, and the deliberate allowance for consent recorded over a refusal. Executed locally and in CI
- `docs/architecture/stakeholders.md`: thirty-six stakeholder roles with what each gives, needs and is missing; ranked gap list; and a consent model separating relationship, authority and assent
- `ConsentGrant` in the domain model — scoped grants per goal, treatment, activity, restriction or sharing, with `assent` recorded even when absent or refused
- `Home` and `WorkOrder` so facilities staff can be given location-scoped access with no access to care records
- Capabilities C-19 to C-26 and processes P-13 to P-18: family engagement, consent scope, facilities, housekeeping, medical coordination, transport, grievance, external providers
- `db/migrations/0002_rls_person_plan_version.sql`: forced RLS, tenant immutability, plan-version freeze, least-privilege grants — **executed** against local PostgreSQL 18.6 with a passing test suite and a negative control
- `db/tests/`: fixture and RLS test suite covering isolation, fail-closed context, cross-tenant writes, immutability, freeze and delete denial
- `infra/scripts/restore-rehearsal.sh`: guarded drill that refuses non-staging targets and never restores over the source
- `docs/architecture/enterprise-architecture.md`: explicit L1-L4 decomposition — ecosystem obligations, eighteen capabilities, value stream stage economics, twelve processes with owners and clocks, and task-level models for incident capture, plan approval, shift execution, classification/filing and intake
- `docs/architecture/ooad-l4.md`: twelve invariants with their enforcement mechanism, aggregate operations, physical schema with composite tenant foreign keys, append-only and immutability triggers, API contracts, error taxonomy, outbox events and transition-level state machine
- VDML extended to activity level: twenty activities with actors, triggers, inputs, outputs and rule references, five exchanges, six defined measures, and two supporting collaborations (jurisdiction extension, agency onboarding)
- ADR-0007 gains the silo exception in detail: qualification criteria, what changes and what does not, provisioning sequence, cost to the product, and a rehearsed exit path
- `docs/quality/restore-rehearsal.md`: staging Cloud SQL drill with baseline capture, isolated restore, ten verification checks including RLS and trigger survival, PITR variant, silo variant, schedule and evidence record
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

- The GitHub wiki and Discussions features are disabled on the repository; docs stay in `docs/`, reviewed like code
- `docs/architecture/ooad-l4.md` now states that migrations are the source of truth and that its DDL is the design view
- `cloud-services.md` gains a nine-item open list (CS-01 to CS-09) covering isolation on the managed instance, restore duration, silo cost and `pg_dump` under forced RLS
- **Corrected:** the claim that `pg_dump` silently exports zero rows under forced RLS was wrong. Measured: the default dump fails loudly; `--enable-row-security` exits 0 and exports zero rows silently. CS-05, restore-rehearsal §5.6 and `db/README.md` now carry the measurement
- Restore rehearsal gains a local procedural dry run (1 second on a 5-row dataset, RLS and policies intact) explicitly labelled as not the Cloud SQL rehearsal
- Restore rehearsal recorded as **not run**, with the blocker stated; the log keeps the row until a real run replaces it
- RLS specification gains an execution log, including the PostgreSQL 16 versus 18 parity caveat
- `cloud-services.md` gains §2.4 separating verified from merely written claims, including Terraform validation results and the absence of any apply
- ooad §7 and the architecture index now point down to L4 rather than implying the component view is the bottom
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
