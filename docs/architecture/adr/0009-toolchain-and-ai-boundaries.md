# ADR-0009: Toolchain and AI boundaries

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Owner
- **Related:** [ADR-0005](0005-lovable-frontend.md), [ADR-0006](0006-hosting-and-phi-boundary.md), [../devsecops.md](../devsecops.md)

## Context

The build toolchain is now chosen: Lovable for the GUI, Claude for the backend. Both are hosted services operated by third parties, and both change the risk profile in ways the existing ADRs only partly anticipated.

ADR-0005 scoped Lovable to prototypes with no database access. Making it the main GUI builder is compatible with that only if the boundary is about **generation**, not about **hosting**. Lovable's security page claims SOC 2 Type II and ISO 27001, offers a data protection agreement, and does not claim HIPAA coverage or a BAA (S77). A Lovable-hosted application holding PHI would therefore breach ADR-0006, which permits PHI only in a BAA-covered configuration.

The backend question is different. A model writing code is a productivity decision with a review consequence, not a data-flow decision, provided it is never given production access.

## Decision

1. **Lovable generates the GUI; GCP serves it.** Generated React/TypeScript is exported and committed to this repository, reviewed as unreviewed code, and deployed on the BAA-covered GCP stack. Lovable does not host anything that holds PHI, and never receives a database connection.
2. **Claude is the main backend implementer**, working in pull requests. It holds no production credentials, no production database connection and no merge authority.
3. **The owner is the merge authority.** Required checks and one human approval; a model may open and review a PR, never approve or merge one.
4. **AI may not decide care, capacity, restriction, incident reportability, or rule activation**, and may not process PHI outside a BAA-covered configuration. It may suggest; a human confirms, and the confirmation is recorded.
5. **AI-written code gets no discount.** Same tests, same review, same gates. The reviewer additionally asks what the model was told, because the characteristic failure is confident code that never considered the tenant boundary.
6. **If AI output influences something a regulator could ask about, record the model, version, prompt reference and human decision.**
7. **Pipeline evidence is part of the product.** Signed artefacts, Workload Identity Federation instead of static keys, migration gates and deploy approvals are the same discipline the product sells to agencies.

## Consequences

- Lovable needs a clean export path into Git (DSO-02). If it cannot provide one, this ADR's boundary fails and the GUI decision reopens.
- The pipeline's remaining stages are specified in [devsecops.md](../devsecops.md) and staged by maturity, not built at once.
- Two third parties now sit in the development path. Neither is permitted in the PHI path until a BAA is verified, which has not been done (DSO-06).
- ADR-0005 remains accepted but is narrowed by this one: prototypes are still the limit of what Lovable may host.
