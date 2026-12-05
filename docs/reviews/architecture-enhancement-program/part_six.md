# PART-06
# ADR-0016
# Ethical Architecture Principles

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0001 Rule-Based Architecture

ADR-0004 Modular Monolith

ADR-0012 Accessibility and Communication Profile

ADR-0014 Outcome Hierarchy

Existing Consent Architecture

Existing Support Relationship Architecture
```

Related Artifacts:

```text
docs/architecture/ethics.md

docs/architecture/enterprise-architecture.md

docs/architecture/ooad.md

docs/architecture/ooad-l4.md

docs/architecture/stakeholders.md

model/sysml/idd-platform.sysml
```

---

# 1. Problem Statement

The existing architecture demonstrates strong ethical intent.

Specifically:

```text
Consent

Assent

Person-Centered Planning

Supported Decision-Making

CRPD Alignment

Incident Accountability
```

are already embedded throughout the repository.

However ethical principles currently exist only as:

```text
Distributed assumptions
```

rather than:

```text
Explicit architectural constraints
```

This creates risks.

Future contributors may unintentionally:

```text
Prioritize compliance over people

Collect unnecessary data

Over-automate decisions

Reduce participant autonomy

Increase surveillance
```

while remaining technically compliant.

The architecture therefore requires explicit ethical governance.

---

# 2. Decision

Introduce:

```text
Ethical Architecture Principles
```

as a formal architecture layer.

These principles become:

```text
Architecture constraints

Review criteria

Design requirements

Acceptance gates
```

for future development.

---

# 3. Architectural Position

This ADR does not create new participant workflows.

This ADR creates:

```text
Constraints on system design.
```

The objective is:

```text
Ensure technology supports people.

Prevent technology from controlling people.
```

---

# 4. Ethical Foundation

The architecture adopts the following foundation:

```text
Personhood First

Rights First

Supported Decision-Making

Least Restrictive Alternative

Transparency

Accountability
```

These principles apply to:

```text
Software

Processes

Rules

AI

Reporting

Analytics
```

---

# 5. Principle 1
# Person Before Compliance

The purpose of documentation is:

```text
Supporting the person.
```

Compliance is a necessary outcome.

Compliance is not the primary purpose.

---

## Allowed

```text
Documentation created to help people.

Compliance generated from that data.
```

---

## Discouraged

```text
Documentation created solely
for audit requirements.
```

---

# 6. Principle 2
# Personhood Preservation

The platform shall never model a person solely as:

```text
A case

A participant number

A compliance subject

A resource
```

The architecture shall support:

```text
Identity

Goals

Preferences

Choices

Relationships
```

as primary concepts.

---

# 7. Principle 3
# Refusal Is Data

Participants may decline:

```text
Activities

Supports

Recommendations

Interventions
```

The refusal itself is information.

Refusal may not be erased simply because it conflicts with a desired outcome.

---

## Architecture Consequence

The system shall support:

```text
Consented

Declined

Withdrawn

Refused
```

states where appropriate.

---

# 8. Principle 4
# Consent and Assent Are Distinct

A person may:

```text
Assent without authority.

Have authority without assent.

Have both.

Have neither.
```

The architecture already models these concepts.

Future contributors SHALL preserve this distinction.

---

# 9. Principle 5
# Supported Decision-Making Preferred

The platform shall encourage:

```text
Decision support
```

before:

```text
Decision substitution.
```

Architecture should support:

```text
Who helped

How they helped

What information was provided
```

rather than replacing participant agency.

---

# 10. Principle 6
# Accessibility Is A Right

Accessibility shall not be treated as:

```text
Optional enhancement
```

or:

```text
Premium functionality.
```

Accessibility requirements represent participation requirements.

---

# 11. Principle 7
# Least Data Necessary

Collect only data required to support:

```text
Safety

Services

Compliance

Rights

Outcome Measurement
```

Data collection without a defined purpose is prohibited.

---

# 12. Principle 8
# Explainability

Users must be able to understand:

```text
Why a recommendation exists

Why a reminder exists

Why a rule fired

Why an alert appeared
```

Opaque system behavior is considered an architecture defect.

---

# 13. Principle 9
# Accountability Before Automation

The architecture shall preserve:

```text
Human accountability
```

for decisions affecting participants.

---

Examples

Allowed:

```text
Recommendation

Reminder

Draft generation

Data summarization
```

---

Not Allowed:

```text
Automatic care decisions

Automatic restrictions

Automatic service denial

Automatic participant classification
```

---

# 14. Principle 10
# Auditability

Every significant action shall be traceable.

The architecture must answer:

```text
Who

Did What

When

Why
```

for all material decisions.

---

# 15. Principle 11
# Historical Integrity

The platform shall not rewrite history.

---

Examples

Allowed:

```text
New revision

Correction

Amendment
```

---

Not Allowed:

```text
Historical replacement

Evidence removal

Silent edits
```

---

# 16. Principle 12
# Rights Over Convenience

When convenience conflicts with rights:

```text
Rights prevail.
```

---

Examples

The system should reject:

```text
Faster but unsupported restrictions

Undocumented overrides

Hidden participant information
```

even when operationally convenient.

---

# 17. AI Governance Policy

Future AI functionality SHALL be governed by:

```text
Human-in-the-Loop Architecture
```

---

AI May:

```text
Draft notes

Summarize documentation

Suggest tasks

Identify trends

Generate reports
```

---

AI Shall Not:

```text
Diagnose

Determine eligibility

Authorize restrictions

Approve plans

Override staff decisions

Override participant choices
```

---

# 18. Ethical Risk Classification

All new features shall receive a risk classification.

---

## Level 1

Low Risk

Examples:

```text
Search

