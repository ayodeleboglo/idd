# Lovable export review

> **Status: not tested.** There is no Lovable account, workspace or export available in this environment, so no generated screen has been produced or inspected. What exists is the protocol and a harness that runs the moment someone exports one screen. Nothing here is evidence that Lovable's export is clean — the opposite: the question is open.

## Why this matters more than it looks

ADR-0009 makes Lovable a code generator, not a host, because its security page claims SOC 2 and ISO 27001 but not HIPAA or a BAA (S77). That decision holds only if generated code can leave Lovable cleanly and be reviewed and deployed like any other code. If the export is a screenshot, a hosted preview, or a bundle that only works inside Lovable Cloud, the boundary collapses and the GUI decision reopens (DSO-02).

So this is not a formality about tidiness. It is the load-bearing assumption of the toolchain.

## The test, when a Lovable workspace exists

1. Build one real screen, not a demo: the DSP shift view, because it is the screen with the most permission surface (person, plan version, tasks, incident entry).
2. Export it into a branch — GitHub sync if available, otherwise the ZIP download.
3. Run `scripts/check_generated_ui.sh <export-dir>`.
4. Read the diff against what was asked for, and answer the five questions below.
5. Record the result in this file, including what was bad.

## What "clean" means

| Question | Fails if |
|---|---|
| Does it build outside Lovable? | It needs a Lovable runtime, a hosted API, or a proprietary import to compile |
| Is the code reviewable? | One 4,000-line generated file, or minified output with no source |
| Does it hold secrets or a database connection? | Any key, service-role token, or connection string in the bundle |
| Does it know about tenancy and permission? | It fetches without an auth header, hardcodes a tenant, or renders fields the role should not see |
| Is it accessible enough to pilot? | No labels, no focus states, colour-only status |

## The five questions, answered by the diff rather than by the tool

1. **What did it assume about the API?** Generated screens usually invent an endpoint and a response shape. Does it match the contract in `ooad-l4.md`, or does it need the backend rewritten around it? The second is the expensive failure.
2. **Where does authorisation live?** If the screen decides what to hide, that is a suggestion, not a control. The API must enforce; the screen must not be the only place a field is hidden.
3. **What is hardcoded?** Names, tenant ids, facility ids, statuses. Generated UI loves literal status strings; the rule set owns those.
4. **What is the state model?** Does it treat an incident as a form submission, or as a record with a lifecycle? A generated form will happily let a user "delete" an incident.
5. **What is the dependency weight?** A screen that pulls forty packages for a table costs review time and supply-chain surface for years.

## Harness, and what it actually proved

`scripts/check_generated_ui.sh` checks the mechanical failures: credential-shaped strings, database URLs, hardcoded tenant ids, absolute fetch URLs, placeholder personal data, and raw HTML injection.

It was tested against two seeded directories in `/tmp`, not against Lovable:

- A deliberately bad sample with a fake key, a hardcoded tenant and a raw HTML sink: **blocked**, exit 1. The first version missed the key because the pattern did not allow hyphens in `sk-live-...`; the harness needed its own review, which is the point.
- A clean sample: **passed**, exit 0.

That proves the harness works on code shaped like generated UI. It proves nothing about Lovable.

## What to send

One exported screen, plus one sentence on how it was exported. That is enough to answer DSO-02. If the answer is "it cannot be exported except as a hosted app", that is a finding, and it is better to have it now than after the GUI is built.
