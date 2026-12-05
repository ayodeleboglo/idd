# PART-11
# Physical Data Architecture and Database Schema Package
# Persistence, Migrations, RLS, Versioning, and Data Governance

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0012 Accessibility Profile

ADR-0013 Workforce Competency

ADR-0014 Outcome Hierarchy

ADR-0015 Cognitive Load Budget

ADR-0016 Ethical Architecture

Part-07 Organizational Hierarchy

Part-08 OOAD Updates

Part-09 OOAD-L4 Updates
```

Target Artifacts:

```text
database/

migrations/

schema/

rls/

audit/

seed/
```

---

# 1. Purpose

This document defines all physical persistence changes required by the enhancement program.

The objectives are:

```text
Preserve historical integrity

Maintain auditability

Support future jurisdictions

Support accessibility

Support workforce authorization

Support outcome measurement

Support governance
```

while preserving existing repository decisions.

---

# 2. Architectural Principles

---

## Principle A

History is preserved.

Records are:

```text
Versioned

Effective dated

Append-only where necessary
```

rather than overwritten.

---

## Principle B

Tenant isolation is mandatory.

Every business table SHALL support:

```text
Tenant ownership
```

unless explicitly global.

---

## Principle C

Authorization never depends solely on UI controls.

The database shall enforce critical protections.

---

## Principle D

Historical evidence takes precedence over convenience.

---

# 3. Schema Domains

The enhancement introduces six schema areas:

```text
Accessibility

Workforce

Outcomes

Hierarchy

Governance

