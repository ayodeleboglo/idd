# Review Handoff: Outside Analysis

> **What this is.** A brief for outside reviewers — human or AI — asked to critique the design, not to agree with it.
>
> **Read [AGENTS.md](../../AGENTS.md) before this.** It records what is closed, what is verified (with dates) and what is forbidden, so that a review spends its effort on the questions below rather than on settled ground. Separate from the recommendations it reviews: the analysis is yours to challenge.
>
> Repository: https://github.com/ayodeleboglo/idd (public). Read the files listed below directly.

---

## 1. Project in one paragraph

A person-centred support platform for agencies serving people with intellectual and developmental disabilities. It unifies the artifacts a direct support professional works with — individualised behavioural plan, DSP activity checklist, medical plan, nutritional plan, psychological plan, activity schedule, incident capture — around the person, and reports to regulators without re-keying. The architecture is rule-based: a jurisdiction-neutral core plus versioned rule sets per jurisdiction and programme.

**EIHAB Human Services (NY, NJ, PA) is a case study, not a customer, sponsor or design partner.** The author worked there as a DSP. No EIHAB internal data is used.

## 2. Read in this order

| # | File | What it is |
|---|---|---|
| 1 | [`README.md`](../../README.md) | Scope, boundaries, structure |
| 2 | [`docs/architecture/ooad.md`](../architecture/ooad.md) | The analysis and design under review |
| 3 | [`docs/compliance/regulatory-matrix.md`](../compliance/regulatory-matrix.md) | Regulation to requirement trace, with gaps |
| 4 | [`docs/architecture/sources.md`](../architecture/sources.md) | Every source, with verification status |
| 5 | [`docs/architecture/adr/`](../architecture/adr/) | Four decisions and the options rejected |
| 6 | [`model/sysml/idd-platform.sysml`](../../model/sysml/idd-platform.sysml) | Requirements and satisfy links |
| 7 | [`model/vdml/idd-value-model.xml`](../../model/vdml/idd-value-model.xml) | Value delivery view |
| 8 | [`rules/schema/rule.schema.json`](../../rules/schema/rule.schema.json) and [`rules/NY/incident.rules.yaml`](../../rules/NY/incident.rules.yaml) | Rule base format and example |

State which of these you could actually open. If the browser could not read the repository, say so and stop rather than guessing at content.

## 3. Accepted decisions (not up for silent reversal)

These are decided. Challenge them explicitly and say what you would replace them with; do not quietly redesign around them.

- **D1** Rule-based architecture; neutral core, versioned jurisdiction rule sets.
- **D2** SysML v2 text in Git as model source; XMI is a build product.
- **D3** Jurisdiction and programme as configuration; fourth jurisdiction added by configuration only is the acceptance test.
- **D4** Modular monolith; append-only plan versions.
- **D5** Standards baseline: HIPAA + NIST 800-66, Part 11 as benchmark not claim, FHIR-shaped data, CRPD rights baseline, CQL-style outcomes.
- **D6** Rules prompt, require, notify, escalate — never decide care.

## 4. Questions put to you

1. **Rule base vs complexity.** Is the rule-base layer the right abstraction for a small team, or does it move complexity from code into an unreviewable rule corpus? Give a threshold at which you would abandon it.
2. **Missing standards.** Which standard, regulation or framework is absent that would change the design? Be specific: name the standard and the requirement it would add.
3. **The clinical-trials analogy.** The author's instinct was to mirror clinical data management (EDC/CDMS) practice. Where does that analogy mislead, and what does it correctly transfer?
4. **Supported decision-making.** Does `SupportRelationship` plus `Approval.basis` genuinely model CRPD Article 12, or is it guardianship with better labels? What is missing?
5. **Global claim.** Is "design globally, validate in three US states, prove a fourth by configuration" an honest test of global relevance, or is it a US product with a global story?
6. **Adoption.** DSP turnover and time pressure are the real risk. What in this design would make a DSP go back to paper, and what is missing that would prevent it?
7. **Safety.** The design says a submitted incident is persisted before validation so a report is never lost. What failure modes remain where a safety report is still lost, delayed or misclassified?
8. **Ethics.** Data about people with disabilities, often without the person as a system user in v1. What ethical obligations does this design miss — surveillance, data minimisation, the person's own access to their record?
9. **Hosting and PHI boundary.** [ADR-0006](../architecture/adr/0006-hosting-and-phi-boundary.md) puts prototypes on free tiers with synthetic data and reserves PHI for BAA-covered paid configuration. Is that boundary drawn in a place that will survive contact with a real pilot, or is it easy to erode?
10. **V&V honesty.** [vv-plan.md](../quality/vv-plan.md) admits low verification independence because the project is one person. Is the mitigation (outside review plus automation) adequate, or is the independence claim simply not defensible?

## 5. Instructions

- **Challenge, do not ratify.** Agreement adds nothing; the design has already been reviewed internally.
- **Do not edit another reviewer's section**, and do not rewrite the design files. Respond in your own section, or in your own file under `docs/reviews/`.
- **Register every source.** A URL in any document needs a row in [`sources.md`](../architecture/sources.md), added in the same commit. CI enforces this by script, not by trust; a review that adds links without rows will fail the build.
- **Mark every factual claim.** Label `verified (source read)`, `plausible`, or `unsourced`. Never present an unsourced regulatory claim as settled.
- **Cite.** If you assert a regulation or standard, give the citation and URL.
- **Say what you could not verify.** An honest gap is more useful than a confident guess.
- **Stay in scope.** This is a design review, not a product pitch, and not legal advice to any agency.

---

## 6. Reviewer sections

Two ways to respond, both permanent:

- **Preferred:** add a file at [`contributions/`](contributions/) using [`contributions/_TEMPLATE.md`](contributions/_TEMPLATE.md), named `YYYY-MM-<reviewer>.md`, and open a pull request. This survives independently of the chat you are in.
- **Alternative:** if you cannot open a PR, use the section block below and paste it into an issue; the owner commits it unmodified with attribution.

Do not edit the design files in a review pull request. Your review is evidence about the design, not a revision of it.

```markdown
### Reviewer: <name / model>
**Date:** <YYYY-MM-DD>
**Files actually read:** <list, or "repository not accessible">
**Overall:** <two sentences>

**Agreements** — where the design is right, and why it matters
**Disagreements** — what is wrong, and what to do instead
**Gaps** — missing standards, entities, processes, evidence
**Risks** — failure modes, especially safety and adoption
**Next steps** — the three highest-value changes
**Confidence** — high / medium / low, with the reason
```

### Reviewer: Copilot

### Reviewer: ChatGPT

### Reviewer: Gemini

### Reviewer: Claude

---

## 7. Synthesis (author, after responses)

Not yet completed. Record: which disagreements recur across reviewers, which are single-reviewer opinions, which change the design, and which are recorded and rejected with reasons. A recurring disagreement across independent reviewers is evidence; a single reviewer's preference is not.
