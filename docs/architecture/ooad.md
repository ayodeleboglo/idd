# Object-Oriented Analysis and Design

> **Status:** design phase, nothing implemented. **Case study:** EIHAB Human Services (NY, NJ, PA) — a scenario, not a customer. **Regulatory claims:** each carries a verification status in [sources.md](sources.md). **Decisions:** [adr/](adr/).

---

## 1. Scope and decisions

### 1.1 Problem statement

An IDD provider must deliver person-centered support and prove it. The proof is spread across plans written by different clinicians, shift checklists, paper or portal incident reports, and billing documentation that must match an authorization. Each artifact is owned by a different role, stored in a different place, and re-entered into a different state system.

The person at the centre experiences the fragmentation as staff who do not know the current plan, or who know it from memory. The agency experiences it as reportable incidents discovered late, claim denials, and survey findings about documentation that does not match what was authorised.

### 1.2 Goal

One system in which a DSP sees, for the person in front of them, what the plans require right now; documents once; triggers the obligations that jurisdiction attaches to what happened; and produces the record that supervisors, care managers, auditors and payers each need.

### 1.3 Scope

**In scope:** person and support-relationship record; plan families (behavioral, medical, nutritional, psychological, staff action plan); plan versioning and approval gates; shift scheduling and activity schedule; DSP task lists and documentation; behavior data collection; incident capture, review and jurisdiction reporting; outcome roll-up; audit trail; jurisdiction rule configuration.

**Out of scope for v1:** medication administration and eMAR beyond a read-only medication list; claims submission and clearinghouse integration; payroll; family portal; e-prescribing. Each is a later phase, and none should be designed around before the first product is used.

### 1.4 Decisions carried from the architecture review

