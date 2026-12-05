# PART-03
# ADR-0013
# Workforce Competency and Authorization Model

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0001 Rule-Based Architecture

ADR-0004 Modular Monolith

ADR-0007 Tenancy Model

C-15 Workforce Competency
```

Related Artifacts:

```text
docs/architecture/ooad.md

docs/architecture/ooad-l4.md

docs/architecture/enterprise-architecture.md

docs/architecture/stakeholders.md

model/sysml/idd-platform.sysml
```

---

# 1. Problem Statement

The architecture currently recognizes workforce competency as a critical business capability.

Enterprise Architecture already defines:

```text
C-15 Workforce Competency
```

and states:

```text
Restricted tasks require demonstrated competence.
```

However the domain model currently lacks a dedicated competency aggregate.

Competency is therefore:

```text
Required
Audited
Expected
```

but not fully represented.

---

# 2. Architectural Motivation

Current architecture correctly models:

```text
Person

Plan

Goal

Task

Consent

Audit

Incident
```

Yet responsibility assignment currently relies upon assumptions regarding staff capability.

The repository presently cannot answer:

```text
Which staff may perform this task?

Why are they authorized?

When does authorization expire?

Who approved that authorization?

Which assessment proved competence?
```

without external systems.

This creates a traceability gap.

---

# 3. Decision

Introduce:

```text
StaffCompetency
```

as a primary domain aggregate.

Competency becomes the authoritative source for:

```text
Training

Certification

Assessment

Authorization

Delegation
```

---

# 4. Design Principles

---

## Principle A

Training is not authorization.

Completing training does not automatically permit work.

---

## Principle B

Authorization is explicit.

Authorized work must be traceable.

---

## Principle C

Competency must expire.

Permanent authorization is assumed unsafe.

---

## Principle D

Competency is auditable.

The system must prove:

```text
Who authorized
What activity
When
Why
```

---

## Principle E

The system records authorization.

The system does not determine professional suitability.

---

# 5. Scope

Included:

```text
Training

Certification

Competency assessment

Supervisor authorization

Task assignment validation

Delegation tracking
```

---

Excluded:

```text
Payroll

Performance reviews

Disciplinary records

Recruiting

HR management
```

---

# 6. New Domain Model

```mermaid
classDiagram

StaffMember --> StaffCompetency

StaffCompetency --> Certification

StaffCompetency --> TrainingRecord

StaffCompetency --> CompetencyAssessment

StaffCompetency --> Authorization

StaffCompetency --> Delegation
```

---

# 7. Aggregate Structure

## StaffCompetency

Root aggregate.

Represents validated capability.

---

Attributes

```yaml
id:

tenant_id:

staff_id:

competency_type:

status:

effective_from:

effective_to:

last_reviewed:

reviewed_by:

created_at:

updated_at:
```

---

# 8. Competency Status

Supported states:

```text
PENDING

ACTIVE

EXPIRED

SUSPENDED

REVOKED
```

---

Definitions

### PENDING

Review incomplete.

### ACTIVE

Competency validated.

### EXPIRED

Requires renewal.

### SUSPENDED

Temporarily blocked.

### REVOKED

Removed through governance action.

---

# 9. Training Record

Purpose:

Record preparation activities.

---

Examples:

```text
HIPAA

Abuse Prevention

Incident Reporting

Food Safety

Behavior Data Collection

CPR
```

---

Structure

```yaml
id:

staff_competency_id:

training_title:

provider:

completed_at:

completion_status:

evidence_ref:
```

---

# 10. Certification

Represents external credentials.

---

Examples

```text
CPR

First Aid

Medication Administration

Safe Driver
```

---

Structure

```yaml
id:

staff_competency_id:

certification_type:

issuer:

certificate_number:

issued_on:

expires_on:

evidence_ref:
```

---

# 11. Competency Assessment

Represents direct observation.

Training demonstrates knowledge.

Assessment demonstrates capability.

---

Structure

```yaml
id:

staff_competency_id:

assessment_type:

assessor:

assessment_date:

outcome:

comments:
```

---

Permitted Outcomes

```text
PASS

CONDITIONAL

FAIL

