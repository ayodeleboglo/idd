# PART-08
# OOAD Architecture Updates
# Domain Model Extension Package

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
```

Target File:

```text
docs/architecture/ooad.md
```

Purpose:

```text
Extend the existing OOAD model
without disrupting existing
architectural decisions.
```

---

# 1. Overview

This document defines all required changes to the Object-Oriented Analysis and Design (OOAD) model.

The repository currently contains strong models for:

```text
Person

Plan

Goal

Task

Consent

SupportRelationship

Incident

Rule
```

These shall remain intact.

This package introduces:

```text
AccessibilityProfile

StaffCompetency

Outcome

Organizational Hierarchy

Governance Concepts
```

without replacing existing domains.

---

# 2. Design Objectives

The updated OOAD SHALL:

```text
Preserve current architecture

Minimize aggregate coupling

Improve traceability

Support future jurisdictions

Support accessibility

Support workforce authorization

Support outcome measurement
```

---

# 3. New Aggregate Inventory

Add:

```text
AccessibilityProfile

Outcome

StaffCompetency

Country

Agency

Location

Home
```

---

# 4. Updated Domain Landscape

```mermaid
classDiagram

Person
PlanVersion
Goal
TaskDefinition

Outcome

AccessibilityProfile

StaffMember
StaffCompetency

Country
Jurisdiction
Program
Agency
Location
Home

ConsentGrant
SupportRelationship

Incident

Person --> AccessibilityProfile

Person --> Outcome

Outcome --> Goal

Goal --> TaskDefinition

StaffMember --> StaffCompetency

Country --> Jurisdiction

Jurisdiction --> Program

Program --> Agency

Agency --> Location

Location --> Home

Home --> Person
```

---

# 5. Person Aggregate Changes

## Current

```text
Person
```

contains:

```text
Demographics

Preferences

Relationships

Planning references
```

---

## New Relationships

```text
Person
 +-- AccessibilityProfile
 +-- Outcome
 +-- ConsentGrant
 +-- SupportRelationship
```

---

# 6. AccessibilityProfile Aggregate

## Aggregate Root

```text
AccessibilityProfile
```

---

Purpose:

```text
Describe communication
and participation preferences.
```

---

Child Entities

```text
CommunicationPreference

AccessibilityAccommodation
```

---

Ownership

```text
Person
```

---

Lifecycle

```text
Independent of PlanVersion.
```

---

# 7. Outcome Aggregate

## Aggregate Root

```text
Outcome
```

---

Purpose:

```text
Represent desired life outcomes.
```

---

Child Entities

```text
OutcomeMeasure

OutcomeTarget

OutcomeReview
```

---

Relationships

```text
Outcome
 +-- Goal
      +-- TaskDefinition
```

---

# 8. Goal Changes

Current:

```text
Goal
```

---

Add:

```yaml
outcome_id:
```

---

New Relationship

```text
Goal
   ? Outcome
```

mandatory.

---

# 9. StaffMember Changes

Current:

```text
StaffMember
```

---

Add:

```text
StaffCompetency
```

relationship.

---

Result

```text
StaffMember
 +-- StaffCompetency
```

---

# 10. StaffCompetency Aggregate

## Aggregate Root

```text
StaffCompetency
```

---

Child Entities

```text
Certification

TrainingRecord

CompetencyAssessment

Authorization

Delegation
```

---

Purpose

```text
Determine staff eligibility
for restricted work.
```

---

# 11. Organizational Aggregates

New organizational hierarchy.

---

## Country

Represents:

```text
National operating environment
```

---

## Jurisdiction

Represents:

```text
State

Province

Territory
```

---

## Program

Represents:

```text
Funding/service model
```

---

## Agency

Represents:

```text
Provider organization
```

---

## Location

Represents:

```text
Operational facility
```

---

## Home

Represents:

```text
Residential environment
```

---

# 12. Organizational Relationships

```text
Country
 +- Jurisdiction
      +- Program
           +- Agency
                +- Location
                     +- Home
                          +- Person
