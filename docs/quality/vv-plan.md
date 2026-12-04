# Verification and Validation Plan

> **Status: planned.** Nothing in this document is being executed yet: there is no code. It exists so that the first code is written against a stated V&V position rather than retrofitted with one.

## 1. Scope and vocabulary

Two words that are routinely conflated, and the distinction matters here:

- **Verification** — did we build the thing right? Does the system meet its specified requirements? Answerable by test, inspection, analysis.
- **Validation** — did we build the right thing? Does a DSP actually get clarity at shift start, does QA actually meet the deadline? Not answerable by unit tests.

A design can pass every verification and still be useless. This plan therefore has both.

## 2. Integrity levels (risk-based depth)

Borrowed from IEEE 1012 and GAMP-style risk-based validation: test depth is proportional to harm, not uniform.

| Level | Definition | Examples here | Required V&V |
|---|---|---|---|
| **V-1 Critical** | Failure can cause physical harm or a regulatory breach | Incident capture and filing, plan version immutability, authorization/consent gates, medication read-only safety data (allergy, diet texture), audit trail | Full: unit + integration + rule tests + negative tests + independent review + manual procedure test + evidence retained |
| **V-2 High** | Failure causes wrong decisions or lost service | Task generation from plans, behaviour data, notifications, access control | Unit + integration + rule tests + peer review |
| **V-3 Medium** | Failure causes rework or poor experience | Scheduling, reporting views, search | Unit + integration |
| **V-4 Low** | Cosmetic, non-clinical | Formatting, admin settings | Unit or inspection |

The level is recorded per requirement in the SysML model's `verification` attribute, and the matrix carries the test column.

## 3. Verification methods (ISO/IEC/IEEE 29148 / 15288)

| Method | Used for | Example |
|---|---|---|
| **Inspection** | Documents, model consistency, rule citations | Reading `rules/NY` against sources before activation |
| **Analysis** | Properties not directly testable | Deadline arithmetic across time zones and DST |
| **Demonstration** | Capability exists | Fourth jurisdiction added by configuration only (REQ-009) |
| **Test** | Specified behaviour under controlled conditions | Incident persisted before validation (REQ-004 E-2) |

Each requirement states its method. "Test" without a test ID is a promise, not a plan.

## 4. Verification matrix

The single traceability chain is:

```
regulation (source register)
  -> requirement (REQ-### in SysML)
    -> design element (ooad.md, component or class)
      -> rule (rules/<XX>/*.yaml, when applicable)
        -> test (ID)
          -> result (evidence, once tests exist)
```

CI already checks the middle of this chain: `scripts/validate_rules.py` fails a rule whose requirement ID is not in the model, and fails an active rule citing an unverified source. The test-ID link is currently manual and is the next thing to automate ([regression-strategy.md](regression-strategy.md)).

## 5. Validation activities

Verification does not answer whether the product is usable by a DSP at 6am with gloves on.

| Activity | When | Participants | Pass condition |
|---|---|---|---|
| Shift-context walkthrough | Before build | 2 DSPs, 1 supervisor | They can answer "what do I need to know about this person" from one screen, unprompted |
| Task-completion timing | Each UI increment | 2 DSPs | Routine note under 90 seconds (QO-3) |
| Incident scenario drill | Before incident module ships | DSP, supervisor, QA | A reportable incident reaches a filing, with deadline met, without the tester asking how |
| Failure-mode walkthrough | Before pilot | QA and compliance | Agreement that a missed deadline is visible and escalated, not silent |
| Rule review with compliance owner | Each rule set version | Named regulatory owner | Written approval; unverified sources cannot activate |

**A validation activity that no DSP attends is not validation.** Recording this now because it is the most likely thing to be skipped under time pressure.

## 6. Environments and the PHI boundary

| Environment | Data | Purpose |
|---|---|---|
| Local | Synthetic only | Development |
| CI | Synthetic only | Automated verification and regression |
| Staging | Synthetic only | Integration, filing-adapter dry runs, demonstrations |
| Production | Real PHI | Live service, under a signed BAA |

**No PHI in any non-production environment.** Not for a demo, not for a "quick check", not anonymised-in-a-hurry. Synthetic fixtures are generated, and the CI job in `model-validate.yml` scans fixture paths for obvious personal-data markers as a cheap backstop, not a guarantee.

## 7. Evidence and records

For V-1 and V-2 requirements, retain: the requirement ID, the test that verifies it, the result, the date, and for rule activation the regulatory owner's approval. Evidence lives in the repository or in CI logs, not in a personal drive.

A regulator or auditor asking "how do you know this works" should get a chain, not an assurance.

## 8. Third-party and generated code

Lovable-generated UI, scaffolding from templates, and AI-assisted code are **third-party code**: they carry no verification by default and no warranty.

- Generated code is reviewed like a contractor's submission, not accepted because it runs.
- Any component touching V-1 behaviour is rewritten or fully tested; it is not accepted on the strength of a demo.
- A generated UI must not talk to a database directly. It talks to the API, so the rule engine and access control stay in the path ([ADR-0005](../architecture/adr/0005-lovable-frontend.md)).
- Attribution: note in the pull request when code was generated and by which tool.

## 9. Defect and independence position

- **Independence** (IEEE 1012): the author of a requirement should not be the only verifier of it. Today the author is one person, so the honest position is **low independence**, mitigated by outside review ([docs/reviews/](../reviews/)) and by test automation. This is recorded rather than glossed: it is a real limitation of a single-person project, and it is why the review handoff exists.
- **Defects**: once code exists, a defect log records origin (review / test / production / regulator finding). QO-6 cannot be measured without it.

## 10. Open items

| ID | Item | Blocks |
|---|---|---|
| V-01 | Test management approach: where test IDs live and how CI links them to requirements | Automating the matrix |
| V-02 | Decide whether a formal test plan per release is required, or a single rolling plan | Release readiness definition |
| V-03 | Independent review of V-1 rule logic by someone other than the author | Honest independence claim |
| V-04 | Synthetic data generator design (people, plans, incidents with no real-world derivation) | Any test with realistic shape |
