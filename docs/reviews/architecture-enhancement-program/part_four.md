# PART-04
# ADR-0014
# Outcome Hierarchy and Outcome Measurement Architecture

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0001 Rule-Based Architecture

ADR-0004 Modular Monolith

ADR-0007 Tenancy Model

Existing Person-Centered Planning Model

Existing Goal and Task Architecture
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

Current architecture provides:

```text
Person

Plan

PlanVersion

Goal

TaskDefinition

Review
```

This architecture successfully supports planning.

However it lacks an explicit outcome hierarchy.

Current planning structure:

```text
Plan
 +-- Goal
      +-- Task
```

does not answer:

```text
Why does the goal exist?

What larger outcome does it support?

How is success measured?

How do multiple goals contribute
to the same person-centered outcome?
```

As a result:

```text
Goals become isolated.

Task completion may be mistaken
for success.

Outcome achievement becomes
difficult to measure.
```

---

# 2. Decision

Introduce:

```text
Outcome

OutcomeMeasure

OutcomeTarget

OutcomeReview
```

as first-class planning entities.

Goals become subordinate to Outcomes.

Tasks remain subordinate to Goals.

---

# 3. New Planning Hierarchy

## Current

```text
Plan
 +-- Goal
      +-- Task
```

---

## Future

```text
Plan
 +-- Outcome
       +-- Goal
            +-- Task
```

---

## Full Model

```text
PlanVersion
 +-- Outcome
       +-- OutcomeMeasure
       +-- OutcomeTarget
       +-- OutcomeReview
       +-- Goal
             +-- TaskDefinition
```

---

# 4. Architectural Motivation

Service systems frequently over-measure:

```text
Tasks completed

Forms completed

Activities performed
```

while under-measuring:

```text
Life improvement

Independence

Choice

Community presence

Safety

Personal satisfaction
```

The architecture shall explicitly separate:

```text
Work completed

from

Outcomes achieved
```

---

# 5. Domain Principles

---

## Principle A

Outcomes belong to people.

Not programs.

---

## Principle B

Goals are tactical.

Outcomes are strategic.

---

## Principle C

Completion is not success.

A completed task may not improve outcomes.

---

## Principle D

Every outcome requires measurement.

---

## Principle E

Outcome data should drive review.

---

# 6. New Aggregate Structure

```mermaid
classDiagram

Person --> Outcome

Outcome --> OutcomeMeasure

Outcome --> OutcomeTarget

Outcome --> OutcomeReview

Outcome --> Goal

Goal --> TaskDefinition
```

---

# 7. Outcome Aggregate

Represents a meaningful improvement desired by the person.

---

Examples

```text
Increase community participation

Improve communication independence

Increase employment engagement

Improve health self-management

Strengthen social relationships
```

---

Attributes

```yaml
id:

tenant_id:

person_id:

plan_version_id:

title:

description:

category:

status:

priority:

created_at:

updated_at:
```

---

# 8. Outcome Categories

Initial classification:

```text
COMMUNITY

EMPLOYMENT

COMMUNICATION

EDUCATION

HEALTH

HOUSING

SAFETY

RELATIONSHIP

SELF_DETERMINATION

CUSTOM
```

---

# 9. Outcome Status Lifecycle

```text
PROPOSED

ACTIVE

ON_HOLD

ACHIEVED

DISCONTINUED
```

---

Lifecycle

```text
PROPOSED
    ?

ACTIVE
    ?

ACHIEVED
```

or

```text
ACTIVE
    ?

ON_HOLD
```

or

```text
ACTIVE
    ?

DISCONTINUED
```

---

# 10. OutcomeMeasure

Defines what is measured.

---

Examples

```text
Community events attended

Independent meal preparation

Hours worked

Transportation independence

Social contacts maintained
```

---

Attributes

```yaml
id:

outcome_id:

name:

measurement_type:

unit:

collection_method:
```

---

# 11. Measurement Types

```text
COUNT

PERCENT

FREQUENCY

BOOLEAN

DURATION

SCALE

CUSTOM
```

---

# 12. OutcomeTarget

Defines success.

---

Example

Measure:

```text
Community events attended
```

Target:

```text
4 per month
```

---

Attributes

```yaml
id:

outcome_id:

measure_id:

target_value:

effective_from:

effective_to:
```

---

# 13. OutcomeReview

Captures evaluation.

---

Purpose:

```text
Determine outcome progress.

Determine need for adjustment.

Determine achievement.
```

---

Attributes

```yaml
id:

outcome_id:

review_date:

reviewer:

review_type:

summary:

recommendations:
```

---

# 14. Review Types

```text
MONTHLY

QUARTERLY

ANNUAL

AD_HOC
```

---

# 15. Goal Relationship

Each Goal SHALL belong to exactly one Outcome.

---

Rule

```text
Goal
  -> Outcome
```

Mandatory.

---

Prohibited

```text
Goal without Outcome
```

---

# 16. Task Relationship

Tasks remain unchanged.

---

Task hierarchy:

```text
Outcome
 -> Goal
      -> Task
```

---

