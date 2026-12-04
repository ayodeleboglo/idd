# Quality and Engineering Standards

> **Status: planned.** No product code exists, so nothing here is being executed yet. What exists is the standard set this project will be held to, and the mapping from each standard to a concrete artifact so the claim is checkable rather than aspirational.

## Why a standards map rather than a certificate

No standard body certifies "a system engineering process was followed". What can be audited is whether each activity has an owner, an artifact, and evidence. This file is that mapping. When a row has no artifact, the row is a gap, not a plan.

## Standards adopted

| Standard | What it covers | How it is applied here | Artifact |
|---|---|---|---|
| **ISO/IEC/IEEE 15288** (systems and software engineering — system life cycle processes) | Whole-system lifecycle: stakeholder needs, requirements, architecture, verification, validation, operation | Structures the project: context, requirements, architecture, V&V, transition | [ooad.md](../architecture/ooad.md), [vv-plan.md](vv-plan.md) |
| **ISO/IEC/IEEE 12207** (software life cycle processes) | Software-specific lifecycle: implementation, integration, qualification | Defines the build/test/release path | [SDLC.md](../SDLC.md), [regression-strategy.md](regression-strategy.md) |
| **ISO/IEC/IEEE 29148** (requirements engineering) | Requirement quality: necessary, unambiguous, verifiable, traceable | Every requirement carries an ID, source and verification method | [idd-platform.sysml](../../model/sysml/idd-platform.sysml), [regulatory-matrix.md](../compliance/regulatory-matrix.md) |
| **ISO/IEC/IEEE 42010** (architecture description) | Architecture description: stakeholders, concerns, viewpoints, rationale | ADRs plus viewpoint-specific diagrams; rationale is mandatory | [docs/architecture/](../architecture/), [adr/](../architecture/adr/) |
| **IEEE 1012** (V&V) | Verification and validation process, independence levels, integrity levels | Defines verification methods and the independence expectation before PHI is handled | [vv-plan.md](vv-plan.md) |
| **ISO/IEC/IEEE 29119** (software testing) | Test processes, documentation, techniques | Test levels and documentation shape | [regression-strategy.md](regression-strategy.md) |
| **ISO/IEC 25010** (quality model) | Product quality characteristics | NFR categories are taken from it: functional suitability, performance, compatibility, usability, reliability, security, maintainability, portability | [ooad.md §7.4](../architecture/ooad.md#74-non-functional-requirements) |
| **NIST SP 800-66 Rev. 2** + HIPAA Security Rule | Security controls for PHI | Control baseline | [SDLC.md](../SDLC.md), [SECURITY-RUNBOOK.md](../SECURITY-RUNBOOK.md) |
| **21 CFR Part 11 principles** | Record integrity, audit trail, e-signature | Benchmark only — **never claimed as compliance**; Part 11 governs FDA-regulated records | [regulatory-matrix.md](../compliance/regulatory-matrix.md) |
| **GAMP 5 style validation** | Risk-based validation of computerised systems, borrowed from regulated manufacturing and clinical data management | Risk-based depth: test depth proportional to patient-safety and regulatory impact, not uniform | [vv-plan.md](vv-plan.md) |
| **WCAG 2.1 AA** | Accessibility | Acceptance criterion for both clients | NFR-10 |

## Explicitly not adopted, and why

| Standard | Why not |
|---|---|
| **IEC 62304 / ISO 14971** (medical device software, risk management) | This product documents and routes support; it does not diagnose or treat. If clinical decision support is ever added, this becomes mandatory and the architecture must be re-reviewed |
| **ISO 13485** (medical device QMS) | Follows the decision above |
| **ONC Health IT certification** | Certification targets EHR products for incentive programmes; not a provider's internal tool. FHIR alignment is used without claiming certification |
| **SOC 2 / HITRUST** | Sensible later if the product is sold to other agencies; premature for a single-agency design |

## Quality objectives

Stated so they can be failed, not so they can be admired.

| ID | Objective | Measure | Status |
|---|---|---|---|
| QO-1 | No requirement is implemented without a test that fails when it breaks | Every REQ has at least one automated or documented verification | Planned |
| QO-2 | A rule change cannot reach production without its tests passing | CI blocks on rule regression suite | Planned |
| QO-3 | A DSP can complete a routine note in under 90 seconds | Timed usability test with two DSPs | Not started |
| QO-4 | No PHI exists outside the production environment | Environment audit; synthetic fixtures only | Policy now |
| QO-5 | Every regulatory claim is traceable to a source with a verification label | Matrix rows labelled; unlabelled claims fail review | Partly enforced |
| QO-6 | Defects found in review are cheaper than defects found in test, and test cheaper than production | Defect origin tracking, once there is a defect log | Not started |

## Reading order

1. [vv-plan.md](vv-plan.md) — verification and validation strategy, methods, evidence, environments.
2. [regression-strategy.md](regression-strategy.md) — what regression means here, including rule-version regression.
3. [../SDLC.md](../SDLC.md) — how the team works day to day.
