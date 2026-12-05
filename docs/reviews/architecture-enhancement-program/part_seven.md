# PART-07
# Jurisdiction Hierarchy Expansion Architecture
# Country ? Jurisdiction ? Program ? Agency ? Location ? Home

Status: Proposed

Author: Repository Extension Program

Date: 2026-12-04

Depends On:

```text
ADR-0001 Rule-Based Architecture

ADR-0003 Jurisdiction Configuration

ADR-0004 Modular Monolith

Existing Tenancy Architecture
```

Related Artifacts:

```text
docs/architecture/enterprise-architecture.md

docs/architecture/ooad.md

docs/architecture/ooad-l4.md

docs/architecture/jurisdiction-hierarchy.md

model/sysml/idd-platform.sysml
```

---

# 1. Problem Statement

The current architecture successfully supports:

```text
Jurisdiction
    ?
Program
```

This is sufficient for:

```text
Single-country deployments

Initial multi-state deployments

Rule-driven compliance
```

However future expansion introduces requirements not fully represented by the current hierarchy.

Examples:

```text
United States

Canada

Australia

United Kingdom

European Union Programs
```

Within these environments there may be:

```text
Multiple jurisdictions

Multiple agencies

Multiple service locations

Multiple homes
```

managed under the same platform.

The current hierarchy lacks explicit organizational structure beneath Program and above Person.

---

# 2. Decision

Expand the organizational hierarchy to:

```text
Country
 +-- Jurisdiction
      +-- Program
           +-- Agency
                +-- Location
                     +-- Home
                          +-- Person
```

This hierarchy SHALL become the reference architecture for:

```text
Organizational ownership

Rule inheritance

Reporting

Authorization

Service delivery scope
```

---

# 3. Architectural Objectives

The hierarchy SHALL support:

```text
Global expansion

Multi-state operation

Multi-agency operation

Shared platform deployment

Rule inheritance

Organizational reporting

Granular authorization
```

without changing the core domain.

---

# 4. Design Principle

## Principle A

People remain primary.

The hierarchy exists to organize service delivery.

The hierarchy shall never become the primary domain concept.

---

## Principle B

Rules flow downward.

---

Example:

```text
Country Rule

inherits to

Jurisdiction

inherits to

Program

inherits to

Agency

inherits to

Location

inherits to

Home
```

---

## Principle C

Overrides should be rare.

The higher level should define defaults.

---

## Principle D

The Fourth Jurisdiction Test remains mandatory.

A new jurisdiction shall require:

```text
Configuration

not

Code changes
```

---

# 5. Logical Hierarchy

## Country

Represents a sovereign operating environment.

Examples:

```text
United States

Canada

Australia

United Kingdom
```

---

Responsibilities:

```text
Currency

National standards

Reporting defaults

Country-level rules
```

---

## Jurisdiction

Represents a state, province, territory, or analogous regulatory authority.

Examples:

```text
New York

Pennsylvania

Ontario

Queensland
```

---

Responsibilities:

```text
Regulatory rules

Reporting obligations

Taxonomy differences

Authority definitions
```

---

## Program

Represents a funding or service model.

Examples:

```text
OPWDD Residential Habilitation

Employment Supports

Community Living

Supported Independent Living
```

---

Responsibilities:

```text
Program eligibility

Program funding

Program reporting

Program restrictions
```

---

## Agency

Represents an operating organization.

Examples:

```text
Agency A

Agency B

County Provider

Provider Network
```

---

Responsibilities:

```text
Staff

Policies

Operations

Service delivery
```

---

## Location

Represents a facility or operational site.

Examples:

```text
Queens Cluster

Regional Office

Community Hub

Day Program Site
```

---

Responsibilities:

```text
Scheduling

Operations

Resource allocation
```

---

## Home

Represents a residence.

Examples:

```text
Residence 1

Residence 4

Elm Street Home

Supported Apartment 3
```

---

Responsibilities:

```text
Residents

House staffing

Safety records

Home-specific supports
```

---

# 6. Complete Domain Hierarchy

```mermaid
graph TD

Country

Country --> Jurisdiction

Jurisdiction --> Program

Program --> Agency

Agency --> Location

Location --> Home

Home --> Person
```

---

# 7. Rule Inheritance Model

Current architecture already supports rule-driven behavior.

This ADR extends rule targeting.

---

## Country Rules

Examples:

```text
Privacy standards

Accessibility defaults

National reporting rules
```

---

## Jurisdiction Rules

Examples:

```text
OPWDD

OMH

State reporting

Incident criteria
```

---

## Program Rules

Examples:

```text
Service limits

Funding constraints

Documentation requirements
```

---

## Agency Rules

Examples:

```text
Internal policies

Training policies

Operational standards
```

---

## Location Rules

Examples:

```text
Operational schedules

Building restrictions

Emergency procedures
```

---

## Home Rules

Examples:

```text
House procedures

Resident-specific accommodations
```

---

# 8. Rule Resolution Order

Priority:

```text
Home

Location

Agency

Program

Jurisdiction

Country
```

Most specific rule wins.

---

Example:

```text
Country Rule:
Documentation within 72 hours

Agency Rule:
Documentation within 48 hours
```

Result:

```text
48 hours
```

---

# 9. Organizational Aggregate Design

## Country

```yaml
id:

code:

name:

status:

created_at:
```

---

## Jurisdiction

```yaml
id:

country_id:

code:

name:

status:
```

