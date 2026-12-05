# PART-12
# API Contracts and Integration Architecture
# Service Boundaries, API Standards, Events, and External Integration

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0012 Accessibility Profile

ADR-0013 Workforce Competency

ADR-0014 Outcome Hierarchy

ADR-0015 Cognitive Load

ADR-0016 Ethical Governance

Part-07 Organizational Hierarchy

Part-08 OOAD Updates

Part-09 OOAD-L4 Updates

Part-11 Physical Data Architecture
```

Target Artifacts:

```text
api/

contracts/

openapi/

events/

integration/
```

---

# 1. Purpose

This document defines the API and integration architecture required by the enhancement program.

The objectives are:

```text
Stable contracts

Strong tenancy boundaries

Deterministic authorization

Version-safe evolution

Event traceability

Cross-module decoupling
```

---

# 2. API Design Principles

---

## Principle A

APIs expose capability.

Not database tables.

---

## Principle B

Aggregate roots define APIs.

Child entities are not independently exposed unless required.

---

## Principle C

APIs must be tenant-aware.

Every request executes within:

```text
Tenant Context
```

---

## Principle D

Historical records are preserved.

Update operations should prefer:

```text
Versioning

Effective dating

Append operations
```

over destructive replacement.

---

## Principle E

Events communicate state change.

APIs communicate intent.

---

# 3. Versioning Strategy

All APIs SHALL support:

```text
/v1/
```

prefixes.

Example:

```http
/api/v1/persons
```

---

Future breaking changes:

```text
/v2/
/v3/
```

---

Non-breaking additions:

```text
New fields

New endpoints

New enum values
```

without version increment.

---

# 4. API Domain Boundaries

The enhancement package introduces:

```text
Accessibility API

Outcome API

Competency API

Hierarchy API

Governance API

Metrics API
```

---

# 5. Accessibility API

## Create Accessibility Profile

```http
POST
/api/v1/persons/{personId}/accessibility-profile
```

Purpose:

```text
Create profile for participant.
```

---

Request

```json
{
  "preferredLanguage": "English",
  "readingLevel": "EASY_READ",
  "communicationMode": "AAC",
  "easyReadRequired": true
}
```

---

Response

```json
{
  "profileId": "uuid",
  "status": "ACTIVE"
}
```

---

## Retrieve Accessibility Profile

```http
GET
/api/v1/persons/{personId}/accessibility-profile
```

---

## Update Profile

```http
PUT
/api/v1/persons/{personId}/accessibility-profile
```

---

## Add Accommodation

```http
POST
/api/v1/accessibility-profiles/{id}/accommodations
```

---

# 6. Outcome API

## Create Outcome

```http
POST
/api/v1/persons/{personId}/outcomes
```

---

Request

```json
{
  "title": "Increase community participation",
  "category": "COMMUNITY"
}
```

---

Response

```json
{
  "outcomeId": "uuid"
}
```

---

## Retrieve Outcome

```http
GET
/api/v1/outcomes/{id}
```

---

## Add Measure

```http
POST
/api/v1/outcomes/{id}/measures
```

---

## Add Target

```http
POST
/api/v1/outcomes/{id}/targets
```

---

## Submit Review

```http
POST
/api/v1/outcomes/{id}/reviews
```

---

## Mark Achieved

```http
POST
/api/v1/outcomes/{id}/achieve
```

---

# 7. Competency API

## Create Competency

```http
POST
/api/v1/staff/{staffId}/competencies
```

---

## Add Assessment

```http
POST
/api/v1/competencies/{id}/assessments
```

---

## Add Authorization

```http
POST
/api/v1/competencies/{id}/authorizations
```

---

## Revoke Authorization

```http
POST
/api/v1/authorizations/{id}/revoke
```

---

## Validate Assignment

```http
POST
/api/v1/assignments/validate
```

---

Request

```json
{
  "staffId": "uuid",
  "assignmentType": "TRANSPORT_DRIVER"
}
```

---

Response

```json
{
  "authorized": true,
  "reason": "ACTIVE_AUTHORIZATION"
}
```

---

# 8. Hierarchy API

## Create Country

```http
POST
/api/v1/countries
```

---

## Create Jurisdiction

```http
POST
/api/v1/jurisdictions
```

---

## Create Program

```http
POST
/api/v1/programs
```

---

## Create Agency

```http
POST
/api/v1/agencies
```

---

## Create Location

```http
POST
/api/v1/locations
```

---

## Create Home

```http
POST
/api/v1/homes
```

---

## Hierarchy Query

```http
GET
/api/v1/hierarchy/{id}
```

---

# 9. Rule Resolution API

## Resolve Effective Rules

```http
POST
/api/v1/rules/resolve
```

---

Request

```json
{
  "country": "US",
  "jurisdiction": "NY",
  "program": "OPWDD",
  "agency": "AGENCY_A",
  "location": "QUEENS",
  "home": "HOME_4"
}
```

---

Response

```json
{
  "ruleSetId": "uuid",
  "effectiveRules": []
}
```

---

# 10. Governance API

## Create Ethical Assessment

```http
POST
/api/v1/governance/ethical-assessments
```

---

## Retrieve Assessment

```http
GET
/api/v1/governance/ethical-assessments/{id}
```

---

## Register AI Usage

```http
POST
/api/v1/governance/ai-declarations
```

---

## Risk Classification

```http
POST
/api/v1/governance/risk-classification
```

---

# 11. Metrics API

## Workflow Metrics

```http
GET
/api/v1/metrics/workflows
```

---

## Workflow Detail

```http
GET
/api/v1/metrics/workflows/{name}
```

---

## Alert Metrics

```http
GET
/api/v1/metrics/alerts
```

---

## Cognitive Load Summary

```http
GET
/api/v1/metrics/cognitive-load
```

---

# 12. Security Model

All APIs require:

```text
Authentication

