# Regulatory Traceability Matrix

> Maps each obligation source to a requirement, a design element, a rule and a test. Requirement IDs match [model/sysml/idd-platform.sysml](../../model/sysml/idd-platform.sysml). Source IDs match [docs/architecture/sources.md](../architecture/sources.md).
>
> **Reading rule:** a row marked `Identified` or `Unverified` means the obligation is plausible but not confirmed. No rule depending on such a row may be `active`.

## Requirements

| ID | Requirement | Verification method |
|---|---|---|
| REQ-001 | The system records each person's identity, communication needs and service binding without loss of choice information | Test |
| REQ-002 | The system records decision-making support and consent per decision area and per plan version | Test + design review |
| REQ-003 | Every plan is versioned; approved versions are immutable; any historical record can name the version in force | Test |
| REQ-004 | The system captures incidents, evaluates jurisdiction obligations on submission, and records filings | Test + rule tests |
| REQ-005 | Access is role-based and person-scoped, with clinical plans restricted | Test |
| REQ-006 | Every create, change and delete is auditable with actor, time, before, after and reason | Test |
| REQ-007 | Outcomes roll up to a quality-of-life framework per person and per programme | Test |
| REQ-008 | Core entities map to FHIR resources for later exchange | Design review |
| REQ-009 | A new jurisdiction is added by configuration and rules only, with no code change | Demonstration |
| REQ-010 | Incidents are classified against the jurisdiction's level set, and each level carries its own reporting deadline computed from that jurisdiction's stated clock | Test + rule tests |
| REQ-011 | Notifications fan out per jurisdiction and per level, including guardian notification within the timeframe the jurisdiction sets, with delivery attempt evidence retained | Test |
| REQ-012 | Regulatory filing is channel-specific (per-jurisdiction adapter), records the channel used and the reference returned, and never silently drops a failed filing | Test + integration test |
| REQ-013 | Consent is a scoped grant per goal, treatment, activity, sharing or restriction, with granter kind, basis, dates, evidence for third-party grants, and assent recorded even when refused | Test (C-01..C-12) + design review |
| REQ-014 | Which domains a guardian or committee may decide is jurisdiction configuration, never code; relationship never implies authority | Demonstration + rule tests |
| REQ-015 | Facilities and housekeeping staff access work orders and locations only, never plans, consent records or incident narratives | Test (role and scope) |
| REQ-016 | Homes are recorded as places and work orders raised against them, so incidents can name a location without exposing care records | Test |

## Matrix

