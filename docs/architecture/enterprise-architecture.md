# Enterprise Architecture: L1 to L4

> **Status:** design-phase. Levels are labelled explicitly so that "we covered the architecture" is a checkable claim rather than a feeling.
>
> **Assumption stated up front:** L1-L4 here mean decomposition depth — L1 ecosystem, L2 capability and value stream, L3 process, L4 task with data, rules and controls. A reviewer using C4 (context, container, component, code) will find L1/L2 in this file, L3/L4 software in [ooad.md](ooad.md) and [ooad-l4.md](ooad-l4.md). The numbering is ours; the depth is what was asked for.

## 0. The ladder, and where it stops

| Level | Question answered | Artifact | Coverage |
|---|---|---|---|
| **L1** | Who exchanges what with whom, and what binds them? | this file §1, [ooad §3.2](ooad.md#32-context-level-0) | Complete |
| **L2** | What must the enterprise be able to do, and in what order does value accumulate? | this file §2-§3, [VDML](../../model/vdml/idd-value-model.xml) | Complete |
| **L3** | Which processes realise those capabilities, with what triggers, clocks and handoffs? | this file §4 | All twelve processes |
| **L4** | At task level, who does what, in which system, writing which field, under which rule, with which control when it fails? | this file §5, [ooad-l4.md](ooad-l4.md) | Five critical processes; the rest at L3 |
| **L5** | Screen-level interaction design, keystroke counts, copy | not here | Deliberately out of scope until a DSP walkthrough |

L5 is not laziness. A wireframe built before the task model is a guess about what a DSP does at 23:50 with one hand, and the walkthrough in [vv-plan.md](../quality/vv-plan.md) is how that guess gets tested.

## 1. L1 — Ecosystem and obligations

The agency sits inside a set of exchanges that exist whether or not software does. Each exchange has an obligation attached, and the obligation is what the product must not drop.

| # | From → To | Exchanged | Obligation that binds it | Failure if dropped |
|---|---|---|---|---|
| E-01 | Funder/state → Agency | Referral, authorisation, rate | Eligibility and authorised service units | Service delivered but unbillable, or billed without authorisation |
| E-02 | Agency → Regulator | Incident report, mortality report, plan records | Reportable incidents within the jurisdiction's clock; records on request | Enforcement action; in NJ, a licensure consequence |
| E-03 | Agency → Person served | Support as agreed in the plan | Informed consent, least restrictive support, CRPD rights | Rights violation that documentation cannot cure |
| E-04 | Person/family → Agency | Consent, preferences, concerns | Support relationships and decision-making basis | Plan written about someone rather than with them |
| E-05 | Clinician → DSP | Behaviour, medical, nutrition, psychology plans | Plans current and reach the floor on the next shift | Staff follow a superseded plan |
| E-06 | DSP → Agency | Notes, task completion, incidents, time | Contemporaneous, attributable documentation | Unbillable service and an unauditable shift |
| E-07 | Agency → Payer/clearinghouse | Claims, service data | Service authorisation, EVV elements where applicable | Revenue leakage |
| E-08 | Regulator → Agency | Survey findings, corrective action | Remediation evidence | Repeat findings |
| E-09 | Agency → Staff | Schedule, training, supervision | Competency before task assignment | Unqualified staff performing restricted tasks |
| E-10 | Vendor/cloud → Agency | Hosting, identity, notifications | BAA where PHI is involved ([ADR-0006](adr/0006-hosting-and-phi-boundary.md)) | Unlawful disclosure |

Two observations that shape the design: the agency is a **reporting node**, not the owner of the person's data (E-03, E-04), and it is a **claimant**, not the source of the money (E-01, E-07). Both mean the product's job is faithful representation and timely evidence, not authority.

## 2. L2 — Capability map

A capability is something the agency must be able to do repeatedly, independent of who does it or which system supports it. The mapping to modules prevents two capabilities quietly becoming one screen.

| Capability | Why it matters | Realised by process | Module |
|---|---|---|---|
| C-01 Intake and eligibility | Wrong intake wastes months and misprices the service | P-01 | people |
| C-02 Person-centred planning | The plan is the legal instrument and the work order | P-02 | people |
| C-03 Plan version control | Staff must follow the version in force, not the latest draft | P-02 | people |
| C-04 Consent and decision support | Capacity, support and consent are different things | P-02, P-08 | people |
| C-05 Scheduling and coverage | An uncovered shift is a safeguarding risk | P-03 | scheduling |
| C-06 Task generation from plans | The checklist must follow the plan, not last month's printout | P-03 | scheduling |
| C-07 Shift documentation | Evidence that support happened, in minutes | P-04 | documentation |
| C-08 Health and nutrition safety | Allergy and texture errors can kill | P-04 | documentation |
| C-09 Behaviour data capture | A plan without data is an opinion | P-04, P-09 | documentation |
| C-10 Incident management | Legal clock, and the thing regulators examine | P-05, P-06 | incidents |
| C-11 Notification fan-out | Two-hour notice is a person's rights, not a ticket | P-06 | incidents |
| C-12 Regulatory filing evidence | "We filed it" must be provable | P-06 | incidents |
| C-13 Outcome review | Justifies the plan and the contract | P-09 | outcomes |
| C-14 Billing and authorisation | The agency cannot deliver what it cannot bill | P-07 | billing (later) |
| C-15 Workforce competency | Restricted tasks require demonstrated competence | P-08 | people |
| C-16 Jurisdiction configuration | A fourth state must not mean a fork | all | rules + jurisdictions |
| C-17 Audit and evidence | Every claim above depends on it | all | audit |
| C-18 Tenancy and access | One agency's data is not another's | all | core |
| C-19 Family and guardian engagement | Consent is scoped, and involvement is not authority | P-16 | people |
| C-20 Consent scope management | A guardian may decide this goal, not that one | P-16 | people + rules |
| C-21 Facility and environment safety | A home is a place incidents happen, and maintenance staff enter it | P-13 | facilities |
| C-22 Housekeeping and household routines | Cleaning is a household task, not a clinical one | P-14 | facilities |
| C-23 Nursing and medical coordination | Allergies, diet orders, appointments and orders — not a MAR | P-15 | clinical |
| C-24 Transport and community access | Transport is a service, a cost and a risk | P-18 | scheduling |
| C-25 Grievance and rights | A rights framework without a complaint route is rhetoric | P-17 | rights |
| C-26 External provider coordination | Pharmacy, primary care and labs, without becoming an EHR | P-15 | integration |

Capability gaps are visible: there is no capability for transport, for family communication, or for self-directed services. Those are non-goals stated in [ooad §1.3](ooad.md#13-scope), not oversights.

## 3. L2 — Value stream, with stage economics

The value stream from [ooad §1.5](ooad.md#15-value-stream-why-anyone-pays), now with entry and exit conditions rather than stage names.

| Stage | Entry condition | Exit condition | Cycle time that matters | Who pays for delay |
|---|---|---|---|---|
| Referral and intake | Referral received with authorisation | Person record, service authorisation, initial risk screen | Days to weeks | Agency (idle capacity), person (no service) |
| Plan integration | Assessments and clinician input available | Signed, versioned plan with goals and tasks | Weeks | Person (support starts late) |
| Staffing | Plan tasks known, competencies known | Shifts filled with competent staff | Days, continuous | Agency (overtime), person (unfamiliar staff) |
| Daily support and documentation | Shift starts | Tasks complete, notes filed, exceptions raised | Minutes per task | Agency (unbillable), regulator (no evidence) |
| Incident and risk loop | Incident occurs or is witnessed | Filed, notified, reviewed, corrective action | **Hours** — the only stage with a statutory clock | Person (safety), agency (licensure) |
| Billing | Service documented and authorised | Claim submitted and accepted | Days to weeks | Agency (cash flow) |
| Plan review and outcomes | Review date or trigger event | New version, or documented decision not to change | Quarterly to annual | Person (stale plan), agency (survey finding) |

The incident stage is the only one where the unit of time is hours, and that is the whole architectural argument for a rule engine: seven stages can tolerate a nightly batch, one cannot.

## 4. L3 — Process catalogue

Twelve processes. Each has an owner role, a trigger, a clock, and the rules it touches. "Clock" means a real obligation; where the obligation is unresolved in this project, it says so.

| ID | Process | Owner | Trigger | Clock | Rules / REQ |
|---|---|---|---|---|---|
| P-01 | Referral and intake | Intake coordinator | Referral received | Authorisation before first billed service | REQ-001, REQ-005 |
| P-02 | Plan authoring and approval | Clinician + coordinator | Assessment complete, or review date | Plan in force before support starts | REQ-002, REQ-003 |
| P-03 | Schedule build and shift assignment | Supervisor | Approved plan version | Next shift after plan change | REQ-003, REQ-005 |
| P-04 | Shift execution and documentation | DSP | Shift start | Contemporaneous; note before shift end | REQ-001, REQ-008 |
| P-05 | Incident capture | Any staff member | Incident occurs or is witnessed | Immediate; capture cannot wait for review | REQ-004, REQ-010 |
| P-06 | Incident classification, notification, filing | Supervisor + compliance | Incident submitted | **Statutory, jurisdiction-specific, partly `TBD`** | REQ-010, REQ-011, REQ-012 |
| P-07 | Service authorisation and billing | Billing | Service documented | Claim cycle | REQ-007 (partial) |
| P-08 | Competency and supervision | HR + supervisor | Hire, annual, incident | Before task assignment | REQ-005 |
| P-09 | Outcome and plan review | Clinician + coordinator | Review date, incident trend, goal met | Quarterly / annual | REQ-007 |
| P-10 | Regulatory response | Compliance | Survey, request, complaint | Regulator's clock | REQ-006, REQ-012 |
| P-11 | Jurisdiction change (new state) | Product + compliance | New state contract | Before first service there | REQ-009 |
| P-12 | Tenant onboarding | Operations | New agency signs | Before first record | REQ-005, ADR-0007 |
| P-13 | Facility work order and safety check | Facilities | Reported fault, scheduled check | Safety-critical immediate; routine weekly | C-21 |
| P-14 | Household routine and cleaning | Housekeeping | Schedule | Per household routine | C-22 |
| P-15 | Medical coordination | Medical coordinator + nurse | New order, appointment, result | Before the appointment; orders current | REQ-008, C-23 |
| P-16 | Consent and family engagement | Coordinator + guardian | Plan draft, treatment proposal, request | Before implementation | REQ-002, C-19, C-20 |
| P-17 | Grievance and complaint | QA + rights officer | Complaint received | Acknowledge within days; investigate within weeks | C-25 |
| P-18 | Transport and community access | Scheduler + driver | Plan activity requiring transport | Before the trip | C-24, EVV unconfirmed |

P-11 and P-12 are the two processes most products forget to model, and they are the two that decide whether this is a product or a bespoke build.

## 5. L4 — Task detail for five critical processes

Each row is a task a person performs or the system performs on their behalf. The columns are the point: who, in which system, writing which data, under which rule, and what catches it when it fails.

### 5.1 P-05 Incident capture (the highest-risk process)

| # | Actor | Task | System | Data written | Rule / REQ | If it fails |
|---|---|---|---|---|---|---|
| 1 | Any staff | Notice the event; make the person safe | none | — | — | Harm continues; this step is deliberately outside software |
| 2 | Staff | Call 911 where required | phone | — | NJ Danielle's Law duty (S30-S44) | Legal failure before any record exists |
| 3 | Staff | Open incident capture | PWA (offline capable) | local draft, device timestamp | REQ-004 E-1 | Capture delayed until connectivity |
| 4 | Staff | Select person, shift, time, location | PWA | person_id, shift_id, occurred_at, location | REQ-001 | Wrong person attached; mitigated by shift-scoped picker |
| 5 | Staff | Choose jurisdiction category | PWA | category_code | REQ-010 L-1 | Wrong category drives wrong clock |
| 6 | Staff | Write narrative in own words | PWA | narrative (PHI) | REQ-004 E-2 | A taxonomy-only form produces unusable evidence |
| 7 | Staff | Add injury, restraint, law-enforcement, medication flags | PWA | structured flags | REQ-010 L-2 | Missed escalation trigger |
| 8 | System | Persist before evaluating | API → DB | incident row, status `Submitted` | REQ-004 E-1 | A validation error loses a safety report — the failure this design exists to prevent |
| 9 | System | Evaluate level and obligations | rules | level, obligation set, cached `reportable` | REQ-010, REQ-011 | Silent miss of a statutory clock |
| 10 | System | Queue notifications by deadline | Cloud Tasks | notification tasks with due_at | REQ-011 N-1..N-5 | Late guardian notice |
| 11 | System | Prompt for missing fields without blocking | API → PWA | missing-field list | REQ-004 E-3 | Either blocks capture or permits an incomplete filing |
| 12 | Supervisor | Review, reclassify with reason | admin | review, classification, rationale | REQ-010 L-3 | Silent downgrade of a reportable incident |
| 13 | System | Escalate overdue obligations | scheduler | escalation events | REQ-004 E-7 | Deadline passes unnoticed |
| 14 | Compliance | File, record reference | admin + regulator portal | filing row, reference, filed_at | REQ-012 F-1..F-5 | "We filed it" without proof |

Step 8 before step 9 is not an implementation detail; it is the difference between a system that records incidents and one that loses them when a field is wrong.

### 5.2 P-02 Plan authoring and approval

| # | Actor | Task | System | Data written | Rule / REQ | If it fails |
|---|---|---|---|---|---|---|
| 1 | Coordinator | Open review or new plan | admin | plan shell | REQ-003 | Duplicate plan for one need |
| 2 | Clinician | Write goals with measures | admin | goal, measure, baseline | REQ-007 | Unmeasurable goal |
| 3 | Clinician | Define tasks and frequency | admin | task_definition | REQ-003 | Shift checklist cannot be generated |
| 4 | Coordinator | Record consent basis | admin | approval, basis, decision area | REQ-002 | Plan implemented without valid consent |
| 5 | Approver | Approve and set effective date | admin | approval, version status | REQ-003 | Version in force ambiguous |
| 6 | System | Freeze version, supersede prior | DB | immutable version snapshot | REQ-003, ADR-0004 | Retroactive edit destroys the record of what staff followed |
| 7 | System | Project tasks into future shifts | scheduling | task_instance | REQ-003 | Old checklist persists |
| 8 | Supervisor | Confirm staff competency for restricted tasks | admin | assignment constraints | REQ-005 | Unqualified staff assigned |

### 5.3 P-04 Shift execution and documentation

| # | Actor | Task | System | Data written | Rule / REQ | If it fails |
|---|---|---|---|---|---|---|
| 1 | DSP | Start shift, see person context | PWA | shift acknowledgement | REQ-001 | Staff work from memory |
| 2 | DSP | See allergy and diet orders before food | PWA | read event (audited) | REQ-008 | Allergen exposure |
| 3 | DSP | Complete tasks, record exceptions | PWA | task_instance outcome | REQ-003 | Unbillable, unevidenced service |
| 4 | DSP | Record behaviour data against definition | PWA | data_point | REQ-007 | Anecdote replaces evidence |
| 5 | DSP | Write note | PWA | note | REQ-004 | Documentation debt at shift end |
| 6 | System | Flag incomplete tasks before shift close | PWA | exception list | REQ-003 | Silent gaps discovered at audit |
| 7 | DSP | End shift, sync queue | PWA → API | synced records, idempotency keys | REQ-004 | Duplicate or lost records on reconnect |

### 5.4 P-06 Incident classification, notification and filing

| # | Actor | Task | System | Data written | Rule / REQ | If it fails |
|---|---|---|---|---|---|---|
| 1 | Supervisor | Review within the jurisdiction's review clock | admin | review started_at | REQ-010 | Clock runs unowned |
| 2 | Supervisor | Confirm or change level, with reason | admin | level, rationale | REQ-010 | Unexplained downgrade |
| 3 | System | Compute notification obligations | rules | obligations with due_at | REQ-011 | Missed guardian or hotline notice |
| 4 | Staff | Notify guardian by phone within the required window | phone + admin | notification record, who, when, method | REQ-011 N-2 | Rights breach; unprovable either way |
| 5 | Compliance | Submit to the state channel | admin + portal | filing attempt, channel, reference | REQ-012 | Late or absent filing |
| 6 | Compliance | Record rejection and re-file | admin | filing status history | REQ-012 F-4 | Silent failed submission |
| 7 | System | Reconcile overdue obligations nightly | scheduler | escalations | REQ-004 E-7 | Deadline drift |

### 5.5 P-01 Referral and intake

| # | Actor | Task | System | Data written | Rule / REQ | If it fails |
|---|---|---|---|---|---|---|
| 1 | Coordinator | Register referral and source | admin | referral, source, received_at | REQ-001 | Untracked referral, silent waitlist |
| 2 | Coordinator | Verify authorisation and units | admin | authorisation, service codes | REQ-007 | Unbillable service |
| 3 | Coordinator | Create person record with minimum data | admin | person, identifiers | REQ-001 | Over-collection before consent |
| 4 | Coordinator | Bind jurisdiction and programme | admin | jurisdiction_binding | REQ-009 | Wrong rules from day one |
| 5 | Clinician | Initial risk screen | admin | risk flags, allergies | REQ-008 | Safety data arrives after first shift |
| 6 | System | Open intake tasks with owners and due dates | scheduling | task_instance | REQ-003 | Intake stalls with no visible owner |

## 5.6 The stakeholder gap this analysis found

The L1-L4 models above were person-and-clinician shaped. Running a full stakeholder register ([stakeholders.md](stakeholders.md)) exposed four roles with no home in the model: **facilities/maintenance**, **housekeeping**, **nursing and medical coordination**, and **family members who are not guardians**. The first three are operational roles an agency employs today; the fourth is the difference between "consent exists" and "she agreed to this goal but not that one".

The consequence is scoped deliberately rather than absorbed: facilities gets a minimal `Home`/`WorkOrder` model with no access to care records, housekeeping and transport are named and deferred, and the medication administration record stays explicitly out of v1. What changes now is consent: `ConsentGrant` replaces the assumption that a guardian's yes is a single flag.

## 6. Where the software levels continue

- **L3/L4 software**: [ooad-l4.md](ooad-l4.md) — invariants, operations, physical schema, API contracts, error taxonomy.
- **L2 value logic**: [VDML](../../model/vdml/idd-value-model.xml) — roles, activities, capabilities and measures, now with activity-level detail rather than stage names.
- **L1 context and use cases**: [ooad §3](ooad.md#3-actors-and-use-cases).

## 7. What this level of detail exposes

Three findings that were invisible at L2:

1. **P-06 has no owner at the clock granularity the law uses.** The supervisor owns review; compliance owns filing; nobody owns "the two-hour guardian call happened". REQ-011 assigns it to a notification task with a due time, which is the only way an obligation that short survives a shift change.
2. **P-02 step 4 (consent basis) sits before step 5 (approval), but neither is enforced by the database today.** It is enforced by application logic and an approval record; that is a soft control, and [ooad-l4.md](ooad-l4.md) tightens it.
3. **P-12 tenant onboarding is a process, not a database row.** Without it, the first agency's onboarding becomes a script someone runs by hand, and the second becomes an outage.

## 8. Open items

| ID | Item |
|---|---|
| EA-01 | P-07 billing is L3 only; EVV applicability and claim formats unconfirmed, so task detail would be fiction |
| EA-02 | P-10 regulatory response depends on state-specific survey processes not yet researched (PA is unresearched) |
| EA-03 | P-12 needs a runbook before the second agency, not before the first |
| EA-04 | Stage economics in §3 are qualitative; no cycle-time baseline exists from the case-study agency |
