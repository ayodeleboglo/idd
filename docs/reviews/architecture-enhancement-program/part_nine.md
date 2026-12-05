# PART-09
# OOAD-L4 Architecture Update Package
# Invariants, Business Rules, Aggregate Constraints, and Enforcement Model

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0012 Accessibility Profile

ADR-0013 Workforce Competency

ADR-0014 Outcome Hierarchy

ADR-0015 DSP Cognitive Load

ADR-0016 Ethical Architecture

Part-07 Jurisdiction Hierarchy

Part-08 OOAD Updates
```

Target File:

```text
docs/architecture/ooad-l4.md
```

---

# 1. Purpose

This document extends the Level-4 OOAD model.

OOAD-L4 remains the authoritative location for:

```text
Invariants

Aggregate constraints

Lifecycle rules

Validation requirements

Business rules

State transition rules
```

This package introduces rules required by:

```text
Accessibility

Outcome hierarchy

Competency enforcement

Organization hierarchy

Ethics governance

Cognitive-load architecture
```

without changing existing architectural decisions.

---

# 2. Preserved Invariants

The following existing invariants SHALL remain unchanged.

```text
ConsentGrant ownership

SupportRelationship ownership

PlanVersion immutability

Incident append-only behavior

Rule evaluation architecture
```

No proposal in this package supersedes those controls.

---

# 3. New Invariant Groups

The following groups are added.

```text
INV-15 through INV-20
Workforce Competency

INV-21 through INV-26
Outcome Hierarchy

INV-27 through INV-30
Cognitive Load

INV-31 through INV-35
Ethics

INV-36 through INV-40
Hierarchy

INV-41 through INV-46
Accessibility
```

---

# 4. Workforce Competency Invariants

---

## INV-15

Restricted tasks require active authorization.

Formal Rule:

```text
RestrictedTaskAssignment
 ?
ActiveAuthorization
```

Required.

---

## INV-16

Expired competency blocks assignment.

Formal Rule:

```text
Competency.status = EXPIRED

?

Assignment prohibited
```

---

## INV-17

Revoked authorization immediately invalidates assignment eligibility.

Formal Rule:

```text
Authorization.status = REVOKED

?

Future assignment denied
```

---

## INV-18

Competency assessments are append-only.

Formal Rule:

```text
UPDATE prohibited

DELETE prohibited
```

---

## INV-19

Training records may not be deleted.

Formal Rule:

```text
Soft archive only
```

---

## INV-20

Delegations require evidence reference.

Formal Rule:

```text
Delegation.evidence_ref
must be populated
```

---

# 5. Outcome Hierarchy Invariants

---

## INV-21

Every Goal belongs to exactly one Outcome.

Formal Rule:

```text
Goal.count(Outcome) = 1
```

---

## INV-22

Every Outcome contains at least one Goal.

Formal Rule:

```text
Outcome.Goals > 0
```

before activation.

---

## INV-23

Every Outcome has at least one Measure.

Formal Rule:

```text
Outcome.Measures > 0
```

before activation.

---

## INV-24

Every Outcome has at least one Target.

Formal Rule:

```text
Outcome.Targets > 0
```

before activation.

---

## INV-25

Outcome reviews are immutable.

Formal Rule:

```text
UPDATE prohibited

DELETE prohibited
```

---

## INV-26

Achieved Outcomes cannot return to Proposed.

Allowed:

```text
PROPOSED
 ? ACTIVE
 ? ACHIEVED
```

---

Disallowed:

```text
ACHIEVED
 ? PROPOSED
```

---

# 6. Cognitive Load Invariants

---

## INV-27

Primary workflows shall expose metrics.

Required:

```text
Duration

Tap Count

Decision Count
```

---

## INV-28

Critical workflow completion time shall be measurable.

Formal Rule:

```text
WorkflowMetric required
```

for high-priority processes.

---

## INV-29

Every alert requires classification.

Allowed:

```text
INFO

WARNING

HIGH

CRITICAL
```

---

## INV-30

Duplicate active alerts must be suppressible.

Formal Rule:

```text
Semantic duplicate alerts
must share suppression key.
```

---

# 7. Ethical Governance Invariants

---

## INV-31

AI-assisted outputs require human review.

Required:

```text
Human approver
```

before action.

---

## INV-32

Historical participant records are immutable.

Formal Rule:

```text
Replace prohibited

Revision required
```

---

## INV-33

Restrictions require documented authority.

Formal Rule:

```text
Restriction

? Authority Source

mandatory
```

---

## INV-34

Ethical assessments are append-only.

Formal Rule:

```text
No destructive updates
```

---

## INV-35

Opaque automation is prohibited.

Formal Rule:

```text
Every automated action
must explain:
who
why
rule source
```

---

# 8. Organizational Hierarchy Invariants

---

## INV-36

Every Jurisdiction belongs to one Country.

Formal Rule:

```text
Jurisdiction.Country = 1
```

---

## INV-37

Every Program belongs to one Jurisdiction.

Formal Rule:

```text
Program.Jurisdiction = 1
```

---

## INV-38

Every Agency belongs to one Program.

Formal Rule:

```text
Agency.Program = 1
```

---

## INV-39

Every Home belongs to one Location.

Formal Rule:

```text
Home.Location = 1
```

---

## INV-40

Rule resolution shall be deterministic.

Given:

```text
Same inputs
```

Result:

```text
Same outputs
```

always.

---

# 9. Accessibility Invariants

---

## INV-41

AccessibilityProfile belongs to one Person.

Formal Rule:

```text
AccessibilityProfile.Person = 1
```

---

## INV-42

AccessibilityProfile must not contain diagnoses.

Forbidden:

```text
Diagnosis

