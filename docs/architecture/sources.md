# Source Register

> **Why this file exists.** Every regulatory or factual claim in this repository must be traceable. A claim with no source is an opinion. A claim with a source nobody checked is a liability. This register records what was read, and how far it can be trusted.
>
> **Verification labels**
> - **Read** — the page was opened and the claim comes from its text during this project's research.
> - **Identified** — the canonical location is known (statute, standard body) but the specific provision was not opened and read here.
> - **Unverified** — asserted from memory or general knowledge; must be checked before use in a rule.
> - **Not researched** — no work done yet.

Last reviewed: 2026-12-04. This register is maintained alongside changes to `rules/`.

**The rule.** Any URL that appears in `docs/`, `rules/` or `model/` must have a row here **in the same commit**. A claim without a row is an opinion with a hyperlink. `scripts/check_sources.py` enforces this in CI; it fails on an unregistered URL rather than trusting good intentions. If a source is read but supports nothing in the repository, it does not belong here either.

---

## 1. Case study

| # | Source | What it supports | Status |
|---|---|---|---|
| S1 | [eihab.org](https://eihab.org) | EIHAB operates in NY, NJ and PA; person-centred services; CQL model; self-advocacy council; compliance hotline; day habilitation and community services | Read (public site only) |
| S2 | EIHAB Day Habilitation Without Walls material | Community-based day habilitation, not site-bound | Read, partial |
| S3 | Direct experience of the design author as a DSP at EIHAB | The artifact set: behavioural plan, DSP activity checklist, medical plan, nutritional plan, psychology plan, activity schedule, incident capture | Primary, personal — not citable publicly, and not evidence of agency policy |

**Limits.** EIHAB is a case study only. No EIHAB internal document, client record or staff record is used or reproduced. Whether EIHAB operates residential settings, and which of its programmes fall under which regulator, is **not confirmed** here (open item O-03).

---

## 2. Regulation — United States, federal

| # | Source | What it supports | Status |
|---|---|---|---|
| S10 | HIPAA Security Rule, 45 CFR Part 160 and Part 164 Subpart C — [HHS summary](https://www.hhs.gov/hipaa/for-professionals/security/laws-regulations/index.html) | Administrative, physical and technical safeguards; access control, audit controls, minimum necessary | Identified; HHS overview page is the entry point |
| S11 | NIST SP 800-66 Rev. 2 — [NIST](https://csrc.nist.gov/pubs/sp/800/66/r2/final) | Practical implementation guidance mapping HIPAA requirements to NIST controls | Identified |
| S12 | 42 CFR Part 441 Subpart M — [eCFR](https://www.ecfr.gov/current/title-42/chapter-IV/subchapter-C/part-441/subpart-M) | HCBS requirements, including the settings rule and rights-related provisions | Identified, provision not pinpointed |
| S13 | 21 CFR Part 11 — [FDA](https://www.fda.gov/regulatory-information/search-fda-guidance-documents/part-11-electronic-records-electronic-signatures-scope-and-application) | Audit trail and e-signature benchmark; **not** asserted as applicable to this product | Identified; applicability explicitly not claimed |
| S14 | Medicaid HCBS waiver authorities (1915(c), 1915(k)) | Context for authorisation and billing later | Not researched |

---

## 3. Regulation — New York (OPWDD)

| # | Source | What it supports | Status |
|---|---|---|---|
| S20 | [OPWDD](https://opwdd.ny.gov/) — regulations and guidance | Entry point for Parts 624, 625, 636 | Identified |
| S21 | 14 NYCRR Part 624 | Incident management and reportable incidents | Identified at title level; **specific deadlines not confirmed** (blocks NY-INC-001) |
| S22 | 14 NYCRR Part 625 | Incident notification requirements referenced by provider procedures | Identified, unread |
| S23 | 14 NYCRR Part 636 | Person-centred planning; care manager and Life Plan | Identified, unread |
| S24 | OPWDD IRMA (Incident Report and Management Application) | Outbound filing target for reportable incidents; monthly updates until closure per provider procedure manuals | Identified from secondary provider documentation, **no primary OPWDD user guide read**; API availability unknown |
| S25 | OPWDD documentation requirements for residential habilitation in supervised IRAs | Service documentation rules; relevance to EIHAB's service lines unconfirmed | Unverified |
| S26 | Staff Action Plans | Likely the origin of the DSP activity checklist | Unverified — inferred from the artifact, not sourced |

**Warning.** Every NY rule in `rules/NY/` is `draft` and disabled until S21 is read and the deadline is confirmed by the agency's compliance team.

---

## 4. Regulation — New Jersey (DDD)

Researched 2026-12-04 from New Jersey Division of Developmental Disabilities (DDD) publications. The primary instruments are **Division Circular #14** (Reporting Unusual Incidents) and **N.J.A.C. 10:44A** (licensing standards for community residences), administered through DDD's Office of Risk Management (ORM).

| # | Source | What it supports | Status |
|---|---|---|---|
| S30 | [DDD Incident Reporting](https://nj.gov/humanservices/ddd/providers/incident-reporting/) | Initial and follow-up incident reports go to ORM through DDD UpDoc | Read (page) |
| S31 | [Division Circular #14](https://nj.gov/humanservices/ddd/documents/ddd%20web%20current/CIRCULARS/DC14.pdf) | Mandatory reporting duty for all provider employees; report to the applicable Regional UIR Coordinator; use the DDD Initial Incident Report form; provider agency reports for 10:44A/10:44C licensed settings | Identified (sections seen via excerpts, not read end to end) |
| S32 | [Quick Reference Guide to Incident Reporting](https://www.nj.gov/humanservices/ddd/assets/documents/providers/incident-reporting-guide.pdf) | Incident levels and timeframes; guardian notification within two hours; 911 duty; ORM office routing by county; UpDoc submission; abuse hotline | **Read** |
| S33 | [Basics of Care Management](https://www.nj.gov/humanservices/ddd/assets/documents/providers/abc-care-management-manual.pdf) | Level A+ immediate; Level A by close of business; Level B within 24 hours; support-coordinator versus provider reporting responsibility | Identified (excerpt) |
| S34 | [N.J.A.C. 10:44A-2.2](https://www.law.cornell.edu/regulations/new-jersey/N-J-A-C-10-44A-2-2) | Licensee procedure manual must include unusual-incident reporting and investigation procedures, plus posted hotline and UIR coordinator contacts | Identified |
| S35 | [Stephen Komninos' Law agency overview](https://www.nj.gov/humanservices/documents/Stephen%20Komninos'%20Law%20agency%20overview%2005-01-18.pdf) | Statutory duty on all DHS-funded, licensed or regulated staff to report abuse, neglect and exploitation; two-hour guardian notification; failure to report is an offence | Identified |
| S36 | [UpDoc instructions](https://www.nj.gov/humanservices/ddd/assets/documents/providers/incident-reporting-updoc-instructions.pdf) | UpDoc is only for initial and follow-up IRs to ORM; not for CIMU, OOL or OI. Incident Reporting Units A/B, Home-Based, and Abuse Hotline | Identified |
| S37 | [Support Coordination Update, August 2025](https://www.nj.gov/humanservices/ddd/assets/documents/providers/support-coordination-update-2025-08.pdf) | Agencies with NJIRMS access upload follow-up reports directly to NJIRMS; others use UpDoc | Identified |
| S38 | [Division Circular #20](https://nj.gov/humanservices/ddd/assets/documents/circulars/DC20.pdf) | Definition of "unusual incident" (criminal action, injury, negligence, exploitation, abuse, clinical mismanagement, major unforeseen event) | Identified (definition quoted in excerpt) |
| S39 | [DDD mortality review overview](https://www.nj.gov/humanservices/opia/documents/Overview%20of%20DDD%20Mortality%20Review%20Process%209.30.2026.pdf) | Deaths reportable under Administrative Order 2:05 via code DT101, submitted the same business day | Identified |
| S44 | [Incident Reporting Units](https://www.nj.gov/humanservices/ddd/assets/documents/providers/incident-reporting-units.pdf) | Routing by setting type: licensed residence, day habilitation, home-based, non-approved provider | Identified |

**Discrepancy to resolve before writing NJ rules.** Two DDD documents describe Level B differently: S32 says a Level B incident report is due "by the following day after the incident occurs", while S33 says Level B is due "within 24 hours of learning of the incident". Those are different clocks (incident date versus discovery date). This is exactly the kind of difference a rule must not paper over; it needs DDD clarification or the agency compliance team's reading, and until then any NJ rule citing a Level B deadline stays `draft`.

**Also note.** New Jersey's reportable-incident taxonomy (A+, A, B), its routing (ORM sub-units by county and setting) and its channels (UpDoc, NJIRMS) differ structurally from New York's. That is evidence for the rule-base design rather than a problem: the same `Incident` entity carries different classification and obligation rules per jurisdiction.

## 5. Regulation — Pennsylvania

| # | Source | Status |
|---|---|---|
| S45 | PA Office of Developmental Programs (ODP) — incident management, Chapter 6100 and related licensing regulations | Not researched |
| S46 | PA Medicaid waiver and billing requirements | Not researched |

No rule set may be written for PA until these are read.

## 6. Rights and quality frameworks

| # | Source | What it supports | Status |
|---|---|---|---|
| S40 | UN CRPD — [UN DESA](https://social.desa.un.org/issues/disability/crpd/convention-on-the-rights-of-persons-with-disabilities-crpd) | Article 12 (legal capacity and supported decision-making), Article 19 (living independently and being included in the community) | Identified; text not quoted verbatim here |
| S41 | CQL — [The Council on Quality and Leadership](https://www.cql.org/) | Personal Outcome Measures, 21 indicators, gateway outcomes; EIHAB states it follows the CQL model | Identified |
| S42 | Schalock and Verdugo quality-of-life model | Eight domains, core indicators, universal plus culture-bound properties | Unverified in this project — widely cited, not read here |
| S43 | Journals: *Journal of Intellectual Disability Research*, *AJIDD*, *JARID*, *JAMIA* | Evidence base for quality-of-life and informatics claims | Suggested, none read |

---

## 7. Modelling and interoperability standards

| # | Source | What it supports | Status |
|---|---|---|---|
| S50 | [OMG VDML](https://www.omg.org/spec/VDML/) | Value delivery modelling; specification ships a normative machine-readable file | Identified |
| S51 | [OMG SysML v2](https://www.omg.org/spec/SysML/) | Textual notation, KerML basis, API | Identified |
| S52 | [OMG XMI](https://www.omg.org/spec/XMI/) | Model interchange format | Identified |
| S53 | [OMG ArchiMate](https://www.omg.org/spec/Archimate/) | Enterprise architecture notation, if needed later | Identified |
| S54 | [HL7 FHIR](https://hl7.org/fhir/) | CarePlan, Observation, Condition, AllergyIntolerance, MedicationRequest as data-model reference | Identified |
| S55 | OMG DMN | Decision-table expression for rules, if YAML schema proves insufficient | Not researched |
| S56 | ONC HTI-5 / certification criteria | Noted that care-plan criterion changes; ONC certification is not a target for this product | Unverified, secondary reporting |

---

## 8. Vendor and commercial context

| # | Source | What it supports | Status |
|---|---|---|---|
| S60 | Vendor product pages for IDD/habilitation platforms (Therap, StoriiCare, Statewise, CaseWorthy and similar) | Market already exists; EVV-to-note-to-claim linkage is a differentiator vendors claim | Light read, commercial bias applies |
| S61 | EVV requirement: six data elements (service type, individual, date, location, provider, start/end time) | EVV design constraints, if EVV applies to these services | Identified; state applicability unconfirmed |
| S62 | Clearinghouse 837/835 claim flows | Later-phase billing adjacency | Unverified |
| S63 | [Google Cloud HIPAA and BAA coverage](https://cloud.google.com/security/compliance/hipaa/) | Which services may touch PHI under a BAA. Confirmed on 2026-12-04: Cloud Run, Cloud SQL, Cloud Storage, Pub/Sub, Cloud Tasks, Cloud Scheduler, Cloud Logging, Cloud Monitoring, Cloud KMS, Secret Manager, Cloud Build, Artifact Registry, Identity Platform. **Firebase Authentication is absent** (the word "Firebase" appears only as a footer link) | `verified` — list dated 2026-11-11 by Google |
| S63a | [Google Cloud HIPAA covered services terms](https://cloud.google.com/terms/secops/hipaacoveredservices) | Footnote 22 on Identity Platform: no PHI in attributes, custom claims, display names or photo URLs; no PHI from federated IdPs; no anonymous accounts; do not use Identity Platform client SDKs when interacting with, managing or storing PHI | `verified` — quoted from Google's own text |
| S64 | [Cloud SQL pricing](https://developers.google.com/sql/pricing) with [worked smallest-instance costs](https://exodus.elim.io/blog/cloud-sql-smallest-instances-and-what-they-cost) | Cost model in [cloud-services.md](cloud-services.md); shared-core instances are outside the SLA | Read 2026-12-04; list prices, no quote |
| S65 | [Third-party issue tracker report](https://github.com/markgoho/doula-cloud/issues/30) that Firebase Authentication is absent from the BAA covered list | Pointed at a real gap before it was confirmed; now superseded by direct inspection of S63 | `verified` by S63 — the secondary source was right, and is retained only as provenance |
| S66 | [Therap IDD pages](https://www.therapservices.net/communities/idd/) | Category audit for naming: vendor positions itself on person-centred planning, health, billing; pages are titled "IDD software", brands are not | Read 2026-12-04, commercial bias applies |
| S67 | [SETWorks](https://set-works.com/) | Category audit: broad disability-services platform, state-configurable documentation | Read 2026-12-04, commercial bias applies |
| S68 | [Kibu](https://kibu.com/blog/how-to-choose-the-right-idd-platform) | Category audit: modern competitor positioning and comparison framing | Read 2026-12-04, commercial bias applies |
| S69 | [Statewise](https://statewise.com/idd-ehr) | Category audit: keyword-led page titles ("IDD EHR"), descriptive brand | Read 2026-12-04, commercial bias applies |
| S70 | [Foothold Technology](https://footholdtechnology.com/developmental-disabilities-software/) | Category audit: configurable human-services EHR, national | Read 2026-12-04, commercial bias applies |
| S71 | [iCareManager](https://www.icaremanager.com/) | Category audit: residential and day-hab workflows | Read 2026-12-04, commercial bias applies |
| S72 | [StoriiCare](https://storiicare.com/who-we-serve/idd-software) | Category audit: I/DD EHR with waiver billing | Read 2026-12-04, commercial bias applies |
| S73 | [OutcomeGrid](https://outcomegrid.com/solutions/disability-services) | Category audit: ISP goal tracking and outcome documentation | Read 2026-12-04, commercial bias applies |
| S74 | [ShiftCare](https://shiftcare.com/us/solutions/idd-software) | Category audit: scheduling, EVV and audit-readiness positioning | Read 2026-12-04, commercial bias applies |
| S75 | [Core Solutions Cx360](https://www.coresolutionsinc.com/idd-ehr-software) | Category audit: enterprise behavioural-health and IDD EHR | Read 2026-12-04, commercial bias applies |

Commercial sources are recorded because they describe real constraints (for example that EVV data should flow into the note and the claim without re-entry), not because they validate the design.

---

## 9. What this register does not establish

- **No legal advice.** Nothing here determines whether a rule is lawful, or which regulations bind a given agency.
- **No compliance certification.** HIPAA, Part 11 and FHIR appear as design benchmarks; the product is not certified against any of them.
- **No endorsement.** EIHAB has not reviewed, approved or endorsed this work.
- **Gaps are real.** NJ and PA are unresearched; the NY incident deadline is unconfirmed; IRMA API availability is unknown. Rules depending on these ship disabled.
