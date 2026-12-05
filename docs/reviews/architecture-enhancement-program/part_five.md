# PART-05
# ADR-0015
# DSP Cognitive Load Budget Architecture

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0001 Rule-Based Architecture

ADR-0004 Modular Monolith

ADR-0012 Accessibility Profile

ADR-0014 Outcome Hierarchy
```

Related Artifacts:

```text
docs/architecture/enterprise-architecture.md

docs/architecture/ooad.md

docs/architecture/ooad-l4.md

docs/architecture/cognitive-load.md

model/sysml/idd-platform.sysml
```

---

# 1. Problem Statement

The existing architecture repeatedly identifies operational realities including:

```text
Shift work

Staff turnover

Time pressure

Shared devices

Poor connectivity

Mobile-first usage

Documentation burden
```

Yet the architecture contains no measurable constraints on complexity.

Consequently:

```text
Good domain models may produce
poor operational experiences.

Workflows may become technically
correct but operationally unusable.
```

The architecture currently defines:

```text
What the system must do.
```

It does not adequately define:

```text
How difficult the system may be to use.
```

---

# 2. Decision

Introduce:

```text
DSP Cognitive Load Budget
```

as an architectural constraint.

Future changes SHALL be evaluated against a measurable cognitive load budget.

The budget becomes a non-functional architecture requirement.

---

# 3. Architectural Motivation

A DSP is often simultaneously responsible for:

```text
Participant support

Safety supervision

Medication-related activities

Transportation

Documentation

Behavior support

Family communication

Community participation
```

Architecture must therefore optimize for:

```text
Minimal cognitive overhead
```

rather than:

```text
Maximum feature completeness
```

---

# 4. Design Principles

---

## Principle A

Cognitive effort is a system resource.

Excessive complexity is an architectural defect.

---

## Principle B

The system shall optimize for the most time-constrained user.

---

## Principle C

Frequent workflows must be simpler than rare workflows.

---

## Principle D

Documentation should occur where work occurs.

---

## Principle E

The architecture must reduce memory burden.

Users should not need to remember information the system can track.

---

# 5. Cognitive Load Budget

The following limits establish architectural targets.

---

## Documentation Event

Target:

```text
= 90 seconds
```

from start to completion.

---

## Incident Initiation

Target:

```text
= 30 seconds
```

to create initial incident record.

---

## Routine Task Completion

Target:

```text
= 5 interactions
```

to record completion.

---

## Critical Escalation

Target:

```text
= 60 seconds
```

to initiate.

---

## Daily Dashboard

Target:

```text
= 7 visible priority items
```

before prioritization or grouping.

---

## Alert Volume

Target:

```text
= 5 critical alerts
per user per shift
```

before alert compression strategies apply.

---

# 6. Cognitive Load Metrics

All new workflows SHALL measure:

```text
Decision Count

Tap Count

Field Count

Average Duration

Error Rate

Retry Rate
```

---

# 7. Definitions

## Decision Count

Number of independent decisions a user must make.

---

Example

Bad:

```text
Select category

Select type

Select subtype

Select reason

Select severity

Select source
```

Decision count:

```text
6
```

---

Goal:

```text
= 3
```

for common workflows.

---

## Tap Count

Number of interactions required from initial screen to completion.

---

Target:

```text
= 5
```

for high-frequency actions.

---

## Context Switch Count

Number of screens requiring user reorientation.

---

Target:

```text
= 2
```

for primary workflows.

---

# 8. New Architecture Capability

Add:

```text
C-30 Cognitive Load Governance
```

Definition:

```text
Measure and govern user effort
across all workflows.
```

---

# 9. New Architectural Concepts

Introduce:

```text
Cognitive Budget

Workflow Complexity Score

Attention Cost

Alert Fatigue Index
```

---

# 10. Workflow Complexity Score

Formula:

```text
Complexity Score =
Decision Count
+
Context Switch Count
+
(Alert Count × 2)
```

---

Interpretation

```text
0-5      Excellent

6-10     Acceptable

11-15    Review Required

>15      Architectural Defect
```

---

# 11. Attention Cost Model

Attention consumption categories:

```text
Low

Moderate

High

Critical
```

---

Examples

Low

```text
Task completion
```

---

Moderate

```text
Progress note
```

---

High

```text
Incident creation
```

---

Critical

```text
Participant safety event
```

---

# 12. Alert Fatigue Strategy

Future implementations SHALL support:

```text
Aggregation

Prioritization

Suppression rules

