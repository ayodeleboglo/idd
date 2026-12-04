# Stakeholder Register and Gap Analysis

> **Status:** analysis. Written because the earlier models were person-centric and clinical, and an agency is also a building, a roster, a kitchen, a van and a family argument.
>
> **Test for inclusion:** a stakeholder counts if it does at least one of three things — gives something the agency needs, receives something the agency must deliver, or can block the agency (legally or practically). A role that only "has an interest" is a reader, not a stakeholder.

## 1. Register

Scope column: **v1** designed now, **named** acknowledged and explicitly not built, **out** with a reason.

### 1.1 The person and their people

| # | Stakeholder | Gives | Needs | In the model today | Gap |
|---|---|---|---|---|---|
| S-01 | Person served | Consent, preferences, correction, refusal | Support as agreed; choice; access to their own record | `Person`, `SupportRelationship`, `PlanVersion.consentStatus` | No participant-facing view (O-07); assent not distinguished from consent |
| S-02 | Family member (not guardian) | Information, presence, concern, sometimes transport | To know what is happening; to be heard; not to be bypassed | **Missing** — `SupportRelationship` covers decision support, not involvement | No family role distinct from guardian; no notification preference |
| S-03 | Legal guardian / committee | Consent where legally theirs | Evidence of what they consented to, and when | `Approval.basis` only | No scoped authority: guardianship is treated as a single yes/no |
| S-04 | Self-advocate / peer mentor | Advocacy, lived experience | Access that does not require staff mediation | Missing | Named only |
| S-05 | Interpreter / communication partner | Language and communication access | Materials in the person's mode | `communicationNeeds` is a free-text field | No language access process; WCAG does not cover plain language |

### 1.2 Direct support and the house

| # | Stakeholder | Gives | Needs | In the model today | Gap |
|---|---|---|---|---|---|
| S-06 | DSP | Support, documentation, incident reports | Clarity at shift start; documentation in minutes | Central to everything | Well covered |
| S-07 | Lead DSP / shift lead | Coordination, coaching, first escalation | See exceptions, not all detail | Implied in `Shift` | No distinct permissions or escalation duty |
| S-08 | House manager | Building-level oversight, rota, safety | Home-level view across people, without clinical detail | Missing | A home is not a tenant and not a person: no `Home` entity |
| S-09 | **Facilities / maintenance** | Repairs, safety checks, vehicle servicing, fire systems | Work orders tied to a location; access windows | **Missing entirely** | No work order, no location entity, no non-clinical role. Maintenance staff currently have no permission model at all |
| S-10 | **Housekeeping / environmental services** | Cleaning, laundry, infection control routines | Checklists per home, not per diagnosis | Missing entirely | Cleaning is a household routine; it will be mistaken for a clinical task if forced into `TaskDefinition` |
| S-11 | Transport / driver | Transport to day programme, appointments | Route, pickup times, mobility needs | Missing | Transport is where EVV and safety data often collide |
| S-12 | On-call supervisor (nights, weekends) | Decisions outside office hours | One screen: who is at risk, what is overdue | Implicit | No on-call view; incident clocks do not care about office hours |

### 1.3 Clinical and specialist

| # | Stakeholder | Gives | Needs | In the model today | Gap |
|---|---|---|---|---|---|
| S-13 | **Nurse (RN)** | Assessment, medication oversight, wound care, seizure protocol, delegation to unlicensed staff | A medication administration record, orders, vitals, delegation records | Allergy and `DietOrder` read-only | **Largest gap.** v1 deliberately excluded the MAR; if nurses are employed, "read-only allergy" is not a nursing system. The exclusion is defensible only if stated, which it now is |
| S-14 | **LPN / medical assistant** | Medication administration, treatments under delegation | Task-level instructions and a record of administration | Missing | Delegation is state-specific and unverified; the software must record who delegated what, not infer it |
| S-15 | **Medical coordinator** | Appointment scheduling, order tracking, records requests | One place for orders, appointments and follow-ups | Missing | Not a clinical role but owns the paperwork that fails inspections |
| S-16 | Behaviour clinician / BCBA / psychologist | Behaviour plans, operational definitions, supervision | Data against definitions; plan fidelity | `BehaviourDefinition`, `DataPoint` | Strong; no supervision-session record |
| S-17 | Dietitian | Texture, restrictions, nutrition plans | Orders visible at meal time, not in a folder | `DietOrder` | Good; no swallowing/dysphagia flag distinct from texture |
| S-18 | Social worker / counsellor | Psychosocial support, benefits, family work | Case notes separate from clinical record | Missing | Named |
| S-19 | Pharmacy (external) | Medication supply, interaction checks | Accurate orders and allergies | Allergy only | No order record to send |
| S-20 | Primary care and specialists (external) | Diagnoses, orders, referrals | Requests that arrive before an appointment | Missing | Named; FHIR later (O-06) |

### 1.4 Agency operations