---

## Program

```yaml
id:

jurisdiction_id:

program_code:

name:

status:
```

---

## Agency

```yaml
id:

program_id:

agency_code:

name:

status:
```

---

## Location

```yaml
id:

agency_id:

location_code:

name:

status:
```

---

## Home

```yaml
id:

location_id:

home_code:

name:

capacity:

status:
```

---

# 10. New Enterprise Capabilities

Add:

```text
C-31 Organizational Hierarchy Management
```

Definition:

```text
Manage organizational structure
across countries and programs.
```

---

Add:

```text
C-32 Rule Scope Resolution
```

Definition:

```text
Determine effective rules
through hierarchy evaluation.
```

---

# 11. New Processes

## P-25 Hierarchy Management

---

Trigger:

```text
New jurisdiction

New agency

New location

New home
```

---

Output:

```text
Updated hierarchy
```

---

## P-26 Rule Resolution

---

Trigger:

```text
Rule evaluation request
```

---

Output:

```text
Resolved rule set
```

---

# 12. New Use Cases

## UC-37

Create Country

---

## UC-38

Create Jurisdiction

---

## UC-39

Create Agency

---

## UC-40

Create Location

---

## UC-41

Create Home

---

## UC-42

Resolve Effective Rules

---

# 13. OOAD Updates

Add entities:

```text
Country

Jurisdiction

Program

Agency

Location

Home
```

---

Relationships:

```text
Country
  +-- Jurisdiction

Jurisdiction
  +-- Program

Program
  +-- Agency

Agency
  +-- Location

Location
  +-- Home

Home
  +-- Person
```

---

# 14. OOAD-L4 Invariants

## INV-36

```text
Every Jurisdiction belongs
to exactly one Country.
```

---

## INV-37

```text
Every Program belongs
to exactly one Jurisdiction.
```

---

## INV-38

```text
Every Agency belongs
to exactly one Program.
```

---

## INV-39

```text
Every Home belongs
to exactly one Location.
```

---

## INV-40

```text
Rule resolution is deterministic.
```

---

# 15. Database Schema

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

# 16. Rule Scope Schema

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

# 17. Migration Strategy

## Migration-0017

Create:

```text
country

jurisdiction

agency

location

home

rule_scope
```

---

## Migration-0018

Backfill existing Jurisdiction records.

---

Algorithm:

```text
Create Country

Assign existing Jurisdictions

Assign existing Programs
```

---

## Migration-0019

Create default Agency.

Create default Location.

Create default Home.

for existing data.

---

# 18. Historical Preservation

Existing records SHALL remain valid.

---

Migration SHALL NOT:

```text
Rewrite historical plans

Rewrite incidents

Rewrite audits
```

---

Historical data receives:

```text
Default organizational mapping
```

only.

---

# 19. API Contracts

## Country

```http
POST /v1/countries

GET /v1/countries
```

---

## Jurisdiction

```http
POST /v1/jurisdictions

GET /v1/jurisdictions
```

---

## Agency

```http
POST /v1/agencies

GET /v1/agencies
```

---

## Location

```http
POST /v1/locations

GET /v1/locations
```

---

## Home

```http
POST /v1/homes

GET /v1/homes
```

---

## Rule Resolution

```http
POST /v1/rules/resolve
```

---

# 20. Events

## hierarchy.country.created

```yaml
country_id:
```

---

## hierarchy.agency.created

```yaml
agency_id:
```

---

## hierarchy.home.created

```yaml
home_id:
```

---

## rules.resolved

```yaml
rule_scope:
resolved_rule_set:
```

---

# 21. SysML Requirements

## REQ-039

Country Support

```text
The platform shall support
multiple countries.
```

---

## REQ-040

Jurisdiction Support

```text
The platform shall support
multiple jurisdictions.
```

---

## REQ-041

Agency Support

```text
The platform shall support
multiple agencies.
```

---

## REQ-042

Rule Scope Resolution

```text
The platform shall resolve
rules through organizational hierarchy.
```

---

## REQ-043

Deterministic Resolution

```text
Rule resolution shall be deterministic.
```

---

# 22. Acceptance Tests

## TC-HIER-01

Jurisdiction created.

Expected:

```text
Linked to Country.
```

---

## TC-HIER-02

Agency created.

Expected:

```text
Linked to Program.
```

---

## TC-HIER-03

Rule conflict encountered.

Expected:

```text
Most specific scope wins.
```

---

## TC-HIER-04

Existing participant migrated.

Expected:

```text
Historical continuity preserved.
```

---

## TC-HIER-05

Fourth jurisdiction added.

Expected:

```text
No code change required.
```

---

# 23. Rollout Strategy

Phase 1

```text
Country layer
```

---

Phase 2

```text
Agency layer
```

---

Phase 3

```text
Location/Home layer
```

---

Phase 4

```text
Rule resolution upgrade
```

---

Phase 5

```text
Reporting updates
```

---

# 24. Success Criteria

Implementation complete when:

```text
The hierarchy expands from:

Jurisdiction
? Program

to:

Country
? Jurisdiction
? Program
? Agency
? Location
? Home
? Person

without disrupting
existing deployments.
```

---

# 25. Architectural Success Definition

The architecture succeeds when:

```text
New countries require configuration.

New jurisdictions require configuration.

New agencies require configuration.

Rule inheritance remains deterministic.

Historic data remains intact.

The platform scales globally
without changes to core business logic.
```