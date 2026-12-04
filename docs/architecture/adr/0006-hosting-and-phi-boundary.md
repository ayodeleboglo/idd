# ADR-0006: Hosting, free tiers, and the PHI boundary

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Owner
- **Related:** [ADR-0005](0005-lovable-frontend.md), [ADR-0007](0007-tenancy-model.md), [../cloud-services.md](../cloud-services.md), [../../quality/vv-plan.md](../../quality/vv-plan.md#6-environments-and-the-phi-boundary)

## Context

The intent is to build on Google Cloud's free tier. That is a reasonable way to learn, prototype and demonstrate. It is not a lawful way to hold health data for a covered entity.

Two facts drive this decision:

1. **A business associate agreement is a legal instrument, not a setting.** A HIPAA-covered agency needs a BAA with each vendor that touches PHI, and a BAA covers specific services, not a whole account's behaviour. Google publishes a covered-products list that includes Cloud Run, Cloud SQL, Cloud Storage, Pub/Sub, Cloud KMS, Secret Manager, Cloud Build, Artifact Registry, Cloud Logging, Cloud Monitoring, Cloud Tasks and Identity Platform ([Google HIPAA page](https://cloud.google.com/security/compliance/hipaa/), read 2026-12-04; per-product verification is H-01). Firebase Authentication is **not** on that list — verified by inspection on 2026-12-04, after an earlier secondary report ([issue tracker](https://github.com/markgoho/doula-cloud/issues/30)) that pointed the right way but was not itself evidence. Identity Platform's coverage comes with conditions: no PHI in claims or custom attributes, no PHI from federated providers, no anonymous accounts, and no use of its client SDKs when handling PHI ([covered services terms](https://cloud.google.com/terms/secops/hipaacoveredservices)).
2. **Free tiers are not production.** No SLA, quotas that suspend without warning, no support path, and terms that change. For a system whose failure mode is a missed safeguarding report, "it was free" is not an answer.

   **Correction to an earlier version of this ADR.** I previously implied that BAAs are simply unavailable on free tiers. That is too strong: Google's BAA is account-level over listed products, and the free tier of a listed product is the same product. The rule against PHI on a free-tier stack survives anyway, for four independent reasons: no SLA or support, quota suspension, uncovered neighbours that a prototype stack usually drags in (Firebase Authentication, Lovable previews, third-party email and SMS), and an audit/logging configuration nobody has reviewed yet. The conclusion holds; the reasoning is now accurate.

## Decision

Split the environment by data class, and make the boundary explicit rather than cultural:

| Environment | Data | Hosting | BAA |
|---|---|---|---|
| Local / CI | Synthetic | Local, CI runners | Not applicable |
| Prototype / demo | Synthetic | Lovable preview, GCP free tier | **Not covered — no PHI** |
| Staging | Synthetic | Paid, BAA-covered configuration preferred | Yes, before any PHI |
| Production | Real PHI | Paid, HIPAA-eligible services under a signed BAA | Yes |

Additional rules:

1. **No PHI on a free tier, at any point, for any reason.** Not for a demo to a prospective agency, not for a "small pilot".
2. **Logging and error reporting are part of the boundary.** Request bodies containing narratives must not land in a log service that is not covered; this is a common breach path and is easy to get wrong.
3. **Cost guardrails before scale.** Budget alerts and hard quotas are set before the first real user, because the failure mode of a misconfigured service is a bill, not an error.
4. **Region and residency are configuration, not afterthought.** A jurisdiction may impose residency or disclosure constraints; the deployment must be able to answer "where is this data".
5. **Assisted filing is not an excuse to bypass the boundary.** If a filing channel is a web upload, a human at the agency does that upload. The system prepares and records it; it does not automate a login into a regulator portal from a free-tier service.

## Options considered and rejected

| Option | Why rejected |
|---|---|
| Free tier for production "until there are real users" | The first real user is the person whose data is unprotected; there is no safe grace period |
| One environment for demo and pilot | Guarantees synthetic and real data eventually mix |
| Self-hosted everything to avoid vendor BAAs | Shifts the obligation, does not remove it; a self-hosted stack still needs a covered host and an operating team |
| Defer the decision until build | The data model, logging and auth choices all follow from it; deferring means rework |

## Consequences

- Prototyping stays free and honest, and the production bill is a deliberate, budgeted decision rather than a surprise.
- Some free-tier conveniences (managed auth, managed logging) are unavailable in production as configured, so those integrations need an abstraction seam from the start.
- Requires discipline in reviews: "which environment is this and what data is in it" becomes a standard review question.
- The BAA question is a legal question for the agency, not an engineering one. This ADR states the boundary; it does not decide applicability.

## Open items

| ID | Item |
|---|---|
| H-01 | ~~Confirm against Google's current covered-products list which services are BAA-eligible~~ **Resolved 2026-12-04:** confirmed by inspection; Cloud Run, Cloud SQL, Cloud Storage, Pub/Sub, Cloud Tasks, Cloud Scheduler, Cloud KMS, Secret Manager, Cloud Logging, Cloud Monitoring, Cloud Build, Artifact Registry and Identity Platform are all listed. S63. Firebase Authentication is absent |
| H-02 | ~~Decide the auth approach for production~~ **Resolved 2026-12-04:** Identity Platform is covered and is the choice; Firebase Authentication is not and is rejected. Footnote 22 constraints (no PHI in claims or attributes, no anonymous accounts, no client SDKs for PHI) are binding on the design |
| H-03 | Decide logging and error-reporting services for production, and confirm no narrative content leaves the boundary |
| H-04 | Estimate the real monthly cost of a BAA-covered configuration before committing to it |
