# PART-15
# Reference Architecture and Future-State Blueprint
# Target-State Architecture 2027–2030

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
Part-01 through Part-14
```

Target Artifacts:

```text
docs/architecture/future-state.md

docs/architecture/reference-architecture.md

docs/architecture/target-state.md
```

---

# 1. Purpose

Previous documents define:

```text
What to build

Why to build it

How to build it

How to verify it
```

This document defines:

```text
What the completed platform should become.
```

It provides the future-state architecture vision against which all future decisions may be evaluated.

---

# 2. Vision Statement

The Cairn platform shall become:

```text
A person-centered,
rights-preserving,
outcome-driven,
jurisdiction-aware
service management platform
for disability and human services.
```

The platform shall support:

```text
Participants

Families

DSPs

Clinicians

Supervisors

Administrators

Regulators
```

without allowing any stakeholder perspective to dominate the rights of the individual.

---

# 3. Architectural North Star

When evaluating future changes, the preferred solution is the one that:

```text
Increases autonomy

Reduces cognitive burden

Improves outcome visibility

Preserves auditability

Maintains explainability

Minimizes complexity
```

---

# 4. Future-State Platform Model

```mermaid
graph TD

Person

Accessibility

Outcomes

Supports

Consent

Rules

Competency

Operations

Governance

Analytics

Person --> Accessibility

Person --> Outcomes

Person --> Supports

Person --> Consent

Outcomes --> Analytics

Rules --> Operations

Competency --> Operations

Governance --> Analytics
```

---

# 5. Core Architectural Domains

The completed architecture consists of six primary domains.

---

## Domain A

Person Domain

Contains:

```text
Person

Preferences

Accessibility

Consent

Relationships
```

---

## Domain B

Planning Domain

Contains:

```text
PlanVersion

Outcome

Goal

Task
```

---

## Domain C

Operations Domain

Contains:

```text
Incident

Scheduling

Workflow

Documentation

Assignments
```

---

## Domain D

Workforce Domain

Contains:

```text
Staff

Competency

Authorization

Training

Delegation
```

---

## Domain E

Governance Domain

Contains:

```text
Rules

Ethics

Audit

Policy

Compliance
```

---

## Domain F

Reporting Domain

Contains:

```text
Analytics

Metrics

Outcome Reporting

Operational Reporting
```

---

# 6. Person-Centered Architecture

The platform SHALL maintain:

```text
Person
```

as the primary aggregate.

It SHALL NOT become:

```text
Program-centered

Funding-centered

Compliance-centered
```

---

Every major workflow should begin with:

```text
Who is the person?

What is the desired outcome?

What support is necessary?
```

before considering reporting or compliance requirements.

---

# 7. Accessibility Future State

Accessibility shall evolve from:

```text
UI adaptation
```

to:

```text
Platform-wide participation support.
```

---

Future capabilities may include:

```text
Dynamic language adaptation

Symbol support

Read-aloud support

Alternative navigation modes

Communication-specific workflows
```

provided they preserve ADR-0012 boundaries.

---

# 8. Outcome-Driven Planning Future State

The planning architecture should evolve toward:

```text
Outcome

? Goal

? Task

? Measurement

? Review

? Improvement
```

rather than:

```text
Task completion

? Reporting
```

---

Success is measured by:

```text
Improved outcomes
```

not:

```text
Completed tasks
```

---

# 9. Workforce Future State

Future workforce architecture should support:

```text
Competency visibility

Authorization management

Delegation tracking

Workforce readiness

Knowledge continuity
```

without becoming a replacement HR system.

---

# 10. Organizational Future State

The hierarchy:

```text
Country

? Jurisdiction

? Program

? Agency

? Location

? Home
```

provides sufficient scalability for:

```text
National deployments

Multi-state deployments

Provider consortiums

International expansion
```

without further structural redesign.

---

# 11. Rule Engine Future State

The rule engine remains:

```text
Configuration-driven

Jurisdiction-aware

Versioned
```

and SHALL remain separate from:

```text
Business logic

Participant decisions
```

---

The rule engine should answer:

```text
What regulation applies?
```

but never:

```text
What is best for the person?
```

---

# 12. Ethical Future State

Ethics transitions from:

```text
Implied architecture
```

to:

```text
Explicit architecture.
```

---

Every future capability should be evaluated against:

```text
Autonomy

Transparency

