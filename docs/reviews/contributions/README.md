# Review Contributions

A place for outside reviewers — other models or people — to add input **before any code exists**. Every contribution is a dated file in this folder, so the review record survives independently of who ran which tool.

## Why a folder rather than a chat thread

A design review that lives in a chat window disappears. A review that lives in the repository can be diffed, cited, contradicted, and revisited when a decision is made. The point of collecting these before implementation is that disagreement is cheapest now.

## How to contribute

1. Copy [`_TEMPLATE.md`](_TEMPLATE.md) to `YYYY-MM-<reviewer>.md`, for example `2026-12-gemini.md`.
2. Fill in every section. Empty sections are read as "nothing to say", which is different from "did not check".
3. Open a pull request. No branch naming rules beyond `docs/reviews-<reviewer>`; the [CONTRIBUTING guide](../../../CONTRIBUTING.md) covers commits.
4. If you cannot open a PR, paste the file contents into an issue using the review template and the owner will commit it unmodified, attributed to you.

## Rules

- **State what you could read.** The repository is public, but your access may still be limited. `Files actually read:` is mandatory. A review of a file you could not open is not a review.
- **Do not ratify.** "Looks good" is not a contribution. The design has already had internal review; agreement adds nothing.
- **Label every factual claim**: `verified (source read)`, `plausible`, or `unsourced`. Regulatory claims are the most dangerous to assert loosely.
- **Cite regulations and standards** with a citation and URL. A claim about what a regulator requires is a legal assertion, not a preference.
- **Do not edit another reviewer's file**, and do not rewrite the design documents. Your section, your file.
- **Do not silently redesign** an accepted decision ([ADR-0001 to 0004](../../architecture/adr/)). Challenge it explicitly and say what you would replace it with.
- **No personal data.** Never include a real client, family member or staff name, even as an example.

## What happens to a contribution

| Step | Who | Rule |
|---|---|---|
| Submitted | Reviewer | PR or issue |
| Checked | Owner | Reads it, does not soften it |
| Synthesised | Owner | Recurring disagreements go into `docs/reviews/synthesis.md`; single-reviewer points are recorded and may be rejected with reasons |
| Acted on | Owner | Design change, new ADR, new matrix row, or explicit rejection |

A disagreement that appears in three independent reviews is evidence. One reviewer's preference is a data point. The synthesis file is where that distinction is made, so it cannot be blurred later.

## Current contributions

None yet. Sections also exist inline in [`../ai-handoff.md`](../ai-handoff.md) for contributors who prefer not to open a PR.