| ID | Decision | Record |
|---|---|---|
| D1 | Rule-based architecture: neutral core plus versioned jurisdiction rule base | [ADR-0001](adr/0001-rule-based-architecture.md) |
| D2 | SysML v2 text as modelling source of truth; XMI is a build product | [ADR-0002](adr/0002-sysml-v2-text-as-source.md) |
| D3 | Jurisdiction and programme as first-class configuration; fourth jurisdiction by configuration only | [ADR-0003](adr/0003-jurisdiction-configuration.md) |
| D4 | Modular monolith, append-only plan versions | [ADR-0004](adr/0004-modular-monolith.md) |
| D5 | Standards baseline: HIPAA Security Rule + NIST SP 800-66, Part 11-style audit trail as benchmark, FHIR-shaped data, CRPD as rights baseline, CQL-style outcomes | [ooad §9](#9-standards-baseline) |
| D6 | Rules prompt, require, notify, escalate. Never decide care | [rules/README.md](../../rules/README.md) |
| D7 | Lovable for GUI prototypes only, synthetic data, no direct database | [ADR-0005](adr/0005-lovable-frontend.md) |
| D8 | Free-tier hosting for synthetic prototypes; PHI only on BAA-covered paid configuration | [ADR-0006](adr/0006-hosting-and-phi-boundary.md) |
| D9 | Tenancy: pooled schema plus row-level security by default, dedicated database on demand; environments always separate | [ADR-0007](adr/0007-tenancy-model.md) |

### 1.5 Value stream (why anyone pays)

Referral → intake and eligibility → plan integration → staffing → daily support and documentation → incident and risk loop → billing and reimbursement → plan review and outcomes.

The value at each stage differs by stakeholder, and the design must serve all of them without asking staff to enter the same fact twice:

| Stage | Individual and family | DSP | Supervisor and clinician | Agency | Regulator and payer |
|---|---|---|---|---|---|
| Intake | Being known, not re-told | Context before first shift | Complete record | Billable authorisation | Eligibility evidence |
| Plan integration | Their goals, in their words | What to do today | One current plan per domain | Defensible plan | Plan meets rule |
| Daily support | Choice and safety | Clarity, few taps | Exceptions only | Notes produced | Documentation exists |
| Incident loop | Safety restored | Fast reporting | Timely review | Notification met | Report within deadline |
| Billing | Service continues | Not their job | Approvals | Paid claims | Documentation matches authorisation |
| Review and outcomes | Progress visible | Plan improves | Trend data | Quality evidence | Outcome evidence |

Billing is where value leaks most reliably: a visit with no matching note, or outside authorised units, produces no payment. The design treats documentation and claim as one flow, not two.

---

## 2. Method

Lightweight, traceable, reviewable:

1. **Actors and use cases** from the case study and DSP artefacts, not from a generic template.
2. **Domain model** in UML class notation (Mermaid here), jurisdiction-neutral.
3. **Rule metamodel**, because the variability is the architecture.
4. **Behaviour models** for the two lifecycles that carry legal weight: incident and plan version.
5. **Components and deployment** sized for a small team.
6. **Traceability** from regulation to requirement to rule to test, maintained as a file, not a spreadsheet in someone's drive.

Deliberately not used: DFD bubble notation (it hides system-actor boundaries that this design depends on), a full ArchiMate repository (no consumer yet), and BPMN for every process (only shift, medication and claim deserve it later).

---

## 3. Actors and use cases

### 3.1 Actors

| Actor | Type | Primary interest | Constraint |
|---|---|---|---|
| DSP | Human | Do the shift, document quickly | Mobile, gloves, poor connectivity, time pressure |
| House or programme supervisor | Human | Review exceptions, staff the shift | Sees many people, needs triage not detail |
| Behaviour specialist | Human | Behaviour plan, data trends | Plan changes must reach the floor fast |
| Nurse | Human | Medical plan, medication list | Licensed judgement; system must not imply care decisions |
| Dietitian | Human | Nutritional plan, texture and allergy constraints | Safety-critical at meal time |
| Psychologist | Human | Psychological plan, restricted notes | Access narrower than other plans |
| QA / compliance | Human | Incident reporting deadlines, CQL outcomes, audits | Accountable to the regulator |
| Care manager / support coordinator | External human | Life plan integration | May not be an agency employee |
| Family or guardian | External human | Assurance, consent | Consent is decision-specific, see §4.3 |
| OPWDD / NJ DDD / PA ODP systems | External system | Incident reports, plan information | Manner and deadline set by regulator |
| Payer / clearinghouse | External system | Claims, remittances | Later phase |
| Pharmacy / physician | External system | Orders | Later phase, read-mostly |
| Surveyor / auditor | External human | Evidence | Read-only, time-bounded access |

The individual served is **not** an actor in v1 by deliberate decision: they are the subject of every record, and their will and preferences are captured through staff and support relationships. A self-service participant portal is a later phase and a different access model.

### 3.2 Context (Level 0)

```mermaid
flowchart LR
    DSP(["DSP"])
    SUP(["Supervisor"])
    CLIN(["Clinicians<br/>behaviour, nurse, dietitian, psych"])
    QA(["QA / Compliance"])
    CM(["Care manager<br/>(external)"])
    FAM(["Family / guardian"])
    REG(["Regulator systems<br/>OPWDD IRMA, NJ, PA"])
    SYS[["IDD Support Platform"]]

    DSP -- "notes, tasks, incidents,<br/>behaviour data" --> SYS
    SYS -- "current plan, task list,<br/>alerts, schedule" --> DSP
    SUP -- "review, approval, assignment" --> SYS
    SYS -- "exceptions, overdue reviews" --> SUP
    CLIN -- "plan versions, orders, assessments" --> SYS
    SYS -- "behaviour trends, due reviews, alerts" --> CLIN
    QA -- "disposition, sign-off" --> SYS
    SYS -- "deadline breaches, outcome reports" --> QA
    CM -- "life plan, authorisation units" --> SYS
    SYS -- "progress, incidents, plan information" --> CM
    FAM -- "consent, preferences" --> SYS
    SYS -- "summaries, notifications" --> FAM
    SYS -- "reportable incidents,<br/>required plan data" --> REG
    REG -- "acknowledgement,<br/>authorisation" --> SYS
```

Note the direction of the regulator flow: the system pushes incident reports out under a deadline and receives authorisation back. That outbound obligation is what makes incident capture a legal process rather than a form.

### 3.3 Primary use cases

| ID | Use case | Actor | Trigger | Success |
|---|---|---|---|---|
| UC-01 | View person context for a shift | DSP | Shift start | Sees allergies, diet texture, current plans, tasks in one screen |
| UC-02 | Complete task checklist | DSP | Task done or refused | Task outcome recorded against plan goal |
| UC-03 | Write shift note | DSP | Shift end | Note attributed to shift, person, author, time |
| UC-04 | Collect behaviour data | DSP | Target behaviour observed | Data point linked to behaviour definition and plan version |
| UC-05 | Report incident | DSP | Incident occurs | Incident created, jurisdiction obligations evaluated immediately |
| UC-06 | Review and classify incident | Supervisor, QA | Incident submitted | Classification, notification done, follow-up assigned |
| UC-07 | Submit reportable incident to regulator | QA | Classification triggers it | Report filed, deadline met, evidence retained |
| UC-08 | Author and version a plan | Clinician | Assessment, review, or incident-driven change | New version created; approval gate applied |
| UC-09 | Approve plan | Approver, committee | Version submitted | Approval recorded with role, date, basis |
| UC-10 | Schedule activities and shifts | Supervisor | Plan change, staffing | Schedule and task lists regenerated from plan goals |
| UC-11 | Track authorisation units | QA, billing later | Plan or authorisation change | Consumption visible before claim |
| UC-12 | Review outcomes | QA, leadership | Period end | CQL-style outcome indicators per person |
| UC-13 | Audit access and changes | Auditor, security | Request, or review | Immutable trail, person-scoped |

Two use cases carry more design weight than the rest: **UC-05/06/07** (incident, because it has a legal clock) and **UC-08/09** (plan versioning, because it has consent and approval gates). Everything else is conventional case management.

### 3.4 Use case: incident capture (UC-05 → UC-07)

1. DSP opens the person, taps Report incident. Offline-capable.
2. System pre-fills person, shift, location, time, reporter, jurisdiction-programme binding. The DSP does not type what the system knows.
3. DSP selects a category from the **jurisdiction's** category list, not a generic one, and records narrative plus witnesses.
4. On submit, the rule base evaluates the incident. Rules may require additional fields before submission, require immediate notification to a named role, set a reporting deadline, or require a follow-up review.
5. If the incident is incomplete but urgent, the system accepts and flags rather than discarding. A safety report must never be blocked by validation.
6. Supervisor reviews, may reclassify. Reclassification re-evaluates rules and may open a notification obligation that was not previously triggered.
7. QA files to the regulator system; the filing is recorded as evidence with who, when, and reference.
8. Deadline monitoring runs continuously. A missed deadline escalates to QA and leadership — it is a system defect, not a staff failure.

---

## 4. Domain model

### 4.1 Class diagram

```mermaid
classDiagram
    direction LR

    class Tenant {
        +UUID id
        +String legalName
        +TenancyMode mode
        +String region
    }
    class Person {
        +UUID id
        +String legalName
        +String preferredName
        +Date dateOfBirth
        +String pronouns
        +String communicationNeeds
    }
    class SupportRelationship {
        +UUID id
        +DecisionArea area
        +String basis
        +Date from
        +Date to
    }
    class JurisdictionBinding {
        +UUID id
        +String jurisdictionCode
        +String programCode
    }
    class Plan {
        +UUID id
        +PlanType type
        +String title
    }
    class PlanVersion {
        +UUID id
        +Int versionNo
        +PlanStatus status
        +Date effectiveFrom
        +String author
        +String contentRef
    }
    class Approval {
        +UUID id
        +ApprovalKind kind
        +String approver
        +Date decidedOn
        +String basis
    }
    class Goal {
        +UUID id
        +String statement
        +String measure
    }
    class TaskDefinition {
        +UUID id
        +String instruction
        +Frequency frequency
        +TimeWindow window
    }
    class Shift {
        +UUID id
        +DateTime start
        +DateTime end
        +String location
    }
    class TaskInstance {
        +UUID id
        +TaskOutcome outcome
        +DateTime completedAt
    }
    class Note {
        +UUID id
        +String body
        +DateTime authoredAt
    }
    class BehaviourDefinition {
        +UUID id
        +String operationalDefinition
        +String severityScale
    }
    class DataPoint {
        +UUID id
        +Int count
        +Int durationMinutes
        +DateTime observedAt
    }
    class Incident {
        +UUID id
        +String categoryCode
        +IncidentStatus status
        +DateTime occurredAt
        +Boolean reportable
    }
    class IncidentReview {
        +UUID id
        +String reviewer
        +String classification
        +DateTime decidedAt
    }
    class RegulatoryFiling {
        +UUID id
        +String targetSystem
        +String reference
        +DateTime filedAt
    }
    class OutcomeIndicator {
        +UUID id
        +String framework
        +String indicator
        +String value
    }
    class Allergy {
        +UUID id
        +String substance
        +String reaction
        +Severity severity
    }
    class DietOrder {
        +UUID id
        +String texture
        +String restrictions
    }
    class ConsentGrant {
        +UUID id
        +ScopeType scopeType
        +String scopeRef
        +GranterKind granterKind
        +Assent assent
        +GrantStatus status
        +Date effectiveFrom
    }
    class Home {
        +UUID id
        +String label
        +String addressRef
    }
    class WorkOrder {
        +UUID id
        +String locationRef
        +String category
        +WorkStatus status
        +Date raisedAt
    }
    class AuditEntry {
        +UUID id
        +String actor
        +String action
        +String recordRef
        +String before
        +String after
        +String reason
        +DateTime at
    }

    Tenant "1" --> "1..*" Person : serves
    Tenant "1" --> "0..*" Home : operates
    Home "1" --> "0..*" WorkOrder : raised for
    Person "1" --> "0..*" ConsentGrant : subject of
    Tenant "1" --> "0..*" AuditEntry : scopes
    Person "1" --> "0..*" SupportRelationship : supported by
    Person "1" --> "1..*" JurisdictionBinding : served under
    Person "1" --> "1..*" Plan : has
    Plan "1" --> "1..*" PlanVersion : versioned as
    PlanVersion "1" --> "0..*" Approval : gated by
    PlanVersion "1" --> "0..*" Goal : contains
    Goal "1" --> "0..*" TaskDefinition : operationalised as
    TaskDefinition "1" --> "0..*" TaskInstance : instantiated as
    Shift "1" --> "0..*" TaskInstance : carries
    Shift "1" --> "0..*" Note : documented by
    Person "1" --> "0..*" Note : about
    Person "1" --> "0..*" Incident : involved in
    BehaviourDefinition "1" --> "0..*" DataPoint : measured by
    DataPoint "*" --> "1" PlanVersion : collected under
    Incident "1" --> "0..*" IncidentReview : reviewed by
    IncidentReview "1" --> "0..*" RegulatoryFiling : filed as
    Person "1" --> "0..*" Allergy : has
    Person "1" --> "0..*" DietOrder : has
    Person "1" --> "1..*" OutcomeIndicator : measured by
```

### 4.2 Why these classes, and what they refuse to do

- **Plan is a container; PlanVersion is the record.** Nothing reads "the plan"; everything reads a version with an effective date, because staff on a shift were following a specific version and a regulator will ask which. See [ADR-0004](adr/0004-modular-monolith.md).
- **TaskDefinition and TaskInstance are separate.** The DSP activity checklist is generated per shift from plan goals, not stored as a static list. That is what makes a plan change reach the floor on the next shift rather than at the next printing.
- **BehaviourDefinition carries an operational definition.** Behaviour data without a definition is anecdote; with it, it is evidence that supports or refutes a plan.
- **Incident does not carry its own jurisdiction logic.** `categoryCode` is resolved against the jurisdiction's category set; reportability is computed by rules, not stored as a hand-set flag alone. `reportable` is a cached evaluation for query speed, recomputed on change.
- **RegulatoryFiling is a first-class record**, not a log line, because "we filed it" is a claim the agency must prove with who, when and reference.
- **Allergy and DietOrder sit on Person, not on a plan**, because they must be visible at meal time regardless of which plan version is current. This is the one place where current-state visibility beats version fidelity, and the exception is deliberate.
- **AuditEntry is append-only** and references the record, actor, before/after and reason. It is not a user-visible "history" feature; it is the evidence layer for [Part 11-style](sources.md) integrity.

### 4.3 Supported decision-making (CRPD Article 12)

A `guardian` string on Person is not sufficient and is actively misleading: legal capacity, decision-making support and consent are different things, and consent is decision-specific. The model therefore has:

- `SupportRelationship` — who supports this person in which decision area (health, finances, residence, relationships), on what basis, from when to when. Supports do not replace the person's decision.
- `Approval.basis` — what the approval rests on: the person's own consent, a supported decision, a guardian's authority, or a committee. Each is recorded, because they are not interchangeable.
- `PlanVersion.consentStatus` — consent is per plan version, not per person once.

This is a design position from CRPD Articles 12 and 19, not a legal conclusion for any jurisdiction. A jurisdiction may require a guardian signature; the system can record that without pretending guardianship is the only model of decision-making.

---

### 4.4 Consent, authority and assent

`Approval.basis` was doing too much work. A guardian's authority is not a single yes, and treating it as one is how a plan gets implemented on a person who never agreed to it. Three layers replace it ([stakeholders.md](stakeholders.md) §3):

- **Relationship** — `SupportRelationship`: who supports this person, in which decision area, on what basis. Not authority.
- **Authority** — `ConsentGrant`: a scoped grant for a specific goal, treatment, support activity, restriction or data sharing. It records the granter kind (self, guardian, committee, court, emergency), the legal basis as text, dates, and evidence.
- **Assent** — recorded on the grant, including `ABSENT` and `REFUSED`. A system that only stores "consented" cannot show that the person disagreed.

`scope_ref` is polymorphic by design: grants attach to goals, treatments and task definitions, which live in different aggregates. The trade-off is that the database cannot enforce the reference with an FK; it is enforced by the service and covered by a test. That is a deliberate exception to the composite-FK rule, and it is the only one in the model.

The software never determines capacity. It records who asserted what, on what basis, with what evidence — and the jurisdiction decides which domains a guardian may decide, as a rule set, not as code.

### 4.5 Tenancy and the agency boundary

The model above has no tenant because the earlier drafts assumed one agency. A product sold to many agencies needs one, and putting it in late is how leaks happen.

- **`Tenant` is the agency**, not the person and not the jurisdiction. One agency operating in NY and NJ is one tenant with two `JurisdictionBinding`s. A person belongs to exactly one tenant; a second agency's involvement is a `SupportRelationship` question, not a second Person.
- **`tenant_id` is on every tenant-owned row**, enforced by PostgreSQL row-level security and by application scoping. Guarding only in the application is a single line of defence against the one bug class that ends the company.
- **Row-level security is what makes pooled tenancy defensible.** Isolation therefore belongs in the schema and a test suite, not in a code review habit.
- **Dedicated databases are a routing decision, not a fork.** A tenant that requires physical separation gets its own database with the same schema; a connection resolver picks it. Nothing in the domain may assume one database.
- **The rule base is not per tenant.** Rules are per jurisdiction and programme; a tenant activates and configures them. If rules were per tenant, every tenant would become a bespoke product and the fourth-jurisdiction test ([ADR-0003](adr/0003-jurisdiction-configuration.md)) would be meaningless.

See [ADR-0007](adr/0007-tenancy-model.md).

---

## 5. Rule base metamodel

### 5.1 Metamodel

```mermaid
classDiagram
    direction TB

    class Jurisdiction {
        +String code
        +String country
        +String regulator
    }
    class Program {
        +String code
        +String serviceType
    }
    class Regulation {
        +String citation
        +String title
        +VerificationStatus status
        +String url
    }
    class Requirement {
        +String id
        +String statement
        +String verificationMethod
    }
    class RuleSet {
        +String id
        +String jurisdictionCode
        +String programCode
        +SemVer version
        +Date effectiveFrom
        +RuleSetStatus status
    }
    class Rule {
        +String id
        +String title
        +RuleStatus status
        +Date effectiveFrom
        +Date effectiveTo
        +Int priority
    }
    class Trigger {
        +EventType event
        +String entity
    }
    class Condition {
        +String expression
        +String description
    }
    class Action {
        +ActionType type
        +String target
        +Duration deadline
    }
    class RuleTest {
        +String id
        +String given
        +String expect
    }

    Jurisdiction "1" --> "0..*" RuleSet : governs
    Program "1" --> "0..*" RuleSet : scopes
    RuleSet "1" --> "1..*" Rule : contains
    Rule "*" --> "1..*" Regulation : cites
    Rule "*" --> "1..*" Requirement : implements
    Rule "1" --> "1" Trigger : fires on
    Rule "1" --> "0..*" Condition : when
    Rule "1" --> "1..*" Action : then
    Rule "1" --> "1..*" RuleTest : proven by
```

Four action types only: `RequireField`, `NotifyParty`, `RequireApproval`, `RaiseAlert`. A rule that cannot be expressed with these is either a workflow (belongs in code) or a clinical decision (belongs to a human). The constraint is the point.

### 5.2 Example rule (illustrative, deadline unverified)

```yaml
ruleset:
  id: NY-INCIDENT
  jurisdiction: US-NY
  program: OPWDD-HABILITATION
  version: 0.1.0
  status: draft
  effectiveFrom: 2026-12-04

rules:
  - id: NY-INC-001
    title: Reportable incident requires QA notification
    status: draft
    requirements: [REQ-004]
    sources:
      - citation: "14 NYCRR Part 624"
        verification: unverified
    trigger: { event: incident.submitted, entity: Incident }
    when:
      expression: "incident.reportable == true"
      description: Incident classified reportable under current category set
    then:
      - type: NotifyParty
        target: role:QA
        channel: in_app
      - type: RaiseAlert
        target: role:QA
        severity: high
        deadline: TBD   # regulatory deadline not confirmed
    tests:
      - id: T1
        given: reportable incident submitted by DSP
        expect: QA notified in app, alert raised
      - id: T2
        given: non-reportable incident submitted
        expect: no QA notification
```

`deadline: TBD` is deliberate and is why the rule is `draft`: it ships disabled. A guessed deadline in a compliance rule is worse than no rule, because it looks authoritative.

### 5.3 Rule governance

- One **regulatory owner per jurisdiction**, named in `rules/README.md`; they approve rule content, not engineers.
- Rules are versioned with effective dates, so an incident is judged by the rules in force on its date, not today's rules.
- A rule with no `Requirement` or no verified `Regulation` fails CI (see `scripts/validate_rules.py`).
- Conflict detection: two rules with the same trigger and overlapping conditions must declare precedence, or CI flags them.

---

## 6. Behaviour models

### 6.1 Incident lifecycle

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Submitted: DSP submits, offline or online
    Draft --> Abandoned: DSP discards
    Submitted --> UnderReview: supervisor opens
    Submitted --> Submitted: rule requires more fields
    UnderReview --> Reclassified: category changed
    Reclassified --> UnderReview
    UnderReview --> Filed: QA files to regulator
    UnderReview --> ClosedNoFiling: reviewed, not reportable
    Filed --> AwaitingFollowUp: regulator acknowledges
    AwaitingFollowUp --> Closed: follow-up complete
    ClosedNoFiling --> Closed
    Closed --> [*]

    note right of Filed
        Deadline monitored continuously.
        Breach escalates to QA and leadership,
        and is treated as a system defect.
    end note
```

The transition that matters most in review: `UnderReview → Reclassified`. Reclassification re-evaluates rules, and may create a notification obligation that did not exist at submission. Systems that treat classification as a one-time form field lose exactly this.

### 6.2 Plan version lifecycle

```mermaid
stateDiagram-v2
    [*] --> DraftVersion
    DraftVersion --> InReview: clinician submits
    InReview --> DraftVersion: changes requested
    InReview --> Approved: approval recorded
    InReview --> Rejected: not approved
    Rejected --> DraftVersion: revised
    Approved --> Superseded: newer version approved
    Approved --> Withdrawn: safety concern, interim withdrawal
    Withdrawn --> Superseded: replacement approved
    Superseded --> [*]
    Approved --> [*]: remains in force

    note right of Approved
        Approved versions are immutable.
        Corrections are new versions or annotations.
        Staff see the version in force on a date.
    end note
```

`Withdrawn` exists because plans are sometimes withdrawn for safety before a replacement is ready — a behaviour plan using a prohibited practice, for example. Without that state, the only options are editing an approved plan (destroys evidence) or leaving it in force (unsafe).

### 6.3 Sequence: incident capture with rule evaluation

```mermaid
sequenceDiagram
    autonumber
    actor DSP
    participant App as Mobile app
    participant API
    participant Rules as Rule engine
    participant DB as PostgreSQL
    participant Notify as Notifications

    DSP->>App: Report incident
    App->>App: Prefill person, shift, time, location
    DSP->>App: Select jurisdiction category, add narrative
    App->>API: POST /incidents
    API->>DB: Persist incident, status Submitted
    API->>Rules: Evaluate incident.submitted
    Rules->>DB: Load rule set for jurisdiction-programme
    Rules-->>API: Required fields, notifications, approvals
    alt Missing required field
        API-->>App: 422 with field list, incident retained
    else Complete
        API->>Notify: Queue notifications
        API->>DB: Write audit entries
        API-->>App: 201 with status and obligations
    end
    App-->>DSP: Confirmation with what happens next
```

The 422 path is a design requirement, not an error case: the incident is already persisted before evaluation, so a validation failure never loses a safety report.

---

## 7. Architecture

This section stops at component and pattern level. Operations, invariants, physical schema, API contracts and the error taxonomy are in [ooad-l4.md](ooad-l4.md); the business processes those components serve are in [enterprise-architecture.md](enterprise-architecture.md#4-l3-process-catalogue).

### 7.1 Components

```mermaid
flowchart TB
    subgraph Clients
        PWA["DSP mobile PWA<br/>offline queue"]
        ADMIN["Admin web app<br/>supervisors, clinicians, QA"]
    end

    subgraph API["Application (modular monolith)"]
        GATE["API gateway<br/>auth, RBAC, person scoping"]
        PEOPLE["People and plans"]
        SCHED["Scheduling and tasks"]
        DOCS["Documentation and notes"]
        INC["Incident management"]
        RULESVC["Rule service"]
        OUT["Outcomes and reporting"]
        AUDIT["Audit service"]
    end

    subgraph Data
        PG[("PostgreSQL")]
        OBJ[("Object storage<br/>documents, scans")]
        RULES[("Rule sets<br/>YAML in Git, loaded per version")]
    end

    subgraph External
        REG["Regulator systems"]
        FHIRX["FHIR API<br/>later"]
        CLAIM["Clearinghouse<br/>later"]
    end

    PWA --> GATE
    ADMIN --> GATE
    GATE --> PEOPLE
    GATE --> SCHED
    GATE --> DOCS
    GATE --> INC
    GATE --> OUT
    INC --> RULESVC
    PEOPLE --> RULESVC
    RULESVC --> RULES
    PEOPLE --> PG
    SCHED --> PG
    DOCS --> PG
    INC --> PG
    OUT --> PG
    DOCS --> OBJ
    INC --> NotifySvc["Notification service"]
    AUDIT --> PG
    INC -.->|assisted filing| REG
    OUT -.->|profiles| FHIRX
    OUT -.->|later| CLAIM
```

### 7.2 Layering and packages

```
core/            Person, Plan, PlanVersion, Goal, Shift, Note, Incident, Audit
                 - no jurisdiction conditionals, enforced in review
rules/           RuleSet loader, evaluator, action handlers
jurisdictions/   Rule sets and form configuration per jurisdiction-programme
api/             Use-case orchestration (UC-01..UC-13), RBAC, person scoping
clients/         PWA (offline queue), admin web
integration/     Regulator filing adapters, FHIR, clearinghouse (later)
```

`core/` must not import from `jurisdictions/`. If it needs to, the jurisdiction logic belongs in a rule.

### 7.3 Design patterns that earn their place

| Pattern | Where | Why |
|---|---|---|
| Aggregate + versioned snapshot | Plan / PlanVersion | Immutable approved record; reconstruct what staff followed |
| Specification | Rule conditions | Conditions are data, testable and reviewable without deploy |
| Strategy | Action handlers (`NotifyParty`, `RequireApproval`…) | New action type is a class, not an `if` |
| Chain of responsibility | Jurisdiction rule sets | Precedence and conflict resolution explicit |
| Outbox | Notifications, regulator filing | Deadline-bearing obligations survive a crash |
| Adapter | Regulator systems, FHIR | Filing mechanics differ per state; obligations do not |
| Repository | All aggregates | Keeps jurisdiction logic out of persistence |

Patterns deliberately not used: microservices ([ADR-0004](adr/0004-modular-monolith.md)), event sourcing as system of record, CQRS (no read-scale problem yet).

### 7.4 Non-functional requirements

| ID | Requirement | Target | Note |
|---|---|---|---|
| NFR-01 | DSP task completion on mobile | Under 90 seconds for a routine note | Adoption is the real risk; slow UI means paper returns |
| NFR-02 | Offline capture | Incident and note capture work with no connectivity | Homes and community outings routinely lack signal |
| NFR-03 | Incident durability | Submitted incident persisted before rule evaluation | A validation error must never lose a report |
| NFR-04 | Auditability | Every create, change, delete attributable with before/after and reason | Part 11-style benchmark, not a claim of certification |
| NFR-05 | Access scoping | Person-scoped care-team access; psychology plan restricted to clinical roles | HIPAA minimum necessary |
| NFR-06 | Deadline monitoring | Continuous; breach escalates without human trigger | Missed notification is a system defect |
| NFR-07 | Plan history | Any historical note answers "which version was in force" | Regulator question, not a nice-to-have |
| NFR-08 | Jurisdiction independence | Fourth jurisdiction added by configuration only | [ADR-0003](adr/0003-jurisdiction-configuration.md) acceptance test |
| NFR-09 | Rule traceability | Every active rule cites requirement and source; CI enforced | See `scripts/validate_rules.py` |
| NFR-10 | Accessibility | WCAG 2.1 AA for both clients | Staff and family users include people with disabilities |

### 7.5 Deployment (design intent)

Single containerised application plus PostgreSQL and object storage, one environment per stage, HIPAA-eligible host under a signed BAA before any PHI exists. No PHI in development or CI environments; synthetic fixtures only.

Tenancy is pooled with row-level security by default and a dedicated database for tenants that require one ([ADR-0007](adr/0007-tenancy-model.md)); environments (development, staging, production) are separate projects and separate databases, which is a different axis from tenancy and is routinely confused with it. Service selection, cost model and staged roll-out are specified in [cloud-services.md](cloud-services.md).

---

## 8. Traceability

Sample rows; the full matrix is [../compliance/regulatory-matrix.md](../compliance/regulatory-matrix.md) and the requirements model is [../../model/sysml/idd-platform.sysml](../../model/sysml/idd-platform.sysml).

| Regulation / standard | Requirement | Design element | Rule | Test |
|---|---|---|---|---|
| HIPAA Security Rule (access control) | REQ-005 | RBAC + person scoping in `api/` | — | Access tests per role |
| HIPAA Security Rule (audit controls) | REQ-006 | `AuditEntry`, append-only | — | Audit completeness test |
| 14 NYCRR Part 624 (incident reporting) | REQ-004 | Incident lifecycle, RegulatoryFiling | NY-INC-001 | T1, T2 |
| Part 636 (person-centred planning) | REQ-003 | Plan families, PlanVersion, Approval | Plan approval rules | Version gate tests |
| HCBS Settings Rule (rights, choice) | REQ-002 | Goal, PlanVersion.consentStatus, SupportRelationship | Rights modification rule (planned) | Consent capture test |
| CRPD Articles 12 and 19 | REQ-002 | SupportRelationship, Approval.basis | — | Design review |
| Part 11-style integrity (benchmark) | REQ-006 | Immutable approved versions, before/after audit | — | Tamper test |
| CQL / quality-of-life outcomes | REQ-007 | OutcomeIndicator | — | Outcome roll-up test |
| FHIR alignment | REQ-008 | Core entity shapes mapped to FHIR resources | — | Mapping review |

---

## 9. Standards baseline

| Area | Standard | How it is used here | Status |
|---|---|---|---|
| Privacy and security | HIPAA Security Rule; NIST SP 800-66 Rev. 2 | Baseline for controls | Source verified at the level of the rule; agency applicability is a legal question |
| Record integrity | 21 CFR Part 11 principles | Benchmark for audit trail and versioning | Not claimed as compliance; Part 11 governs FDA-regulated records, not this product |
| Interoperability | HL7 FHIR | Shape of the data model; CarePlan, Observation, Condition, AllergyIntolerance, MedicationRequest | Design target |
| Rights | UN CRPD Articles 12, 19 | Supported decision-making and community living in the model | Verified source |
| Quality | CQL Personal Outcome Measures; Schalock and Verdugo domains | Outcome layer | Framework described; indicator mapping not built |
| Programme rules | OPWDD Parts 624, 625, 636; NJ and PA equivalents | Rule sets per jurisdiction | NY partially sourced; NJ and PA not researched |
| Medicaid | HCBS Settings Rule (42 CFR 441) | Rights and choice documentation | Source identified |
| Application security | OWASP ASVS | Review checklist | Suggested, not yet applied |
| Accessibility | WCAG 2.1 AA | Both clients | NFR-10 |

Full sources and verification status: [sources.md](sources.md). Nothing in this document is legal advice, and none of it substitutes for the agency's compliance team reviewing the rule set before activation.

---

## 10. Open items

| ID | Item | Owner | Blocking? |
|---|---|---|---|
| O-01 | NJ and PA regulatory research; no rule set can be written without it | Design author | Yes, for those jurisdictions |
| O-02 | Confirm actual incident notification deadline rather than `TBD` | Compliance | Yes, NY-INC-001 stays disabled |
| O-03 | Confirm whether EIHAB operates residential settings (affects scope of case study) | Design author | No |
| O-04 | Verify SysML v2 file imports in a conformant tool | Engineering | No |
| O-05 | Decide regulator filing approach: assisted entry vs API, per state | Engineering + compliance | Yes, before UC-07 build |
| O-06 | FHIR profile mapping for core entities | Engineering | No |
| O-07 | Confirm decision to exclude participant-facing portal from v1 | Product Owner | No |
| O-08 | Rule conflict/precedence model when one person is under two jurisdictions | Engineering | No |
| O-09 | Licensing: repository is public and currently unlicensed | Owner | Yes, before outside reuse |
| O-10 | NJ Level B clock contradiction (S32 versus S33) blocks NJ-INC rules | Compliance | Yes, for NJ |
| O-11 | No documented NJ or NY filing API; assisted filing assumed until confirmed | Engineering + compliance | Yes, before UC-07 build |
| O-12 | Confirm BAA-eligible Google services and real production cost (H-01, H-04) | Owner | Yes, before any PHI |
| O-13 | Confirm no PHI reaches Lovable previews or free-tier services (H-02, H-03) | Owner | Yes, before any demo with realistic data |
| O-14 | Tenancy implementation items T-01 to T-04 (tenant claim, RLS test suite, silo rule pinning, agency requirement check) | Engineering | Yes, before the first agency tenant |

---

## 11. Next steps

1. Complete NJ and PA regulatory research; populate `rules/NJ/` and `rules/PA/`.
2. Resolve O-02 with the compliance team; convert `NY-INC-001` from `draft` to `active`.
3. Build the FHIR mapping document.
4. Prototype the shift-context screen (UC-01) with synthetic data and test it with two DSPs before designing anything else.
5. Demonstrate a fourth jurisdiction added by configuration only — the acceptance test for the global claim.
