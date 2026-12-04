# Source Register

> **Why this file exists.** Every regulatory or factual claim in this repository must be traceable. A claim with no source is an opinion. A claim with a source nobody checked is a liability. This register records what was read, and how far it can be trusted.
>
> **Verification labels**
> - **Read** — the page was opened and the claim comes from its text during this project's research.
> - **Identified** — the canonical location is known (statute, standard body) but the specific provision was not opened and read here.
> - **Unverified** — asserted from memory or general knowledge; must be checked before use in a rule.
> - **Not researched** — no work done yet.

Last reviewed: 2026-12-04. This register is maintained alongside changes to `rules/`.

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

## 4. Regulation — New Jersey and Pennsylvania

| # | Source | Status |
|---|---|---|
| S30 | NJ Division of Developmental Disabilities (DDD) — incident management and licensing | Not researched |
| S31 | NJ Medicaid 1915(c) waiver and billing requirements | Not researched |
| S32 | PA Office of Developmental Programs (ODP) — incident management, Chapter 6100 / 2380 / 2390 | Not researched |

No rule set may be written for NJ or PA until these are read. Folders `rules/NJ/` and `rules/PA/` exist empty on purpose.

---

## 5. Rights and quality frameworks

| # | Source | What it supports | Status |
|---|---|---|---|
| S40 | UN CRPD — [UN DESA](https://social.desa.un.org/issues/disability/crpd/convention-on-the-rights-of-persons-with-disabilities-crpd) | Article 12 (legal capacity and supported decision-making), Article 19 (living independently and being included in the community) | Identified; text not quoted verbatim here |
| S41 | CQL — [The Council on Quality and Leadership](https://www.cql.org/) | Personal Outcome Measures, 21 indicators, gateway outcomes; EIHAB states it follows the CQL model | Identified |
| S42 | Schalock and Verdugo quality-of-life model | Eight domains, core indicators, universal plus culture-bound properties | Unverified in this project — widely cited, not read here |
| S43 | Journals: *Journal of Intellectual Disability Research*, *AJIDD*, *JARID*, *JAMIA* | Evidence base for quality-of-life and informatics claims | Suggested, none read |

---

## 6. Modelling and interoperability standards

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

## 7. Vendor and commercial context

| # | Source | What it supports | Status |
|---|---|---|---|
| S60 | Vendor product pages for IDD/habilitation platforms (Therap, StoriiCare, Statewise, CaseWorthy and similar) | Market already exists; EVV-to-note-to-claim linkage is a differentiator vendors claim | Light read, commercial bias applies |
| S61 | EVV requirement: six data elements (service type, individual, date, location, provider, start/end time) | EVV design constraints, if EVV applies to these services | Identified; state applicability unconfirmed |
| S62 | Clearinghouse 837/835 claim flows | Later-phase billing adjacency | Unverified |

Commercial sources are recorded because they describe real constraints (for example that EVV data should flow into the note and the claim without re-entry), not because they validate the design.

---

## 8. What this register does not establish

- **No legal advice.** Nothing here determines whether a rule is lawful, or which regulations bind a given agency.
- **No compliance certification.** HIPAA, Part 11 and FHIR appear as design benchmarks; the product is not certified against any of them.
- **No endorsement.** EIHAB has not reviewed, approved or endorsed this work.
- **Gaps are real.** NJ and PA are unresearched; the NY incident deadline is unconfirmed; IRMA API availability is unknown. Rules depending on these ship disabled.
