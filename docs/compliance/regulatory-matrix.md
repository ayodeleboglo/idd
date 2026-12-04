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
| S40 CRPD Art. 12 | Supported decision-making, safeguards | REQ-002 | `SupportRelationship`, `Approval.basis` | — | Design review | Identified |
| S40 CRPD Art. 19 | Community living, choice of setting | REQ-001 | Activity schedule, service binding | — | Design review | Identified |
| S41 CQL POM | Outcome measurement framework | REQ-007 | `OutcomeIndicator` | — | Roll-up test | Identified |
| S42 Schalock / Verdugo | Eight quality-of-life domains | REQ-007 | Outcome framework selection | — | Framework mapping | Unverified |
| S54 HL7 FHIR | Interoperable shape for health data | REQ-008 | Entity-to-resource mapping | — | Mapping review | Identified |
| S30–S32 NJ / PA | Incidents, licensing, billing | REQ-004, REQ-009 | Empty rule folders | — | — | Not researched |
| — | Jurisdiction independence as acceptance test | REQ-009 | Rule + config layering | All | Fourth-jurisdiction demo | Design commitment |

## Known gaps

1. **NY incident deadline** is `TBD`. Until confirmed, `NY-INC-001` is `draft` and disabled. Guessing it would be worse than leaving it disabled.
2. **IRMA filing mechanism** is unknown. The design supports both assisted entry and API, but the decision blocks UC-07 implementation.
3. **NJ and PA** have no researched obligations; no rules may be written.
4. **HCBS rights modification** is identified but not pinpointed to a provision, so no rule exists yet.
5. **EVV applicability** to these service types is unconfirmed; EVV is out of v1 scope but would change the shift model if in scope.
6. **Schalock/Verdugo and CQL indicator mapping** is unbuilt; REQ-007 is satisfied in structure only.

## Process

- A row moves from `Unverified` to `Identified` when the provision is located and read; to `Confirmed` when the agency's compliance team signs off.
- Adding a rule requires a matrix row. CI rejects a rule whose requirement ID has no row.
- This matrix is reviewed with each rule-set version and at least quarterly.