```

---

# 13. Rule Domain Changes

Existing:

```text
RuleSet
```

---

Add:

```text
RuleScope
```

---

Purpose:

```text
Hierarchy-aware resolution.
```

---

Structure

```yaml
country:

jurisdiction:

program:

agency:

location:

home:
```

---

# 14. New Governance Concepts

Introduce:

```text
EthicalAssessment

AIUsageDeclaration

EthicalRiskClassification
```

---

Classification

```text
Governance Objects

Not Core Domain Objects
```

---

# 15. New Telemetry Concepts

Introduce:

```text
WorkflowComplexityMetric

AlertMetric

AttentionBudget
```

---

Classification

```text
Operational Governance
```

---

Purpose

```text
Support ADR-0015
```

---

# 16. Aggregate Ownership Matrix

| Aggregate | Owner |
|------------|---------|
| AccessibilityProfile | Person |
| Outcome | PlanVersion |
| Goal | Outcome |
| TaskDefinition | Goal |
| StaffCompetency | StaffMember |
| Certification | StaffCompetency |
| Authorization | StaffCompetency |
| Home | Location |
| Location | Agency |
| Agency | Program |

---

# 17. Aggregate Boundaries

## Person Boundary

Contains:

```text
Person

Accessibility

Consent

Relationships

Outcomes
```

---

Does Not Contain:

```text
Workflow metrics

Ethical reviews

Staff competency
```

---

## Workforce Boundary

Contains:

```text
Staff

StaffCompetency

Authorization

Certification
```

---

## Governance Boundary

Contains:

```text
EthicalAssessment

WorkflowMetrics

AIUsageDeclarations
```

---

# 18. Cross-Aggregate References

Allowed:

```text
Goal
 ? Outcome

Task
 ? Goal

StaffAssignment
 ? Authorization

Home
 ? Location
```

---

Prohibited:

```text
AccessibilityProfile
 ? Incident

Outcome
 ? StaffCompetency

Certification
 ? Person
```

---

# 19. New Enumerations

## OutcomeStatus

```text
PROPOSED

ACTIVE

ON_HOLD

ACHIEVED

DISCONTINUED
```

---

## CompetencyStatus

```text
PENDING

ACTIVE

EXPIRED

REVOKED

SUSPENDED
```

---

## EthicalRiskLevel

```text
LOW

MODERATE

HIGH

CRITICAL
```

---

## ReadingLevel

```text
STANDARD

SIMPLIFIED

EASY_READ

SUPPORTED
```

---

# 20. Event Model Additions

Add domain events:

```text
OutcomeCreated

OutcomeAchieved

AccessibilityUpdated

CompetencyGranted

CompetencyExpired

AuthorizationRevoked

HierarchyCreated
```

---

# 21. Service Additions

Create:

```text
OutcomeService

AccessibilityService

CompetencyService

RuleResolutionService

EthicalReviewService
```

---

# 22. Dependency Rules

## Accessibility

May depend on:

```text
Person
```

Only.

---

## Outcome

May depend on:

```text
Person

PlanVersion
```

---

## Competency

May depend on:

```text
StaffMember
```

Only.

---

## Organization

May not depend on:

```text
Plan

Outcome

Accessibility
```

---

# 23. Repository Files Requiring Update

Update:

```text
ooad.md
```

sections:

```text
Domain Objects

Class Diagrams

Relationships

Aggregate Definitions

Ownership Rules

Lifecycle Definitions
```

---

# 24. Migration Verification

The following shall remain unchanged:

```text
ConsentGrant

SupportRelationship

PlanVersion

Incident

Rule Engine Core
```

---

# 25. Acceptance Criteria

OOAD update is complete when:

```text
AccessibilityProfile is modeled.

Outcome hierarchy exists.

StaffCompetency exists.

Country hierarchy exists.

RuleScope exists.

Governance concepts exist.

No existing aggregate ownership
rules are violated.
```

---

# 26. Architectural Success Definition

The OOAD succeeds when:

```text
The architecture remains understandable.

Aggregate boundaries remain clear.

New capabilities integrate naturally.

No existing domain model requires redesign.

Future contributors can identify:

Who owns data

Where behavior belongs

How responsibilities are separated

without ambiguity.
```