Clinical Rating

IQ Value

Medical Assessment
```

---

## INV-43

Accessibility history is preserved.

Formal Rule:

```text
Effective dating
```

required.

---

## INV-44

Accessibility modifications create audit entries.

Formal Rule:

```text
Change
 ?
Audit
```

mandatory.

---

## INV-45

Accessibility survives PlanVersion changes.

Formal Rule:

```text
PlanVersion
must not own
AccessibilityProfile
```

---

## INV-46

Communication preferences require valid owner.

Formal Rule:

```text
CommunicationPreference
 ?
AccessibilityProfile
```

required.

---

# 10. Aggregate Activation Rules

Certain aggregates may not become ACTIVE until validation passes.

---

## Outcome Activation

Required:

```text
Goal

Measure

Target
```

all exist.

---

## Competency Activation

Required:

```text
Assessment

Authorization
```

both exist.

---

## Accessibility Activation

Required:

```text
Person reference exists
```

---

# 11. Aggregate Deletion Rules

---

## Outcome

Deletion prohibited.

Reason:

```text
Historical planning evidence.
```

---

## AccessibilityProfile

Deletion prohibited.

Use:

```text
Expiration
```

instead.

---

## CompetencyAssessment

Deletion prohibited.

---

## OutcomeReview

Deletion prohibited.

---

## EthicalAssessment

Deletion prohibited.

---

# 12. State Transition Matrix

## Outcome

Allowed:

```text
PROPOSED
 ? ACTIVE

ACTIVE
 ? ACHIEVED

ACTIVE
 ? ON_HOLD

ACTIVE
 ? DISCONTINUED

ON_HOLD
 ? ACTIVE
```

---

## Competency

Allowed:

```text
PENDING
 ? ACTIVE

ACTIVE
 ? EXPIRED

ACTIVE
 ? SUSPENDED

ACTIVE
 ? REVOKED

SUSPENDED
 ? ACTIVE
```

---

## Authorization

Allowed:

```text
ACTIVE
 ? EXPIRED

ACTIVE
 ? REVOKED
```

---

# 13. Audit Requirements

The following actions REQUIRE audit entries.

```text
Accessibility changes

Outcome achievement

Outcome review

Competency approval

Competency revocation

Authorization grant

Authorization revoke

Hierarchy modification

Ethical assessment approval
```

---

# 14. Traceability Requirements

Every invariant SHALL map to:

```text
Requirement

Domain Object

Validation Rule

Acceptance Test
```

---

Example:

```text
INV-15

? REQ-024

? Authorization

? Assignment Validation

? TC-COMP-02
```

---

# 15. Rule Enforcement Locations

| Invariant Group | Enforcement Layer |
|---------------|-------------------|
| Competency | Domain Service |
| Outcomes | Aggregate Root |
| Accessibility | Aggregate Root |
| Hierarchy | Domain Service |
| Ethical Governance | Governance Service |
| Cognitive Load | Review Pipeline |

---

# 16. Validation Framework

All aggregate validation SHALL execute:

### Prior To Create

```text
Required fields

Ownership validity

State validity
```

---

### Prior To Activate

```text
Invariant validation

Relationship validation
```

---

### Prior To State Transition

```text
Transition matrix validation
```

---

# 17. Architecture Review Gates

Changes SHALL fail architecture review if they:

```text
Permit destructive history edits

Bypass authorization

Remove outcome ownership

Store diagnoses inside AccessibilityProfile

Disable auditability

Allow opaque automation

Break jurisdiction hierarchy
```

---

# 18. Test Coverage Requirements

Every invariant requires:

```text
Positive test

Negative test

Boundary test
```

Coverage target:

```text
100%
```

for invariant enforcement.

---

# 19. Repository Update Scope

Update:

```text
docs/architecture/ooad-l4.md
```

Sections:

```text
Aggregate Rules

State Rules

Business Rules

Constraint Rules

Lifecycle Rules

Audit Rules
```

---

# 20. Acceptance Criteria

OOAD-L4 update complete when:

```text
46 invariants exist.

Enforcement locations defined.

Lifecycle rules defined.

State transitions validated.

Aggregate ownership protected.

Audit requirements documented.

Traceability matrix complete.
```

---

# 21. Architectural Success Definition

OOAD-L4 succeeds when:

```text
Every important business rule
exists in exactly one place.

Future contributors know:

What must always be true.

What may never happen.

What requires approval.

What requires audit.

What requires validation.
```

The architecture should become:

```text
Predictable

Traceable

Auditable

Enforceable
```

rather than relying on undocumented assumptions.