| # | Stakeholder | Gives | Needs | In the model today | Gap |
|---|---|---|---|---|---|
| S-21 | Scheduler / staffing coordinator | Rota, coverage, agency staff | Demand from plans; competency constraints | `Shift`, `TaskDefinition` | No coverage-gap view |
| S-22 | HR / training coordinator | Competency, supervision, background checks | Assignment blocks when training lapses | `REQ-005` scoped access only | Competency is asserted, not modelled as a record |
| S-23 | Billing / revenue cycle | Claims, authorisations, denials | Documentation that matches units | `OutcomeIndicator`, later phase | No claim entity; P-07 is L3 only |
| S-24 | QA / compliance / incident management | Review, filing, corrective action | Deadlines, evidence, trends | `Incident`, `IncidentReview`, `RegulatoryFiling` | Strong; corrective-action tracking missing |
| S-25 | Executive director / owner | Contract, budget, risk appetite | Cost per person, incident exposure, audit readiness | Missing | No management view; potentially fine for v1 |
| S-26 | IT / security administrator | Accounts, devices, access reviews | Joiner/mover/leaver, access recertification | `AuditEntry` | No access review process |

### 1.5 External authorities and counterparties

| # | Stakeholder | Gives | Needs | Gap |
|---|---|---|---|---|
| S-27 | State DDD / regulator | Licence, oversight | Timely reports in the required form | Modelled (`REQ-012`) |
| S-28 | MCO / Medicaid payer | Authorisation, payment | Evidence service matched authorisation | Partially; EVV unconfirmed |
| S-29 | Care manager / support coordinator | Service coordination | Plan information without chasing | Named (R-CM) |
| S-30 | Landlord / housing provider | The home itself | Repairs, safety compliance, notice | **Missing** — links to S-09 |
| S-31 | Fire marshal / sanitarian / building inspector | Inspection | Evidence of checks, corrective action | Missing |
| S-32 | Law enforcement | Response, reports | Incident facts, quickly | Named (Danielle's Law duty) |
| S-33 | Coroner / medical examiner | Mortality determination | Immediate notification, records | Named (NJ DT101, S39) |
| S-34 | Adult/child protective services | Investigation | Reports and cooperation | Not modelled |
| S-35 | Accreditation / advocacy bodies (e.g. CQL) | Quality framework | Outcome evidence | `OutcomeIndicator` |
| S-36 | Cloud and notification vendors | Infrastructure | BAA, minimum data | Modelled (ADR-0006) |

## 2. Gaps that matter, ranked

Not every gap deserves code. These are ranked by whether the omission makes a current claim false.

| Rank | Gap | Why it matters now | Recommendation |
|---|---|---|---|
| 1 | **Nursing / medication administration (S-13, S-14)** | If an agency employs nurses, the product's "clinical record" claim is thin. A read-only allergy field is a safety feature, not a nursing system | Keep the MAR out of v1 explicitly, and rename the capability from "medication record" to "allergy and diet safety". Do not imply nursing coverage |
| 2 | **Family authority is not modelled (S-02, S-03)** | `Approval.basis` records a basis but not a scope. Families grant permission for specific goals and treatments, not blanket authority, and a guardian's authority is domain-specific | Add `ConsentGrant` with scope (see §3) |
| 3 | **Facilities and housekeeping (S-09, S-10, S-30)** | A home is a physical place where incidents happen, and maintenance staff enter it. They need work orders, not care records — and the current model has nowhere to put a leaking ceiling | Add `Home`/`Location` and `WorkOrder`; give facilities a role with no access to person records |
| 4 | **Transport (S-11)** | Transport is a service, a cost and a risk, and often the only EVV-covered activity | Named, phase 2 |
| 5 | **Medical coordination (S-15)** | Appointments and orders are the paperwork that fails inspections, and they are not clinical data | Named, phase 2; do not build an EHR |
| 6 | **Grievance and rights (S-01, S-04)** | CRPD commitments without a complaint route are rhetoric | Add `Grievance` as a process (P-17), phase 2 |
| 7 | **Language and communication access (S-05)** | A free-text field is not access | Named; affects UI and notice templates |
| 8 | **Competency as a record (S-22)** | REQ-005 asserts scoping, not competence; assignment blocks are a claim the product makes | Model `Competency` before claiming assignment safety |
| 9 | **Corrective action (S-24, S-31)** | Reviews produce findings with no owner or due date | Add to incident review, phase 2 |
| 10 | **On-call view (S-12)** | Statutory clocks run at 02:00 | Add a supervisor view before pilot, cheap |

## 3. Consent, authority and assent — the model that was missing

Three things were collapsed into one. They are not the same, and collapsing them is how a plan gets implemented on someone who never agreed to it.

| Layer | Question | Modelled as | Who can answer |
|---|---|---|---|
| **Relationship** | Who is this person to the individual? | `SupportRelationship`, contacts | Anyone, recorded by staff |
| **Authority** | Who may decide this, for this domain? | `ConsentGrant` (new) | The person, a guardian within their authority, a committee, or a court |
| **Assent** | Does the person want this? | `Assent` record on the grant | The person, always — even when someone else consents |

### 3.1 ConsentGrant

```text
ConsentGrant
  id                 uuid
  tenant_id          uuid
  subject_person_id  uuid            -- whose life this is about
  scope_type         enum            -- GOAL | TREATMENT | SUPPORT_ACTIVITY | DATA_SHARING | RESTRICTION
  scope_ref          uuid            -- the specific goal, treatment, task definition, recipient
  granter_kind       enum            -- SELF | GUARDIAN | COMMITTEE | COURT | EMERGENCY
  granter_ref        uuid?           -- support relationship or external authority record
  capacity_basis     text            -- what the authority rests on; jurisdiction-specific
  assent             enum            -- GIVEN | ABSENT | REFUSED | NOT_OBTAINED
  status             enum            -- PROPOSED | GRANTED | REFUSED | WITHDRAWN | EXPIRED
  effective_from     date
  effective_to       date?
  evidence_ref       text?           -- signed form, meeting minute, court order
```

The table is in `db/migrations/0003_consent_grant.sql` with tests C-01 to C-12, including the case that matters most: a guardian's consent recorded over the person's refusal is storable, and a guardian's consent with no evidence is not.

Rules that follow from it:

1. **Scope is explicit.** "Guardian consents" is not a fact the system stores; "guardian consents to this goal, from this date, on this basis" is.
2. **Assent is recorded even when it is absent.** A plan implemented over a refusal is a decision someone can defend or not; the system must not hide the refusal.
3. **Withdrawal is a first-class transition**, not a deletion. A withdrawn grant keeps its history.
4. **Authority is jurisdiction-configurable.** Which domains a guardian may decide is a legal question per state; the matrix is a rule set ([ADR-0001](adr/0001-rule-based-architecture.md)), never hardcoded.
5. **Emergency is a basis, not a bypass.** Emergency consent is recorded as `EMERGENCY` with a review obligation, not as silent authority.
6. **The software never determines capacity.** It records who asserted what and on what basis. Capacity is a clinical or legal determination.

### 3.2 Permission matrix, as a shape rather than an answer

| Decision | Person | Guardian | Family (no authority) | Clinician | Supervisor |
|---|---|---|---|---|---|
| Everyday support activity | Grants | — | Informed | — | Confirms |
| Behaviour plan | Assent recorded | Consent if within authority | Informed | Authors | Approves |
| Medication change | Assent | Consent | Informed | Orders (external) | — |
| Restriction / restraint | Assent | Consent where law allows | Informed | Specifies | Approves, reports |
| Sharing with a school | Grants | Consent | Cannot grant | — | Executes |
| Emergency treatment | Assent if possible | Consent after | Informed after | Decides clinically | Records |

This table is illustrative, not legal advice. Every cell is a jurisdiction-configurable rule with an `unverified` label until a compliance owner signs it.

## 4. Scope decisions this analysis forces

| Decision | Choice | Reason |
|---|---|---|
| Medication administration record | **Out of v1**, named as a gap | It is a regulated subsystem with its own retention rules; pretending otherwise is worse than saying so |
| Facilities work orders | **In**, minimal (`Home`, `WorkOrder`, location-scoped access) | Maintenance staff already enter homes; giving them no model means a spreadsheet with addresses in it |
| Housekeeping | **Named**, phase 2 | Household routine, not clinical task; forcing it into `TaskDefinition` would distort both |
| Family permissions | **In**, `ConsentGrant` | The current model cannot express "she agreed to this goal, not that one" |
| Grievances | **Named**, phase 2 | CRPD relevance is real; the process needs its own design, not a repurposed incident |
| Transport / EVV | **Named**, unconfirmed applicability | EVV is a state and payer question (S61) |
| Participant-facing portal | **Out of v1** (O-07) | Unchanged decision, restated here because S-01 keeps appearing in every review |

## 5. Data minimisation for non-clinical staff

The facilities and housekeeping roles expose a trap: to fix a bathroom they need a location, and a location is attached to a person's home. Design positions:

- Work orders reference a **`Home`**, never a person or a diagnosis. A leaking ceiling is not a care record.
- Non-clinical roles get **no access to `person`, `plan_version` or `incident`**, and the isolation suite proves it the same way it proves tenancy.
- Where an incident creates a work order, the **link is one-directional**: the incident references the work order, not the reverse.
- If a repair requires access to a person's room, the work order records an access window, not a reason tied to a diagnosis.

## 6. Open items

| ID | Item |
|---|---|
| SD-01 | Confirm which of S-13/S-14 roles the case-study agency actually employs, since the MAR decision depends on it |
| SD-02 | Consent scope matrix needs a jurisdiction-by-jurisdiction legal reading; currently illustrative |
| SD-03 | Whether guardianship in the operating states is plenary or limited — do not model plenary by default |
| SD-04 | Facilities staff device and access model: shared tablet or personal phone, and what they may see |
| SD-05 | Transport and EVV applicability, still unconfirmed (S61) |
| SD-06 | Grievance process design, including anonymity and retaliation protection |