Authorization

Tenant Validation
```

before business processing.

---

Request lifecycle:

```text
Authenticate

Authorize

Validate Tenant

Execute

Audit

Respond
```

---

# 13. Authorization Matrix

| Domain | Required Permission |
|----------|-------------------|
| Accessibility | PERSON_EDIT |
| Outcomes | PLAN_EDIT |
| Competencies | STAFF_MANAGE |
| Hierarchy | ORGANIZATION_ADMIN |
| Governance | GOVERNANCE_ADMIN |
| Metrics | REPORT_VIEW |

---

# 14. Audit Integration

The following commands SHALL create audit records.

```text
Accessibility Update

Outcome Achieved

Outcome Review

Authorization Granted

Authorization Revoked

Hierarchy Updated

Ethics Assessment Created
```

---

Audit envelope:

```json
{
  "actor": "",
  "action": "",
  "resource": "",
  "timestamp": ""
}
```

---

# 15. Event Architecture

Events communicate state changes.

Commands communicate intent.

---

# 16. Accessibility Events

```text
accessibility.created

accessibility.updated

accessibility.accommodation-added

accessibility.expired
```

---

Payload

```json
{
  "profileId": "",
  "personId": ""
}
```

---

# 17. Outcome Events

```text
outcome.created

outcome.updated

outcome.reviewed

outcome.achieved

outcome.discontinued
```

---

# 18. Competency Events

```text
competency.created

competency.activated

competency.expired

authorization.granted

authorization.revoked
```

---

# 19. Hierarchy Events

```text
country.created

jurisdiction.created

agency.created

location.created

home.created
```

---

# 20. Governance Events

```text
ethical.review.completed

ethical.risk.escalated

ai.declaration.created
```

---

# 21. Event Envelope Standard

All events SHALL share:

```json
{
  "eventId": "",
  "eventType": "",
  "timestamp": "",
  "tenantId": "",
  "payload": {}
}
```

---

# 22. Idempotency Requirements

Commands SHALL support:

```text
Idempotency Key
```

for:

```text
Create Outcome

Create Accessibility Profile

Create Authorization

Create Ethical Assessment
```

---

# 23. Error Model

Standard response:

```json
{
  "errorCode": "",
  "message": "",
  "correlationId": ""
}
```

---

# 24. Validation Rules

Request validation SHALL occur before:

```text
Persistence

Event Publication

Rule Evaluation
```

---

Invalid payloads:

```text
400 Bad Request
```

---

Authorization failures:

```text
403 Forbidden
```

---

Tenant violations:

```text
403 Forbidden
```

---

Missing resources:

```text
404 Not Found
```

---

# 25. Integration Boundaries

External systems SHALL NOT directly modify:

```text
Outcome Review

Competency Assessment

Ethical Assessment
```

These records are append-only.

---

# 26. Reporting Interfaces

Supported consumers:

```text
BI platforms

Regulatory reporting

Analytics services

Operational dashboards
```

through read models only.

---

# 27. OpenAPI Requirements

Every endpoint SHALL define:

```text
Request schema

Response schema

Error schema

Authorization requirements

Examples
```

---

Coverage target:

```text
100%
```

---

# 28. Contract Testing Requirements

Every API SHALL include:

```text
Happy path

Authorization failure

Validation failure

Tenant isolation

Concurrency test
```

---

# 29. Acceptance Criteria

API package complete when:

```text
Accessibility APIs exist.

Outcome APIs exist.

Competency APIs exist.

Hierarchy APIs exist.

Governance APIs exist.

Events are standardized.

Audit integration exists.

Authorization is enforced.

Tenant isolation verified.
```

---

# 30. Architectural Success Definition

The API architecture succeeds when:

```text
Domain boundaries remain clear.

Contracts remain stable.

Events remain traceable.

Integrations remain safe.

New capabilities can evolve without
breaking existing consumers.

The API layer reflects the domain model
rather than exposing the database structure.
```