# 17. Enterprise Architecture Changes

Modify:

```text
C-13 Outcome Review
```

---

Current Capability

Focuses on review process.

---

Expanded Capability

```text
Outcome Creation

Outcome Measurement

Outcome Targeting

Outcome Review

Outcome Achievement Tracking
```

---

# 18. New Processes

## P-21 Outcome Definition

Trigger:

```text
Plan creation

Annual review

Major life transition
```

Output:

```text
Outcome
```

---

## P-22 Outcome Measurement

Trigger:

```text
Measurement schedule reached
```

Output:

```text
Updated progress metrics
```

---

## P-23 Outcome Review

Trigger:

```text
Review due
```

Output:

```text
Review recommendations
```

---

# 19. New Use Cases

## UC-26

Create Outcome

---

## UC-27

Create Outcome Target

---

## UC-28

Record Outcome Measurement

---

## UC-29

Perform Outcome Review

---

## UC-30

Mark Outcome Achieved

---

# 20. OOAD Updates

Add classes:

```text
Outcome

OutcomeMeasure

OutcomeTarget

OutcomeReview
```

---

Relationships

```text
PlanVersion
 +-- Outcome

Outcome
 +-- OutcomeMeasure
 +-- OutcomeTarget
 +-- OutcomeReview
 +-- Goal
```

---

# 21. OOAD-L4 Invariants

## INV-21

```text
Every Goal belongs
to exactly one Outcome.
```

---

## INV-22

```text
Every Outcome contains
at least one Goal.
```

---

## INV-23

```text
Every Outcome contains
at least one Measure.
```

---

## INV-24

```text
Every Outcome contains
at least one Target.
```

---

## INV-25

```text
Outcome reviews are append-only.
```

---

## INV-26

```text
Achieved outcomes
cannot return to Proposed.
```

---

# 22. Database Schema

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

# 23. Migration Strategy

## Migration-0010

Create:

```text
outcome

outcome_measure

outcome_target

outcome_review
```

---

## Migration-0011

Add:

```text
goal.outcome_id
```

foreign key.

---

## Migration-0012

Backfill existing goals.

---

Algorithm:

```text
1 Goal
   -> create default Outcome

Link Goal to Outcome

Preserve history
```

---

# 24. Historical Migration Rules

Existing plan versions SHALL NOT be modified.

Migration creates:

```text
Synthetic Outcome records
```

where necessary.

---

Purpose:

```text
Preserve immutable history.
```

---

# 25. RLS Policies

Apply:

```sql
ENABLE ROW LEVEL SECURITY

FORCE ROW LEVEL SECURITY
```

---

Tenant filter:

```sql
tenant_id =
current_setting('app.tenant_id')
```

---

# 26. API Contracts

## Create Outcome

```http
POST
/v1/persons/{id}/outcomes
```

---

## Get Outcome

```http
GET
/v1/outcomes/{id}
```

---

## Create Target

```http
POST
/v1/outcomes/{id}/targets
```

---

## Create Measurement

```http
POST
/v1/outcomes/{id}/measures
```

---

## Submit Review

```http
POST
/v1/outcomes/{id}/reviews
```

---

## Mark Achieved

```http
POST
/v1/outcomes/{id}/achieve
```

---

# 27. Events

## outcome.created

```yaml
outcome_id:
person_id:
```

---

## outcome.reviewed

```yaml
outcome_id:
review_id:
```

---

## outcome.achieved

```yaml
outcome_id:
person_id:
```

---

## outcome.target.updated

```yaml
target_id:
outcome_id:
```

---

# 28. SysML Requirements

## REQ-025

Outcome Hierarchy

```text
The system shall support
Outcome entities.
```

---

## REQ-026

Outcome Measurement

```text
The system shall support
Outcome measures and targets.
```

---

## REQ-027

Outcome Review

```text
The system shall support
Outcome review records.
```

---

## REQ-028

Goal Ownership

```text
Every Goal shall belong
to exactly one Outcome.
```

---

# 29. Acceptance Tests

## TC-OUT-01

Outcome created.

Expected:

```text
Persisted successfully.
```

---

## TC-OUT-02

Goal without Outcome.

Expected:

```text
Validation failure.
```

---

## TC-OUT-03

Outcome review created.

Expected:

```text
Review preserved.
```

---

## TC-OUT-04

Outcome achieved.

Expected:

```text
Lifecycle transition accepted.
```

---

## TC-OUT-05

Cross-tenant access attempt.

Expected:

```text
Access denied.
```

---

# 30. Rollout Strategy

Phase 1

```text
Schema
```

---

Phase 2

```text
Goal migration
```

---

Phase 3

```text
Review workflows
```

---

Phase 4

```text
Measurement dashboards
```

---

Phase 5

```text
Outcome analytics
```

---

# 31. Success Criteria

Implementation is complete when:

```text
Goals belong to Outcomes.

Tasks remain associated
with Goals.

Outcomes become measurable.

Outcome achievement becomes
visible.

Review processes become directly
traceable to outcomes.

The architecture can distinguish:

work completed

from

life outcomes achieved.
```