Telemetry
```

---

# 4. Accessibility Schema

## accessibility_profile

```sql
CREATE TABLE accessibility_profile
(
    id uuid PRIMARY KEY,

    tenant_id uuid NOT NULL,

    person_id uuid NOT NULL,

    preferred_language text,

    secondary_language text,

    reading_level text,

    communication_mode text,

    symbol_support boolean
        NOT NULL DEFAULT false,

    easy_read_required boolean
        NOT NULL DEFAULT false,

    read_aloud_required boolean
        NOT NULL DEFAULT false,

    preferred_font_scale text,

    preferred_contrast text,

    voice_input_enabled boolean
        NOT NULL DEFAULT false,

    speech_output_enabled boolean
        NOT NULL DEFAULT false,

    sensory_notes text,

    effective_from date,

    effective_to date,

    created_at timestamptz
        NOT NULL DEFAULT now(),

    created_by text
);
```

---

## communication_preference

```sql
CREATE TABLE communication_preference
(
    id uuid PRIMARY KEY,

    profile_id uuid NOT NULL,

    communication_channel text,

    preferred_time text,

    notes text
);
```

---

## accessibility_accommodation

```sql
CREATE TABLE accessibility_accommodation
(
    id uuid PRIMARY KEY,

    profile_id uuid NOT NULL,

    accommodation_type text,

    description text,

    status text
);
```

---

# 5. Workforce Schema

## staff_competency

```sql
CREATE TABLE staff_competency
(
    id uuid PRIMARY KEY,

    tenant_id uuid NOT NULL,

    staff_id uuid NOT NULL,

    competency_type text NOT NULL,

    status text NOT NULL,

    effective_from date,

    effective_to date,

    reviewed_by text,

    last_reviewed timestamptz,

    created_at timestamptz
        NOT NULL DEFAULT now()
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

## competency_assessment

```sql
CREATE TABLE competency_assessment
(
    id uuid PRIMARY KEY,

    competency_id uuid NOT NULL,

    assessor text,

    assessment_type text,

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

    rationale text,

    effective_from date,

    effective_to date,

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

# 6. Outcome Schema

## outcome

```sql
CREATE TABLE outcome
(
    id uuid PRIMARY KEY,

    tenant_id uuid NOT NULL,

    person_id uuid NOT NULL,

    plan_version_id uuid NOT NULL,

    title text NOT NULL,

    description text,

    category text,

    status text,

    priority text,

    created_at timestamptz
        NOT NULL DEFAULT now()
);
```

---

## outcome_measure

```sql
CREATE TABLE outcome_measure
(
    id uuid PRIMARY KEY,

    outcome_id uuid NOT NULL,

    name text NOT NULL,

    measurement_type text NOT NULL,

    unit text,

    collection_method text
);
```

---

## outcome_target

```sql
CREATE TABLE outcome_target
(
    id uuid PRIMARY KEY,

    outcome_id uuid NOT NULL,

    measure_id uuid NOT NULL,

    target_value text NOT NULL,

    effective_from date,

    effective_to date
);
```

---

## outcome_review

```sql
CREATE TABLE outcome_review
(
    id uuid PRIMARY KEY,

    outcome_id uuid NOT NULL,

    review_date date NOT NULL,

    reviewer text,

    review_type text,

    summary text,

    recommendations text,

    created_at timestamptz
        NOT NULL DEFAULT now()
);
```

---

# 7. Organizational Hierarchy Schema

## country

```sql
CREATE TABLE country
(
    id uuid PRIMARY KEY,

    code text UNIQUE NOT NULL,

    name text NOT NULL
);
```

---

## jurisdiction

```sql
CREATE TABLE jurisdiction
(
    id uuid PRIMARY KEY,

    country_id uuid NOT NULL,

    code text NOT NULL,

    name text NOT NULL
);
```

---

## program

```sql
CREATE TABLE program
(
    id uuid PRIMARY KEY,

    jurisdiction_id uuid NOT NULL,

    program_code text NOT NULL,

    name text NOT NULL
);
```

---

## agency

```sql
CREATE TABLE agency
(
    id uuid PRIMARY KEY,

    program_id uuid NOT NULL,

    agency_code text NOT NULL,

    name text NOT NULL
);
```

---

## location

```sql
CREATE TABLE location
(
    id uuid PRIMARY KEY,

    agency_id uuid NOT NULL,

    location_code text NOT NULL,

    name text NOT NULL
);
```

---

## home

```sql
CREATE TABLE home
(
    id uuid PRIMARY KEY,

    location_id uuid NOT NULL,

    home_code text NOT NULL,

    name text NOT NULL,

    capacity integer
);
```

---

# 8. Rule Resolution Schema

## rule_scope

```sql
CREATE TABLE rule_scope
(
    id uuid PRIMARY KEY,

    rule_id uuid NOT NULL,

    country_id uuid,

    jurisdiction_id uuid,

    program_id uuid,

    agency_id uuid,

    location_id uuid,

    home_id uuid
);
```

---

# 9. Governance Schema

## ethical_assessment

```sql
CREATE TABLE ethical_assessment
(
    id uuid PRIMARY KEY,

    feature_name text NOT NULL,

    risk_level text NOT NULL,

    reviewer text NOT NULL,

    findings text,

    mitigations text,

    assessment_date date NOT NULL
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
        NOT NULL
);
```

---

# 10. Telemetry Schema

## workflow_metric

```sql
CREATE TABLE workflow_metric
(
    id uuid PRIMARY KEY,

    workflow_name text NOT NULL,

    avg_completion_seconds integer,

    avg_decision_count integer,

    avg_tap_count integer,

    calculation_date timestamptz
);
```

---

## alert_metric

```sql
CREATE TABLE alert_metric
(
    id uuid PRIMARY KEY,

    category text,

    active_count integer,

    avg_daily_volume integer,

    calculation_date timestamptz
);
```

---

# 11. Required Column Standards

All business entities SHALL contain:

```text
id

created_at

created_by
```

unless explicitly exempt.

---

Recommended:

```text
updated_at

updated_by
```

for mutable records.

---

# 12. Effective Dating Standard

Entities requiring historical preservation:

```text
AccessibilityProfile

Competency

Authorization

OutcomeTarget
```

shall support:

```text
effective_from

effective_to
```

---

# 13. Audit Standard

Audit required for:

```text
Accessibility updates

Outcome reviews

Outcome achievement

Authorizations

Revocations

Delegations

Hierarchy changes

Ethics assessments
```

---

Audit captures:

```text
who

what

when

before

after
```

---

# 14. Append-Only Enforcement

Protected tables:

```text
outcome_review

competency_assessment

ethical_assessment
```

---

Database trigger SHALL reject:

```sql
DELETE

UPDATE
```

except metadata operations.

---

# 15. Row Level Security

## Policy Requirement

Every tenant-owned table SHALL:

```sql
ENABLE ROW LEVEL SECURITY;
```

and

```sql
FORCE ROW LEVEL SECURITY;
```

---

# 16. Tenant Predicate

Reference implementation:

```sql
tenant_id =
current_setting('app.tenant_id')
```

---

# 17. Indexing Strategy

Required indexes:

```text
tenant_id

person_id

staff_id

plan_version_id

outcome_id
```

---

Composite indexes:

```text
tenant_id + person_id

tenant_id + status

tenant_id + effective_to
```

---

# 18. Migration Package

## 0004

Accessibility schema

---

## 0007

Competency schema

---

## 0010

Outcome schema

---

## 0013

Telemetry schema

---

## 0015

Governance schema

---

## 0017

Hierarchy schema

---

# 19. Historical Data Migration

Existing records SHALL remain valid.

---

Required transformations:

## Goals

```text
Goal
 ?
Outcome
 ?
Goal
```

via synthetic Outcome generation.

---

## Jurisdictions

```text
Jurisdiction
 ?
Country
 ?
Jurisdiction
```

via default country assignment.

---

# 20. Data Quality Rules

Reject:

```text
Orphaned Goals

Orphaned Outcomes

Orphaned Authorizations

Multiple hierarchy parents
```

---

Accept:

```text
Historical inactive records

Expired authorizations

Discontinued outcomes
```

---

# 21. Backup Requirements

Critical domains:

```text
Person

Plan

Incident

Outcome

Consent

Competency
```

must support:

```text
Point-in-time recovery
```

---

# 22. Retention Requirements

Minimum retention:

```text
Accessibility
  7 years

Outcome
  7 years

Competency
  7 years

Ethics
  10 years

Audit
  Permanent / Policy Controlled
```

---

# 23. Verification Requirements

Database verification SHALL include:

```text
Migration success

Constraint validation

Foreign-key validation

RLS validation

Performance testing

Historical integrity testing
```

---

# 24. Acceptance Criteria

Database package complete when:

```text
All new schema exists.

RLS implemented.

Audit implemented.

Append-only protections implemented.

Effective dating implemented.

Hierarchy structure implemented.

Historical migration verified.
```

---

# 25. Architectural Success Definition

The persistence layer succeeds when:

```text
History cannot be accidentally lost.

Tenant boundaries remain protected.

New capabilities remain auditable.

Future jurisdictions require configuration,
not schema redesign.

The database reinforces architecture
rather than merely storing data.
```