Notification windows
```

---

Prohibited:

```text
Repeated duplicate alerts

Infinite reminder loops

Alert escalation without expiry
```

---

# 13. Offline-First Requirements

Architecture review identified:

```text
Variable connectivity
```

as a recurring concern.

The platform SHALL assume:

```text
Temporary loss of network access.
```

---

Requirement:

```text
Most DSP workflows shall tolerate
offline operation.
```

---

# 14. Mobile-First Requirements

All DSP-centric workflows SHALL assume:

```text
One-handed operation

Outdoor usage

Walking usage

Vehicle transport scenarios

Shared devices
```

---

# 15. New Use Cases

## UC-31

Measure workflow complexity

Actor:

```text
Architect
```

---

## UC-32

Analyze alert burden

Actor:

```text
System
```

---

## UC-33

Evaluate workflow redesign

Actor:

```text
Product Team
```

---

# 16. OOAD Updates

Add concepts:

```text
WorkflowComplexityMetric

AlertMetric

AttentionBudget

CognitiveLoadAssessment
```

These are architecture-supporting entities.

Not participant-facing entities.

---

# 17. OOAD-L4 Invariants

## INV-27

```text
Primary documentation workflows
must define completion metrics.
```

---

## INV-28

```text
Critical workflow timing
must be measurable.
```

---

## INV-29

```text
Alerts require classification.
```

---

## INV-30

```text
Duplicate active alerts
must be suppressible.
```

---

# 18. Database Schema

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

# 19. Migration Strategy

## Migration-0013

Create:

```text
workflow_metric

alert_metric
```

---

## Migration-0014

Create views:

```text
workflow_complexity_view

alert_fatigue_view
```

---

# 20. Telemetry Requirements

Capture:

```text
Workflow Start

Workflow Complete

Workflow Cancel

Error Event

Retry Event
```

---

Explicitly Prohibited:

```text
Capturing participant content
for workflow analytics.
```

---

# 21. API Contracts

## Workflow Metrics

```http
GET
/v1/metrics/workflows
```

---

## Workflow Detail

```http
GET
/v1/metrics/workflows/{name}
```

---

## Alert Metrics

```http
GET
/v1/metrics/alerts
```

---

# 22. SysML Requirements

## REQ-029

Workflow Simplicity

```text
The system shall measure
workflow completion effort.
```

---

## REQ-030

Cognitive Load Management

```text
The system shall support
cognitive load evaluation.
```

---

## REQ-031

Alert Fatigue Protection

```text
The system shall support
alert burden monitoring.
```

---

## REQ-032

Mobile-First Usage

```text
The platform shall support
mobile-first workflows.
```

---

## REQ-033

Offline Tolerance

```text
The platform shall support
temporary loss of connectivity.
```

---

# 23. Architecture Review Gates

Every new workflow proposal SHALL provide:

```text
Expected duration

Expected tap count

Expected decision count

Offline behavior

Alert impact
```

---

Pull Requests missing these metrics SHALL fail architecture review.

---

# 24. Acceptance Tests

## TC-CL-01

Workflow measured.

Expected:

```text
Complexity score calculated.
```

---

## TC-CL-02

Alert generated repeatedly.

Expected:

```text
Suppression strategy applied.
```

---

## TC-CL-03

Offline mode entered.

Expected:

```text
Workflow completes successfully.
```

---

## TC-CL-04

Workflow exceeds complexity threshold.

Expected:

```text
Architecture review warning.
```

---

## TC-CL-05

Dashboard displays excessive items.

Expected:

```text
Prioritization mechanism applied.
```

---

# 25. Rollout Strategy

Phase 1

```text
Metric definitions
```

---

Phase 2

```text
Telemetry framework
```

---

Phase 3

```text
Workflow measurement
```

---

Phase 4

```text
Alert burden analytics
```

---

Phase 5

```text
Architecture review integration
```

---

# 26. Success Criteria

Implementation complete when:

```text
Workflow complexity becomes measurable.

DSP burden becomes visible.

Alert fatigue becomes measurable.

Mobile-first requirements become enforceable.

Offline operation becomes testable.

Future features cannot increase complexity
without explicit architectural review.
```

---

# 27. Architectural Success Definition

The platform succeeds when a DSP can:

```text
Document quickly.

Record incidents rapidly.

Complete routine work with minimal effort.

Work during connectivity loss.

Focus on people rather than software.
```

The architecture shall treat:

```text
Human attention
```

as a finite resource worthy of explicit protection.