# ADR-0008: Product name — Cairn

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Owner
- **Related:** [../../product/naming.md](../../product/naming.md), [../sources.md](../sources.md)

## Context

The repository is named `idd`, after its subject. That is a service category, not a brand: it caps the product to one country's vocabulary, cannot outrank the vendors who already own the search term, and reads as a typo in a sentence. The naming study in [naming.md](../../product/naming.md) audited what the category calls itself and found that no vendor uses "IDD" in its brand while every vendor uses it in page titles.

The product's differentiator is not documentation or billing — thirteen vendors do those. It is scoped consent, an append-only record, and rules as jurisdiction configuration, which together answer one question: who agreed to this, on what authority, and how is it proved.

## Decision

**The product is called Cairn.** The repository remains `idd`.

- **Cairn** is the brand: a stack of stones built by many hands that marks a path and shows someone came through. It describes accumulated evidence, not care management, and it works in the mouth of a DSP and the ear of a compliance officer.
- **"IDD" remains a keyword**, used in page titles, metadata and the repository slug, never as the brand ([naming.md](../../product/naming.md) §1).
- **Runner-up is Probity**, kept on record because it is the better name for a compliance buyer and the worse name for a DSP.
- **Fallback is Attesta** if clearance fails.

Adoption is conditional on a knockout search in trademark classes 9 and 42 before any external use or spend. That is a condition on launch, not a reopening of the decision.

## Consequences

- `README.md` carries the brand; the repository, workflow badges, package names and `AGENTS.md` keep `idd` until a rename is justified. Brand and slug do not have to match.
- No code changes. No infrastructure changes.
- The naming study's clearance items stay `not researched` until someone does them; this ADR does not make a trademark claim.
- If clearance fails, the fallback costs a document edit and a domain, not a migration.