| Source | Obligation (as understood) | Req | Design element | Rule | Test | Status |
|---|---|---|---|---|---|---|
| S10 HIPAA Security Rule | Access control to PHI by role and minimum necessary | REQ-005 | `api/` RBAC, person scoping; restricted psychology plan | — | Role access tests | Identified |
| S10 HIPAA Security Rule | Audit controls and accountability | REQ-006 | `AuditEntry`, append-only | — | Audit completeness | Identified |
| S10 HIPAA Security Rule | Transmission security, BAA with vendors | — | Hosting choice, vendor BAAs | — | Contract review | Identified, not a software control |
| S11 NIST SP 800-66 | Control implementation guidance | REQ-005, REQ-006 | Security baseline in `docs/SDLC.md` | — | Review | Identified |
| S13 Part 11 (benchmark only) | Attribution, before/after, reason for change | REQ-006 | Immutable plan versions, audit entries | — | Tamper test | Benchmark, not claimed |
| S21 14 NYCRR Part 624 | Reportable incidents must be reported to OPWDD | REQ-004 | Incident lifecycle, `RegulatoryFiling` | NY-INC-001 (draft) | T1, T2 | Identified at title level; deadline unconfirmed |
| S22 14 NYCRR Part 625 | Notification requirements and timeframes | REQ-004 | Rule actions `NotifyParty`, `RaiseAlert` | NY-INC-002 (planned) | — | Unverified |
| S23 14 NYCRR Part 636 | Person-centred Life Plan integration | REQ-003 | Plan families, Approval, care-manager exchange | Plan approval rules (planned) | Version gate tests | Identified, unread |
| S24 OPWDD IRMA | Filing target, updates until closure | REQ-004 | Filing adapter, assisted entry vs API undecided | NY-INC-003 (planned) | — | Unverified; API availability unknown |
| S12 HCBS Settings Rule | Rights, choice, documented modifications with justification | REQ-001, REQ-002 | Goal, consent status, SupportRelationship | Rights modification rule (planned) | Consent capture | Identified, provision not pinpointed |
| S40 CRPD Art. 12 | Supported decision-making, safeguards | REQ-002, REQ-013 | `SupportRelationship`, `ConsentGrant`, assent record | — | Design review, C-tests | Identified |
| S40 CRPD Art. 12 | Authority is scoped, not global; capacity is not inferred | REQ-013, REQ-014 | `ConsentGrant.scope_type`, rule-set domain matrix | — | C-06, C-08 | Identified; domain matrix unverified per jurisdiction |
| S10 HIPAA Security Rule | Minimum necessary — non-clinical staff need the home, not the person | REQ-015 | `Home`, `WorkOrder`, location-scoped role | — | Role isolation tests (not yet written) | Identified, benchmark |
| Design decision | A home is a place where incidents happen; facilities work must not need care records | REQ-016 | `Home`, `WorkOrder` | — | Not yet written | Design only, no external obligation claimed |
| S40 CRPD Art. 19 | Community living, choice of setting | REQ-001 | Activity schedule, service binding | — | Design review | Identified |
| S41 CQL POM | Outcome measurement framework | REQ-007 | `OutcomeIndicator` | — | Roll-up test | Identified |
| S42 Schalock / Verdugo | Eight quality-of-life domains | REQ-007 | Outcome framework selection | — | Framework mapping | Unverified |
| S54 HL7 FHIR | Interoperable shape for health data | REQ-008 | Entity-to-resource mapping | — | Mapping review | Identified |
| S31, S72 NJ DC #14 + quick guide | All incidents reported by provider staff within the jurisdiction's timeframes; mandatory reporter duty | REQ-004 | Incident lifecycle, mandatory-reporter attestation on submission | NJ-INC rules not written | — | Identified |
| S32, S33 NJ levels | Incident levels A+/A/B with different deadlines: A+ immediate, A by close of business (next day if night, holiday or weekend), B per the jurisdiction's clock | REQ-010 | `Incident.level`, deadline computed from level and discovery time | NJ-INC-001 (planned) | Level/deadline tests | Identified; **Level B clock contradicted between S32 and S33** |
| S32, S35 NJ guardian notice | Guardian notified in person or by phone within two hours of all incidents (Stephen Komninos' Law) | REQ-011 | Notification action with `deadline: PT2H`, delivery evidence | NJ-INC-002 (planned) | Two-hour notification test | Identified |
| S32 NJ emergency | 911 called in a life-threatening emergency (Danielle's Law) | REQ-011 | Immediate-action field plus escalation alert | NJ-INC-003 (planned) | — | Identified |
| S32, S35 NJ abuse hotline | Abuse, neglect and exploitation reported to DDD by telephone immediately, hotline 1-800-832-9173 | REQ-011 | Phone-call action type with number and time recorded | NJ-INC-004 (planned) | — | Identified |
| S30, S36, S37 NJ filing channel | Initial IRs to ORM via DDD UpDoc; follow-up to NJIRMS where the agency has access, otherwise UpDoc | REQ-012 | Filing adapter per channel; channel and reference stored | NJ-INC-005 (planned) | Adapter test | Identified; no API documented, assisted entry assumed |
| S39 NJ death reporting | Deaths reportable under Administrative Order 2:05 via code DT101, same business day | REQ-004, REQ-010 | Category code DT101 seeded per jurisdiction; same-day deadline | NJ-INC-006 (planned) | — | Identified |
| S34 NJ 10:44A-2.2 | Licensee procedure manual must document reporting and investigation procedures, with hotline and UIR coordinator contacts posted | — | Organisational obligation, not a software control; the system can evidence it | — | — | Identified; out of software scope |
| S45, S46 PA | Incidents, licensing, billing | REQ-004, REQ-009 | Empty rule folder | — | — | Not researched |
| — | Jurisdiction independence as acceptance test | REQ-009 | Rule + config layering | All | Fourth-jurisdiction demo | Design commitment |

## Known gaps

1. **NY incident deadline** is `TBD`. Until confirmed, `NY-INC-001` is `draft` and disabled. Guessing it would be worse than leaving it disabled.
2. **IRMA filing mechanism** is unknown. The design supports both assisted entry and API, but the decision blocks UC-07 implementation.
3. **New Jersey** is now researched at source level (S30–S44), but two blockers remain before any NJ rule becomes active: the Level B clock is described differently by S32 (following day after the incident) and S33 (within 24 hours of learning), and no NJ filing API is documented, so filing is assumed to be assisted entry into UpDoc or NJIRMS. **Pennsylvania** is still unresearched.
4. **HCBS rights modification** is identified but not pinpointed to a provision, so no rule exists yet.
5. **NJ county routing** (which ORM sub-unit receives a report) depends on the county of occurrence and the supervising entity. That is configuration data the agency must supply, not something to infer.
6. **EVV applicability** to these service types is unconfirmed; EVV is out of v1 scope but would change the shift model if in scope.
7. **Schalock/Verdugo and CQL indicator mapping** is unbuilt; REQ-007 is satisfied in structure only.

## Process

- A row moves from `Unverified` to `Identified` when the provision is located and read; to `Confirmed` when the agency's compliance team signs off.
- Adding a rule requires a matrix row. CI rejects a rule whose requirement ID has no row.
- This matrix is reviewed with each rule-set version and at least quarterly.