REMEDIATION_REQUIRED
```

---

# 12. Authorization

Represents permission to perform work.

Authorization is separate from competency.

---

Example

```text
Person completes crisis training.

Supervisor observes.

Authorization granted.

Restricted work permitted.
```

---

Structure

```yaml
id:

staff_competency_id:

authorization_type:

authorized_by:

effective_from:

effective_to:

status:

rationale:
```

---

# 13. Delegation

Supports future nursing and clinical workflows.

---

Examples

```text
Medication Observation

Blood Pressure Recording

Appointment Escort

Restricted Clinical Observation
```

---

Structure

```yaml
id:

staff_competency_id:

delegated_by:

delegation_type:

effective_from:

effective_to:

evidence_ref:
```

---

# 14. Competency Types

Initial competency categories:

```text
GENERAL_SUPPORT

INCIDENT_REPORTING

BEHAVIOR_DOCUMENTATION

BEHAVIOR_OBSERVATION

TRANSPORT_DRIVER

MEDICATION_SUPPORT

FOOD_SAFETY

SAFETY_RESPONSE

SUPERVISOR_REVIEW
```

---

# 15. Authorization Types

Initial authorization categories:

```text
INCIDENT_REVIEW

INCIDENT_CLASSIFICATION

BEHAVIOR_PLAN_IMPLEMENTATION

VEHICLE_OPERATION

RESTRICTED_SUPPORT

COMMUNITY_TRANSPORT

SAFETY_ESCALATION
```

---

# 16. Enterprise Architecture Changes

Modify:

```text
C-15 Workforce Competency
```

---

Current Definition

```text
Restricted tasks require demonstrated competence
```

---

Replacement

```text
Restricted tasks require:

validated competency

active authorization

documented assessment

auditable approval
```

---

# 17. New Enterprise Capability

Add:

```text
C-28 Workforce Authorization
```

Definition:

```text
Control assignment of restricted
responsibilities through formal
authorization.
```

---

# 18. New Process

Create:

```text
P-19 Competency Validation
```

---

Trigger

```text
New employee

Certification expiration

Assessment failure

Authorization request

Role change
```

---

Outputs

```text
Competency status

Authorization status

Assignment restrictions
```

---

# 19. New Use Cases

## UC-21

Record competency

Actor:

```text
Supervisor
```

---

## UC-22

Record assessment

Actor:

```text
Supervisor
```

---

## UC-23

Grant authorization

Actor:

```text
Supervisor
```

---

## UC-24

Revoke authorization

Actor:

```text
Supervisor
```

---

## UC-25

Validate assignment eligibility

Actor:

```text
System
```

---

# 20. OOAD Updates

Add classes:

```text
StaffCompetency

Certification

TrainingRecord

Authorization

Delegation

CompetencyAssessment
```

---

Relationship:

```text
StaffMember
    +-- StaffCompetency

StaffCompetency
    +-- TrainingRecord
    +-- Certification
    +-- CompetencyAssessment
    +-- Authorization
    +-- Delegation