Explainability

Least Data

Human Accountability
```

---

# 13. AI Future State

AI is expected to become increasingly useful.

The architecture therefore defines:

```text
Human-Assisted AI

not

AI-Assisted Humans
```

as the preferred model.

---

AI may assist in:

```text
Summarization

Drafting

Pattern discovery

Reporting
```

---

AI shall not become authoritative for:

```text
Clinical decisions

Restrictions

Service denials

Consent decisions

Eligibility determinations
```

---

# 14. Reporting Future State

Reporting will evolve toward:

```text
Outcome Analytics

Operational Analytics

Governance Analytics

Accessibility Analytics
```

rather than:

```text
Activity reporting only.
```

---

# 15. Cognitive Load Future State

The platform shall continue to optimize for:

```text
DSP attention preservation.
```

Target experience:

```text
Fast

Mobile

Offline tolerant

Minimal training required
```

---

Every release should reduce:

```text
Navigation effort

Documentation burden

Decision burden
```

rather than increase them.

---

# 16. Governance Future State

Future governance should support:

```text
Continuous architecture review

Policy review

Ethical review

AI governance

Traceability validation
```

as repeatable processes.

---

Governance should become:

```text
Predictable

Measurable

Documented
```

rather than relationship-dependent.

---

# 17. Quality Attributes

The completed architecture should optimize for:

---

## Availability

```text
High operational continuity
```

---

## Auditability

```text
Complete historical evidence
```

---

## Explainability

```text
Transparent behavior
```

---

## Flexibility

```text
Configuration over code
```

---

## Maintainability

```text
Modular domains
```

---

## Usability

```text
Low cognitive burden
```

---

# 18. Anti-Goals

The architecture SHALL NOT become:

---

## Anti-Goal A

Compliance-first software.

---

## Anti-Goal B

Staff surveillance software.

---

## Anti-Goal C

AI decision-making software.

---

## Anti-Goal D

Microservice complexity without demonstrated need.

---

## Anti-Goal E

Program-centric architecture.

---

# 19. Future ADR Candidates

The following future ADRs are anticipated.

---

## ADR-0017

Analytics Architecture

---

## ADR-0018

Internal Event Platform

---

## ADR-0019

Document and Evidence Architecture

---

## ADR-0020

Scheduling and Workforce Optimization

---

## ADR-0021

Participant Communication Platform

---

## ADR-0022

AI Assistance Framework

---

## ADR-0023

Advanced Accessibility Framework

---

# 20. Architecture Fitness Metrics

Target-state success can be evaluated through:

---

### Metric F-01

Outcome Coverage

```text
100%
Goals linked to Outcomes
```

---

### Metric F-02

Authorization Integrity

```text
100%
Restricted work authorized
```

---

### Metric F-03

Accessibility Adoption

```text
Accessibility profiles used
where accommodations are needed
```

---

### Metric F-04

Review Completion

```text
Outcome reviews completed
on schedule
```

---

### Metric F-05

Governance Coverage

```text
Ethical reviews completed
for governed changes
```

---

### Metric F-06

Traceability Completeness

```text
Complete ADR ? Requirement
? Implementation traceability
```

---

# 21. Reference Architecture Summary

The completed architecture may be summarized as:

```text
Person First

Outcomes Second

Operations Third

Compliance Fourth
```

not:

```text
Compliance First

Operations Second

People Third
```

---

# 22. Long-Term Success Definition

The architecture succeeds over the next decade when:

```text
New jurisdictions can be added
through configuration.

New programs can be added
without redesign.

New accessibility needs can be supported.

Outcome progress becomes visible.

Authorization becomes enforceable.

Governance remains transparent.

AI remains accountable.

Historical integrity remains preserved.
```

---

# 23. Program Closure Statement

Completion of Parts 01–15 establishes:

```text
Accessibility Architecture

Competency Architecture

Outcome Architecture

Cognitive Load Architecture

Ethical Architecture

Organizational Hierarchy

OOAD Extensions

OOAD-L4 Extensions

SysML Extensions

Persistence Architecture

API Architecture

Verification Architecture

Implementation Roadmap

Reference Architecture
```

as a coherent enhancement package.

---

# 24. Final Architectural Principle

If future contributors remember only one principle, it should be:

```text
The platform exists
to improve the lives of people.

Every architectural decision
must ultimately serve that purpose.
```