Dashboard widgets

Notifications
```

---

## Level 2

Moderate Risk

Examples:

```text
Outcome reporting

Analytics

Recommendations
```

---

## Level 3

High Risk

Examples:

```text
Behavior support

Incident management

Safety interventions
```

---

## Level 4

Critical Risk

Examples:

```text
Restrictions

Consent workflows

Authority workflows

AI-assisted recommendations
```

---

# 19. New Enterprise Capability

Add:

```text
C-29 Ethical Governance
```

Definition:

```text
Provide architectural controls
that preserve rights,
autonomy,
transparency,
and accountability.
```

---

# 20. New Review Process

Create:

```text
P-24 Ethical Design Review
```

---

Trigger

```text
New feature

New workflow

AI integration

Data model change
```

---

Outputs

```text
Ethical risk score

Mitigations

Approval decision
```

---

# 21. New Use Cases

## UC-34

Review ethical impact

Actor:

```text
Architect
```

---

## UC-35

Evaluate AI proposal

Actor:

```text
Governance Team
```

---

## UC-36

Review participant rights impact

Actor:

```text
Program Leadership
```

---

# 22. OOAD Updates

Add conceptual entities:

```text
EthicalAssessment

EthicalRiskClassification

AIUsageDeclaration

DecisionTransparencyRecord
```

These entities are governance artifacts.

Not participant-facing records.

---

# 23. OOAD-L4 Invariants

## INV-31

```text
All AI-assisted outputs
require human review.
```

---

## INV-32

```text
Participant history
cannot be destructively modified.
```

---

## INV-33

```text
Restrictions require
documented authority.
```

---

## INV-34

```text
Ethical reviews are append-only.
```

---

## INV-35

```text
Opaque automation
is prohibited.
```

---

# 24. Database Schema

## ethical_assessment

```sql
CREATE TABLE ethical_assessment
(
    id uuid PRIMARY KEY,

    feature_name text NOT NULL,

    risk_level text NOT NULL,

    assessment_date date NOT NULL,

    reviewer text NOT NULL,

    findings text,

    mitigations text,

    created_at timestamptz
      NOT NULL DEFAULT now()
);
```

---

## ai_usage_declaration

```sql
CREATE TABLE ai_usage_declaration
(
    id uuid PRIMARY KEY,

    feature_name text NOT NULL,

    ai_capability text NOT NULL,

    human_review_required boolean
      NOT NULL,

    created_at timestamptz
      NOT NULL DEFAULT now()
);
```

---

# 25. Migration Strategy

## Migration-0015

Create:

```text
ethical_assessment

ai_usage_declaration
```

---

## Migration-0016

Seed:

```text
risk categories

assessment templates

review criteria
```

---

# 26. API Contracts

## Ethical Assessment

```http
POST
/v1/governance/ethical-assessments
```

---

## Retrieve Assessment

```http
GET
/v1/governance/ethical-assessments/{id}
```

---

## AI Declaration

```http
POST
/v1/governance/ai-declarations
```

---

## Risk Classification

```http
POST
/v1/governance/risk-classification
```

---

# 27. Events

## ethical.review.completed

```yaml
review_id:
risk_level:
```

---

## ai.declaration.created

```yaml
declaration_id:
feature_name:
```

---

## ethical.risk.escalated

```yaml
feature_name:
risk_level:
```

---

# 28. SysML Requirements

## REQ-034

Ethical Governance

```text
The platform shall support
ethical governance reviews.
```

---

## REQ-035

Transparency

```text
The platform shall provide
decision transparency.
```

---

## REQ-036

Data Minimization

```text
The platform shall support
least-data collection principles.
```

---

## REQ-037

Human Oversight

```text
The platform shall require
human accountability for AI-assisted outputs.
```

---

## REQ-038

Historical Integrity

```text
The platform shall preserve
historical evidence records.
```

---

# 29. Ethical Review Checklist

Every architecture proposal shall answer:

```text
What data is collected?

Why is it necessary?

Who benefits?

Who might be harmed?

Can a participant understand it?

Can it be audited?

Can it be explained?

Could this reduce participant autonomy?

Does AI influence decisions?
```

---

# 30. Acceptance Tests

## TC-ETH-01

Feature introduced.

Expected:

```text
Ethical classification recorded.
```

---

## TC-ETH-02

AI feature proposed.

Expected:

```text
Human review defined.
```

---

## TC-ETH-03

Historical record modified.

Expected:

```text
Append-only preservation.
```

---

## TC-ETH-04

Excess data requested.

Expected:

```text
Review warning generated.
```

---

## TC-ETH-05

Unexplained automation introduced.

Expected:

```text
Architecture review failure.
```

---

# 31. Rollout Strategy

Phase 1

```text
Ethical principles adopted
```

---

Phase 2

```text
Review process established
```

---

Phase 3

```text
AI governance controls
```

---

Phase 4

```text
Architecture review integration
```

---

Phase 5

```text
Continuous governance monitoring
```

---

# 32. Success Criteria

Implementation complete when:

```text
Ethics become architecture.

Participant rights become explicit constraints.

AI receives governance controls.

Automation receives accountability requirements.

Transparency becomes enforceable.

Data minimization becomes measurable.

Future contributors cannot unintentionally
degrade participant autonomy through design decisions.
```

---

# 33. Architectural Success Definition

The platform succeeds when:

```text
Technology helps people.

Rules support people.

Documentation supports people.

AI assists people.

No component of the system
replaces human accountability
or participant dignity.
```

The architecture shall explicitly recognize that:

```text
The person is the purpose.

The software is only the tool.
```