```

---

# 21. OOAD-L4 Invariants

Add:

## INV-15

```text
Restricted tasks require an active authorization.
```

---

## INV-16

```text
Expired competencies invalidate future assignments.
```

---

## INV-17

```text
Revoked authorizations invalidate future assignments.
```

---

## INV-18

```text
Competency assessments are append-only.
```

---

## INV-19

```text
Training records may not be deleted.
```

---

## INV-20

```text
Delegations require evidence.
```

---

# 22. Database Schema

## staff_competency

```sql
CREATE TABLE staff_competency
(
    id uuid PRIMARY KEY,

    tenant_id uuid NOT NULL,

    staff_id uuid NOT NULL,

    competency_type text NOT NULL,

    status text NOT NULL,

    effective_from date NOT NULL,

    effective_to date,

    reviewed_by text,

    last_reviewed timestamptz,

    created_at timestamptz
      NOT NULL DEFAULT now()
);
```

---

## training_record

```sql
CREATE TABLE training_record
(
    id uuid PRIMARY KEY,

    competency_id uuid NOT NULL,

    training_title text NOT NULL,

    provider text,

    completed_at timestamptz,

    completion_status text,

    evidence_ref text
);
```

---

## certification

```sql
CREATE TABLE certification
(
    id uuid PRIMARY KEY,

    competency_id uuid NOT NULL,

    certification_type text NOT NULL,

    issuer text,

    certificate_number text,

    issued_on date,

    expires_on date,

    evidence_ref text
);
```

---

## competency_assessment

```sql
CREATE TABLE competency_assessment
(
    id uuid PRIMARY KEY,

    competency_id uuid NOT NULL,

    assessor text,

    assessment_type text,

    assessment_date date,

    outcome text,

    comments text,

    created_at timestamptz
      NOT NULL DEFAULT now()
);
```

---

## authorization

```sql
CREATE TABLE authorization
(
    id uuid PRIMARY KEY,

    competency_id uuid NOT NULL,

    authorization_type text,

    authorized_by text,

    effective_from date,

    effective_to date,

    rationale text,

    status text
);
```

---

## delegation

```sql
CREATE TABLE delegation
(
    id uuid PRIMARY KEY,

    competency_id uuid NOT NULL,

    delegated_by text,

    delegation_type text,

    evidence_ref text,

    effective_from date,

    effective_to date
);
```

---

# 23. Migration Plan

## Migration-0007

Create:

```text
staff_competency

training_record

certification

competency_assessment

authorization

delegation
```

---

## Migration-0008

Add:

```text
indexes

foreign keys

audit hooks
```

---

## Migration-0009

Seed:

```text
competency types

authorization types

status values
```

---

# 24. RLS Policies

Apply:

```sql
ENABLE ROW LEVEL SECURITY

FORCE ROW LEVEL SECURITY
```

to every competency table.

---

Rule:

```sql
tenant_id =
current_setting('app.tenant_id')
```

---

# 25. API Contracts

## Create Competency

```http
POST

/v1/staff/{staffId}/competencies
```

---

## Retrieve Competency

```http
GET

/v1/staff/{staffId}/competencies
```

---

## Add Assessment

```http
POST

/v1/competencies/{id}/assessments
```

---

## Grant Authorization

```http
POST

/v1/competencies/{id}/authorizations
```

---

## Revoke Authorization

```http
POST

/v1/authorizations/{id}/revoke
```

---

## Validate Assignment

```http
POST

/v1/assignments/validate
```

---

# 26. Events

## competency.created

```yaml
competency_id:
staff_id:
```

---

## competency.expired

```yaml
competency_id:
staff_id:
```

---

## authorization.granted

```yaml
authorization_id:
staff_id:
```

---

## authorization.revoked

```yaml
authorization_id:
staff_id:
```

---

# 27. SysML Requirements

## REQ-023

Workforce Competency

```text
The system shall support
staff competency records.
```

---

## REQ-024

Authorization Control

```text
The system shall prevent assignment
without authorization.
```

---

## REQ-025

Competency Expiration

```text
The system shall detect
expired competencies.
```

---

## REQ-026

Delegation Traceability

```text
The system shall maintain
delegation evidence.
```

---

# 28. Validation Tests

## TC-COMP-01

Authorization active.

Expected:

```text
Assignment succeeds.
```

---

## TC-COMP-02

Authorization expired.

Expected:

```text
Assignment blocked.
```

---

## TC-COMP-03

Authorization revoked.

Expected:

```text
Assignment denied.
```

---

## TC-COMP-04

Assessment created.

Expected:

```text
Append-only persistence.
```

---

## TC-COMP-05

Cross-tenant access attempt.

Expected:

```text
Access denied.
```

---

# 29. Rollout Strategy

Phase 1

```text
Schema
```

---

Phase 2

```text
APIs
```

---

Phase 3

```text
Assignment validation
```

---

Phase 4

```text
Scheduling integration
```

---

Phase 5

```text
Authorization analytics
```

---

# 30. Success Criteria

Implementation complete when:

```text
Competency becomes first-class.

Authorization becomes enforceable.

Restricted assignments become auditable.

Expiration becomes visible.

Delegation becomes traceable.

Future workforce planning can
consume competency information.
```