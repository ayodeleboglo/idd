# PART-02
# ADR-0012
# Accessibility and Communication Profile

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0001 Rule-Based Architecture

ADR-0004 Modular Monolith

ADR-0007 Tenancy Model
```

Related Files:

```text
docs/architecture/ooad.md

docs/architecture/ooad-l4.md

docs/architecture/stakeholders.md

docs/architecture/enterprise-architecture.md

model/sysml/idd-platform.sysml
```

---

# 1. Problem Statement

Current architecture contains:

```text
Person.communicationNeeds
```

as a free-text attribute.

The stakeholder analysis identifies:

```text
Interpreter

Communication Partner

Language Access

Plain Language

Accessibility
```

as significant concerns.

The architecture currently treats accessibility as:

```text
A presentation concern
```

rather than:

```text
A domain concern
```

This does not adequately represent the needs of many individuals receiving IDD services.

---

# 2. Decision

Introduce:

```text
AccessibilityProfile
```

as a first-class aggregate within the Person domain.

The profile SHALL describe how information should be communicated.

The profile SHALL NOT contain clinical diagnoses.

---

# 3. Goals

The model SHALL support:

```text
Language access

Plain-language communication

Easy-read adaptation

Symbol support

Visual supports

Assistive technology

Sensory accommodations

Communication preferences
```

---

# 4. Non-Goals

AccessibilityProfile SHALL NOT:

```text
Store diagnoses

Determine capacity

Determine competence

Store IQ scores

Store clinical assessments

Replace treatment plans
```

---

# 5. Domain Principles

---

## Principle A

Accessibility is not treatment.

Accessibility modifies presentation.

---

## Principle B

Accessibility settings belong to the person.

Not to a plan version.

---

## Principle C

Accessibility survives plan changes.

A new plan should not require re-entering accessibility needs.

---

## Principle D

Accessibility preferences are not evidence of incapacity.

---

# 6. Aggregate Introduction

## New Aggregate

```text
AccessibilityProfile
```

---

## Ownership

```text
Person
  +-- AccessibilityProfile
```

---

# 7. Domain Model

```mermaid
classDiagram

Person --> AccessibilityProfile

AccessibilityProfile : preferredLanguage
AccessibilityProfile : readingLevel
AccessibilityProfile : communicationMode
AccessibilityProfile : symbolSupport
AccessibilityProfile : easyReadRequired
AccessibilityProfile : readAloudRequired
AccessibilityProfile : preferredFontScale
AccessibilityProfile : preferredContrast
AccessibilityProfile : voiceInputEnabled
AccessibilityProfile : speechOutputEnabled
AccessibilityProfile : sensoryNotes

AccessibilityProfile --> CommunicationPreference

AccessibilityProfile --> AccessibilityAccommodation
```

---

# 8. AccessibilityProfile Aggregate

## Attributes

```yaml
id:

tenant_id:

person_id:

preferred_language:

secondary_language:

reading_level:

communication_mode:

symbol_support:

easy_read_required:

read_aloud_required:

preferred_font_scale:

preferred_contrast:

voice_input_enabled:

speech_output_enabled:

sensory_notes:

effective_from:

effective_to:
```

---

# 9. Attribute Definitions

## preferred_language

Examples:

```text
English

Spanish

ASL

French
```

---

## reading_level

Examples:

```text
STANDARD

SIMPLIFIED

EASY_READ

SUPPORTED
```

---

## communication_mode

Examples:

```text
VERBAL

NON_VERBAL

AAC

SIGN_LANGUAGE

MIXED
```

---

## symbol_support

```text
true
false
```

Indicates symbols should accompany text.

---

## easy_read_required

Indicates:

```text
Short sentences

Reduced complexity

High-clarity presentation
```

---

## read_aloud_required

Indicates information should support audio rendering.

---

# 10. AccessibilityAccommodation Entity

Represents a reusable accommodation.

Examples:

```text
Visual Schedule

Picture-Based Interface

Sensory Break Reminder

Large Print
```

---

Attributes

```yaml
id:

profile_id:

type:

description:

status:
```

---

# 11. CommunicationPreference Entity

Represents communication preferences.

---

Examples

```text
Email

SMS

Phone Call

Printed Material

Visual Supports
```

---

Attributes

```yaml
id:

profile_id:

communication_channel:

preferred_time:

notes:
```

---

# 12. New Enterprise Capability

Add:

```text
C-27 Accessibility Accommodation
```

Definition:

```text
The ability to adapt system
interaction and communication
to the needs of a participant.
```

---

# 13. New Stakeholders

Add:

```text
Accessibility Specialist

Interpreter

Communication Partner
```

---

# 14. New Processes

Add:

```text
P-20 Accessibility Configuration
```

---

Trigger:

```text
New participant

Annual review

Communication needs change
```

---

Outputs:

```text
Updated AccessibilityProfile
```

---

# 15. New Use Cases

## UC-18

```text
Configure accessibility profile
```

Actor:

```text
Coordinator
```

---

## UC-19

```text
Review accessibility profile
```

Actor:

```text
DSP
```

---

## UC-20

```text
Apply accessibility adaptation
```

Actor:

```text
System
```

---

# 16. New Invariants

Add to:

```text
ooad-l4.md
```

---

## INV-19

```text
Every AccessibilityProfile belongs
to exactly one Person.
```

---

## INV-20

```text
Historical accessibility profiles
shall remain auditable.
```

---

## INV-21

```text
AccessibilityProfile shall not contain
diagnosis fields.
```

---

## INV-22

```text
Profile changes generate audit entries.
```

---

# 17. Physical Schema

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
      NOT NULL DEFAULT now()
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

# 18. Migration Strategy

## Migration 0004

Create:

```text
accessibility_profile

communication_preference

accessibility_accommodation
```

---

## Migration 0005

Add:

```text
tenant indexes

person foreign keys

audit integration
```

---

## Migration 0006

Seed:

```text
reading levels

communication modes

accommodation types
```

---

# 19. RLS Policies

AccessibilityProfile contains participant information.

Apply:

```text
ENABLE ROW LEVEL SECURITY

FORCE ROW LEVEL SECURITY
```

---

Policy:

```sql
tenant_id =
current_setting('app.tenant_id')
```

---

# 20. API Contracts

## Create Profile

```http
POST
/v1/persons/{id}/accessibility-profile
```

---

## Read Profile

```http
GET
/v1/persons/{id}/accessibility-profile
```

---

## Update Profile

```http
PUT
/v1/persons/{id}/accessibility-profile
```

---

## Add Accommodation

```http
POST
/v1/accessibility-profiles/{id}/accommodations
```

---

# 21. Events

## accessibility.created

```yaml
profile_id:
person_id:
```

---

## accessibility.updated

```yaml
profile_id:
person_id:
```

---

## accessibility.expired

```yaml
profile_id:
person_id:
```

---

# 22. SysML Requirements

Create:

```text
REQ-020 Accessibility Profile
```

Statement:

```text
The system shall support
AccessibilityProfile records.
```

---

```text
REQ-021 Communication Preferences
```

Statement:

```text
The system shall support
participant communication preferences.
```

---

```text
REQ-022 Accessible Presentation
```

Statement:

```text
The system shall support accessibility
adaptation using AccessibilityProfile.
```

---

# 23. Validation Tests

## T-ACC-01

Given:

```text
Accessibility profile exists
```

Expected:

```text
Profile retrieved successfully
```

---

## T-ACC-02

Given:

```text
Different tenant
```

Expected:

```text
Profile inaccessible
```

---

## T-ACC-03

Given:

```text
Profile updated
```

Expected:

```text
Audit entry generated
```

---

## T-ACC-04

Given:

```text
Attempt to add diagnosis
```

Expected:

```text
Validation failure
```

---

# 24. Traceability

```text
REQ-020
 -> AccessibilityProfile

REQ-021
 -> CommunicationPreference

REQ-022
 -> Accessibility Adaptation Services
```

---

# 25. Rollout Strategy

Phase 1

```text
Schema
```

---

Phase 2

```text
API
```

---

Phase 3

```text
Admin UI
```

---

Phase 4

```text
DSP UI adaptations
```

---

Phase 5

```text
Accessibility analytics
```

---

# 26. Acceptance Criteria

Implementation complete when:

```text
AccessibilityProfile exists as
a first-class aggregate.

Communication preferences are
structured and queryable.

Accessibility survives plan changes.

Accessibility remains separate
from clinical diagnosis.

Accessibility changes are auditable.

The architecture treats accessibility
as a domain capability rather than
a presentation concern.
```