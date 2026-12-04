# Naming

> **Status:** accepted 2026-12-04 ([ADR-0008](../architecture/adr/0008-product-name.md)): the product is Cairn. Nothing here has been cleared by a trademark search or a registrar; every clearance claim in this file is `not researched`, and buying anything before that is spending money on a guess.

## 1. Why "idd" is the wrong name, and the right keyword

The repository is named after its subject. That is fine for a working title and wrong for a product, for three reasons.

- **It is a category, not a brand.** An agency does not say "we run on developmental disabilities". Searches for IDD software are already dominated by Therap, SETWorks, Kibu and a dozen others, and a brand made of the keyword cannot outrank them on their own term.
- **It caps the product.** The architecture is deliberately jurisdiction- and programme-neutral (ADR-0001, ADR-0003). A name from one American service category contradicts the thing that makes the design portable.
- **It is unsayable in a sentence.** "We use idd" sounds like a typo.

But the keyword still matters commercially, and the distinction is the useful part: **no vendor in this category puts "IDD" in its brand, and every vendor puts it in its page titles.** Therap's product pages are titled "IDD software for disability service agencies". The keyword belongs in metadata and landing pages, not on the logo.

## 2. What the category actually names itself

From vendor sites and comparison pages read on 2026-12-04 ([Therap](https://www.therapservices.net/communities/idd/), [SETWorks](https://set-works.com/), [Kibu](https://kibu.com/blog/how-to-choose-the-right-idd-platform), [Statewise](https://statewise.com/idd-ehr), [Foothold](https://footholdtechnology.com/developmental-disabilities-software/), [iCareManager](https://www.icaremanager.com/), [StoriiCare](https://storiicare.com/who-we-serve/idd-software), [OutcomeGrid](https://outcomegrid.com/solutions/disability-services), [ShiftCare](https://shiftcare.com/us/solutions/idd-software), [Core Solutions](https://www.coresolutionsinc.com/idd-ehr-software)):

| Pattern | Examples | What it signals |
|---|---|---|
| Coined or legacy abstract | Therap, Kibu, Sereniq, Brittco, eVero, Vertex | Brand first, category second; defensible but says nothing |
| Descriptive compound | Statewise, OutcomeGrid, Group Home OS, ShiftCare, iCareManager, CareSoft | Explains itself, hard to own, competes on keywords |
| Institutional | Netsmart, WellSky, Foothold AWARDS | Scale and procurement credibility |

The gap: every one of them sells documentation, billing, scheduling or EVV. None leads with **who agreed to what, on what authority, and how you prove it**. That is this product's actual differentiator: scoped consent, an append-only record, and rules as jurisdiction configuration rather than code.

A name that says "care management" joins thirteen competitors. A name that says "evidence" describes something none of them claim.

## 3. Criteria

Weighted by what a first sale actually requires: a compliance-minded executive signs, and DSPs have to want to open it every shift.

| # | Criterion | Why |
|---|---|---|
| 1 | Names the differentiator, not the category | Otherwise it is another EHR in a comparison table |
| 2 | One word, at most three syllables, spellable after hearing it once | It will be said on the phone to a 60-year-old executive director |
| 3 | No "Able", "Ability", "Care", "Life", "Path" | The category's cliché graveyard; also reads as marketing to DSPs |
| 4 | No clinical claim | A name must not imply diagnosis, treatment or capacity (D6) |
| 5 | Clearable in software classes 9 and 42 | Class-specific clearance is realistic; a dictionary word in healthcare software is not |
| 6 | A credible domain, not necessarily the exact `.com` | Every single-word `.com` checked was registered |
| 7 | Works for a DSP, a family member and a state contract officer | Three audiences, one word |
| 8 | Travels outside the US | The design is jurisdiction-portable; the name should not be a local idiom |

## 4. Shortlist

Judgement, not measurement. Scores are mine and should be treated as an argument, not data.

| Candidate | Meaning | Strength | Risk | Verdict |
|---|---|---|---|---|
| **Cairn** | A stack of stones marking a path, built by many hands, proving someone passed | Names accumulated evidence rather than care; short, warm, spellable; works for a DSP ("I use Cairn") and a compliance officer; no category cliché | Dictionary word; several unrelated companies use it (energy, finance); `cairn.com` registered | **Recommended** |
| Probity | Demonstrated integrity, especially in public office | Exactly the compliance buyer's vocabulary; adult and credible | Cold and audit-flavoured, which is wrong for a DSP-facing mobile app; harder to clear in software; "probity" is not a word every DSP uses | Runner-up |
| Attest | To bear witness, to certify | Precisely the consent-and-evidence function | `Attest` is an established SaaS brand in another category; the collision is the whole name | Rejected |
| Assent | Agreement, especially by someone who cannot legally consent | Conceptually perfect for the three-layer consent model | `Assent` is an established compliance-software company; unusable | Rejected |
| Surety | A person answerable for another; a guarantee | Strong accountability story | Reads as insurance or bail; confuses the category | Rejected |
| Warrant | A justification; also an authorisation | Evidence connotation is right | Police and legal connotation is disqualifying in disability services | Rejected |
| CareProof | Proof of care | Says the promise plainly; searchable | Descriptive compounds are hard to own and easy to imitate; "proof" skews consumer | Held |
| Evince | To reveal or display clearly | Distinctive, evidence-adjacent | A well-known open-source document viewer owns the search result | Rejected |

**Recommendation: Cairn.** The metaphor is the product. A cairn is not a monument to one person's authority; it is a pile that many people add to, one stone at a time, so that whoever comes next can find the path and see that someone came through. That is a support plan, a consent record and an incident trail in one image, and it is the only name on the list that means the same thing to a DSP and to an auditor.

If a knockout search finds Cairn already used for healthcare or social-services software, fall back to **Attesta** (coined, from attestation): weaker story, much lower clearance risk.

## 5. What must happen before spending money

All `not researched` as of 2026-12-04:

1. **Knockout search** in USPTO class 9 and 42, plus NY State registration, for Cairn and Cairn-formatives. A US attorney's knockout opinion is a few hundred dollars; the rebrand after launch is not.
2. **Domain check** at a registrar rather than through RDAP from a script: `cairn.com` is registered, so the realistic targets are `cairn.health`, `cairn.care`, `usecairn.com` or `getcairn.com`. None verified.
3. **Handle check** on the app stores and the usual social handles.
4. **Say-it test** with five DSPs, three family members and two agency executives: say the name once, ask them to spell it and to say what they think it does. Ten minutes each, and it will settle in an afternoon what this document cannot.
5. **Do not rename the repository yet.** `idd` is a fine internal codename and a bad brand; they do not have to match. Rename after clearance, not before, and keep a redirect.

## 6. Consequence for this repository

Nothing structural. If the recommendation is accepted, the change is a `README` title, a one-line positioning statement, and eventually a domain. `idd` stays as the project slug, the way a company can be called something other than its first repository.
