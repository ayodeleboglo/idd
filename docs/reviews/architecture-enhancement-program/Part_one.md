PART-01
Repository Extension Program
Comprehensive Architecture Enhancement Program
Repository: Cairn (idd)
Document ID: REP-001
Status: Proposed
Intended Consumers
Repository Owner
Architecture Reviewers
Future Contributors
AI Implementation Agents
Systems Engineers
Compliance Reviewers
1. Executive Summary

This program defines a controlled architecture evolution for the Cairn repository.

The purpose is not to redesign the existing architecture.

The purpose is to strengthen specific areas where the architecture is already signaling future expansion needs.

The review found the current architecture to be unusually mature in:

person-centered planning
jurisdiction abstraction
rule-based compliance
consent modeling
supported decision-making
immutable plan versioning
incident traceability
auditability
tenancy

The proposed changes therefore extend the architecture rather than replace it.

2. Repository Position
Existing Strengths

The repository already contains:

Person-Centered Planning

Implemented through:

Person
Plan
PlanVersion
Goal
TaskDefinition


and associated review processes.

Consent Granularity

Implemented through:

ConsentGrant
SupportRelationship
Assent
Authority


which already exceed many commercial systems.

Supported Decision-Making

CRPD-driven support structures already exist.

Incident Architecture

The repository already correctly implements:

Persist before evaluate


for incident safety workflows.

3. Explicitly Protected Architecture

Implementation agents SHALL NOT redesign any item in this section.

Protected Decision P-01

Rule-Based Architecture

Current ADR:

ADR-0001


Protected.

Reason:

The architecture is fundamentally jurisdiction-driven.

Protected Decision P-02

Configurable Jurisdictions

Current ADR:

ADR-0003


Protected.

Reason:

Fourth-jurisdiction configuration test.

Protected Decision P-03

Modular Monolith

Current ADR:

ADR-0004


Protected.

Protected Decision P-04

Append-Only Plan Versions

Protected.

Reason:

Critical regulatory evidence requirement.

Protected Decision P-05

ConsentGrant

Protected.

Reason:

Already models:

Relationship

Authority

Assent


correctly.

Protected Decision P-06

SupportRelationship

Protected.

Reason:

Aligned with CRPD approach already adopted.

Protected Decision P-07

Rules Never Decide Care

Protected.

Reason:

Core safety principle.

4. Problems Remaining

Five major gaps remain.

Gap A

Accessibility exists as a UI requirement.

It does not exist as a domain entity.

Evidence:

communicationNeeds


is free text.

Gap B

Competency exists conceptually.

Competency does not exist structurally.

Evidence:

C-15 Workforce Competency


exists but lacks aggregate implementation.

Gap C

Goals exist.

Outcome hierarchy does not.

Current:

Plan
 -> Goal
     -> Task


Desired:

Outcome
 -> Goal
     -> Task

Gap D

DSP burden is acknowledged.

DSP burden is not governed.

Evidence:

Repeated references to:

time pressure
poor connectivity
mobile work
turnover


without architecture constraints.

Gap E

Ethics is embedded.

Ethics is not documented.

There is no dedicated architecture artifact.

5. Enhancement Roadmap

The following ADRs SHALL be created.

ADR-0012

Accessibility and Communication Profile

Deliverable:

AccessibilityProfile

ADR-0013

Workforce Competency and Authorization

Deliverable:

StaffCompetency

ADR-0014

Outcome Hierarchy

Deliverable:

Outcome
OutcomeMeasure
OutcomeTarget

ADR-0015

DSP Cognitive Load Budget

Deliverable:

Measured complexity limits

ADR-0016

Ethical Architecture Principles

Deliverable:

Ethics architecture document

6. Jurisdiction Hierarchy Evolution
Current State
Jurisdiction
 -> Program

Future State
Country
 +- Jurisdiction
      +- Program
           +- Agency
                +- Location
                     +- Home
                          +- Person

Purpose

Enables:

United States

Canada

Australia

United Kingdom

European Programs


without redesign.

Rule Scope Expansion

Current:

RuleSet


Future:

country:
jurisdiction:
program:
agency:
location:

Example
country: US

jurisdiction: NY

program: OPWDD-HABILITATION

agency: Agency-A

location: Queens-West

home: Residence-04

7. Repository Documents Added

Create:

docs/architecture/accessibility.md

docs/architecture/workforce-competency.md

docs/architecture/outcome-hierarchy.md

docs/architecture/cognitive-load.md

docs/architecture/ethics.md

docs/architecture/jurisdiction-hierarchy.md

8. Enterprise Architecture Changes
Existing Capability
C-15 Workforce Competency


Expand capability definition.

Add Capability
C-27 Accessibility Accommodation


Definition:

Enable communication and accessibility
adaptation across users and participants.

Add Capability
C-28 Workforce Authorization


Definition:

Ensure only authorized staff perform
restricted activities.

Add Capability
C-29 Ethical Governance


Definition:

Maintain ethical accountability across
data collection and workflow design.

9. Stakeholder Changes

Add:

Accessibility Specialist

Interpreter

Communication Partner


because the current register identifies these concerns but does not model them structurally.

10. AI Implementation Agent Constraints

Future implementation agents SHALL NOT:

Constraint A

Replace ConsentGrant.

Constraint B

Replace SupportRelationship.

Constraint C

Replace PlanVersion.

Constraint D

Replace Incident Lifecycle.

Constraint E

Convert architecture to microservices.

Constraint F

Introduce Care-Deciding AI.

11. Traceability Impact

The following additions require new SysML requirements:

REQ-020 Accessibility Profile

REQ-021 Communication Adaptation

REQ-022 Plain Language Support

REQ-023 Staff Competency

REQ-024 Authorization Validation

REQ-025 Outcome Structure

REQ-026 Outcome Measurement

REQ-027 DSP Cognitive Load

REQ-028 Ethical Data Governance

12. Implementation Phases
Phase 1

Architecture

ADR-0012
ADR-0013
ADR-0014

Phase 2

Model Updates

OOAD

OOAD-L4

SysML

Phase 3

Persistence

Database schema

Migrations

Validation tests

Phase 4

Governance

ADR-0015

ADR-0016

Phase 5

Verification

Traceability

Architecture review

Acceptance test execution

13. Pull Request Breakdown
PR-01
ADR-0012
accessibility.md

PR-02
ADR-0013
workforce-competency.md

PR-03
ADR-0014
outcome-hierarchy.md

PR-04
OOAD updates
OOAD-L4 updates

PR-05
ADR-0015
cognitive-load.md

PR-06
ADR-0016
ethics.md

PR-07
jurisdiction-hierarchy.md
rule hierarchy updates

14. Definition of Success

Implementation succeeds when:

Accessibility becomes a first-class concept.

Competency becomes enforceable.

Outcomes become explicit domain objects.

DSP burden becomes measurable.

Ethics become explicit architecture.

Jurisdictions become globally scalable.


while preserving:

ConsentGrant

SupportRelationship

Rule-driven compliance

Incident safety architecture

Modular monolith

Append-only evidence


which remain among the strongest parts of the current repository.