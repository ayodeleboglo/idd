# ADR-0005: Lovable for the GUI, scoped to prototype and non-PHI

- **Status:** Accepted; scoped further by [ADR-0009](0009-toolchain-and-ai-boundaries.md) (Lovable generates the GUI, GCP hosts it) (provisional)
- **Date:** 2026-12-04
- **Deciders:** Owner
- **Related:** [ADR-0004](0004-modular-monolith.md), [ADR-0006](0006-hosting-and-phi-boundary.md), [../../quality/vv-plan.md](../../quality/vv-plan.md#8-third-party-and-generated-code)

## Context

There is no design team and no front-end code. The GUI is where adoption is won or lost: a DSP documents on a phone, often one-handed, sometimes with poor connectivity. Building a design system from scratch before validating the workflow would be the expensive way to be wrong.

Lovable is a generative UI tool: describe a screen, get a React application. It is fast for exploring layout, interaction and information hierarchy. It is also a third party with no agreement covering protected health information, and its default output typically assumes a hosted backend (commonly Supabase) rather than an existing API.

That default is the danger. If the generated app is allowed to own its own database, the product acquires a second source of truth, and the rule engine — the whole point of the architecture — is bypassed. Incident obligations would live in a generated screen instead of the rule base.

## Decision

Use Lovable for **UI prototyping and design exploration only**, against synthetic data. Constraints:

1. **No PHI in Lovable, ever.** No real person, family member or staff data, no real incident narrative, even in a demo.
2. **No direct database from the browser.** Generated UI calls this project's API. The rule engine and access control stay in the request path.
3. **Generated code is third-party code.** It is reviewed, tested and attributed like a contractor's submission; it is never accepted because the demo worked (see [V&V §8](../../quality/vv-plan.md#8-third-party-and-generated-code)).
4. **Prototype, then port.** A validated prototype informs the production front end; it is not promoted to production by changing a URL.
5. **Production front end does not depend on Lovable at runtime.** If the vendor disappears, the product still builds.

## Options considered and rejected

| Option | Why rejected |
|---|---|
| Lovable as the production front end, with its default backend | Creates a second source of truth and bypasses the rule engine; also places PHI with a vendor that offers no BAA |
| Hand-build the UI from the start | Slow way to discover that the shift-context screen was the wrong idea |
| No GUI until the domain is complete | Guarantees a data model shaped by convenience rather than by how a shift actually runs |
| Server-rendered admin only | A DSP needs an offline-capable mobile client; an admin console is not a substitute |

## Consequences

- **Good:** cheap, fast feedback on the screen that decides adoption. Design risk is retired before the expensive build.
- **Good:** the API boundary gets exercised early, which surfaces access-control and rule-evaluation design problems while they are cheap.
- **Bad:** generated components carry unknown quality; some will be discarded. Budget for that rather than pretending otherwise.
- **Bad:** vendor lock-in pressure is real. Mitigation: keep the prototype disposable and the domain in this repository.
- **Bad:** a Lovable preview URL is public by default in many setups. That is why the no-PHI rule is absolute rather than advisory.

## Review trigger

Revisit when the first real UI is built: if the prototype's components are being copied wholesale into production, this decision has quietly changed and should be re-recorded rather than assumed.
