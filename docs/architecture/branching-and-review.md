# Branching, review and who is allowed to judge

> **Status:** implemented 2026-12-04. Branch protection, CODEOWNERS, Dependabot and push protection are configured on `main`. The LLM reviewer roles below are a recommendation, not a configured gate.

## 1. Correcting the mental model

The picture in the question — each tool has its own branch, and another tool is the gatekeeper — is a common one and it is worth replacing, because it would produce a strange repository.

- **Branches belong to changes, not to tools.** A branch is one unit of work: "add consent grant migration", "fix notification deadline". If Lovable had a branch and Claude had a branch, you would get two long-lived branches that drift, conflict and cannot be reviewed independently. What actually happens: whoever makes a change — human, Claude, Lovable export — gets a short-lived branch per change.
- **The gatekeeper is not a model.** It is required status checks plus a human approval. A model can comment on a pull request; it cannot approve one, and it cannot merge one.
- **Workflows do not gate merges by themselves.** GitHub Actions runs checks. Branch protection decides which checks must pass before the merge button works. CODEOWNERS decides whose review is requested and, with protection on, whose approval is required. Three different mechanisms, often confused for one.

The result is a chain, not a hierarchy:

```mermaid
flowchart LR
    A[Change: human, Claude or Lovable export] --> B[Short-lived branch]
    B --> C[Pull request]
    C --> D{Required checks}
    D -- fail --> B
    D -- pass --> E{CODEOWNERS review}
    E -- changes requested --> B
    E -- approved --> F[Merge to main]
    F --> G[Deploy to staging]
    G --> H{Manual approval}
    H --> I[Production]
```

## 2. What is configured on `main`

| Control | Setting | Why |
|---|---|---|
| Pull request required | Yes | No direct pushes, no drive-by edits to rules or migrations |
| Required approvals | 1 | A second pair of eyes, once there is a second person |
| Code owner review | Required | The owner is the code owner for every path (`.github/CODEOWNERS`) |
| Dismiss stale approvals | Yes | A push after approval invalidates it |
| Require conversation resolution | Yes | An unanswered review comment blocks the merge |
| Required checks | `CI Complete`, `Security Scan Complete`, `Rules and models`, `Migrations and RLS assertions` | Aggregates rather than twenty individual jobs: fewer settings to drift |
| Force pushes and deletions | Blocked | History is evidence |
| Admin enforcement | **Off, deliberately** | With one human, enforced admin rules would make the repository unmaintainable. This is the honest solo compromise, and it is the first thing to turn on when a second reviewer exists |
| Secret scanning push protection | On | A credential is blocked at push time, which is the only moment it can be stopped |
| Dependabot alerts and version updates | On, weekly, grouped | Updates that nobody reads are theatre; grouping keeps them reviewable |

**The solo caveat, stated plainly.** Approval requires someone other than the author. With one account, a required approval cannot be satisfied, so admin bypass remains available. That means the approval rule currently protects against a future collaborator or a compromised token, not against the owner. It becomes real the day a second reviewer is added — and that is a good reason to add one before the first agency, not after.

**Path filters matter here.** `db.yml` and `model-validate.yml` used to run only when their paths changed. A required check that never runs leaves the pull request pending forever, so both now run on every pull request. That is why the filters were removed, and it is worth remembering before adding one back.

## 3. Which LLM should judge

The short answer: **not the one that wrote it, and not as the only gate.** A model reviewing its own output shares its blind spots and defends its own choices; the useful signal comes from a different family, prompted adversarially, on a change that deterministic checks have already passed.

| Artifact | Author | Reviewer | Why this pairing |
|---|---|---|---|
| Backend code, migrations | Claude | GPT-class model (Codex, or a GPT review action) | Different training and different failure modes; strongest at reading code cold and spotting the missed tenant predicate |
| Models and docs consistency | Claude or human | Gemini-class model | Large context suits SysML, VDML, the matrix and the ADRs at once, which is exactly where drift hides |
| Security and RLS adversarial review | Any | Any model with an explicit attacker prompt, plus a human | Ask it to break isolation, not to approve the design; rotate the model between rounds |
| Regulatory reading | Human-led | Any model, first pass only | Useful at finding the instrument and quoting the clause; never at setting a rule's status |
| Final approval | — | Human only | A model approving a merge is a control that cannot be audited or held accountable |

Rules for using a model as reviewer, learned the hard way in this repository:

1. **Deterministic gates come first.** Tests, CodeQL, the RLS suite and the source checker catch more than a reviewer model, and they catch it the same way every time.
2. **A model's review is advisory.** It comments; it does not approve, merge or close. If a model's comment is wrong, a human says so in the thread.
3. **Calibrate before trusting.** Seed five known defects — a missing tenant predicate, a `WITH CHECK` that permits cross-tenant writes, a rule citing an unregistered source, a migration that drops a policy, a plan approval that does not freeze the version — and measure whether the reviewer finds them. A reviewer that misses the tenant leak is not a reviewer, it is a rubber stamp with an API key.
4. **Independence is a property of the process, not the vendor.** Two models from the same family reviewing each other is weaker than one model plus a human who reads carefully.
5. **Say which model reviewed.** A review comment signed "reviewed by X" is evidence; an unattributed "LGTM" is not.

## 4. What this changes for the tools

- **Claude** opens pull requests against short-lived branches. Never pushes to `main`, never merges.
- **Lovable** generates components; the export arrives as a pull request like any other code, reviewed as unreviewed code ([ADR-0009](adr/0009-toolchain-and-ai-boundaries.md)).
- **The owner** is the only approver and merger today, with the admin-bypass caveat above.

## 5. Open items

| ID | Item |
|---|---|
| BR-01 | No second reviewer exists, so required approval is currently bypassable by the owner. Add one before the first agency |
| BR-02 | Reviewer calibration (five seeded defects) has not been run against any model |
| BR-03 | Required checks cover four aggregates; a new workflow is not automatically required, and will not be until someone adds it |
| BR-04 | Dependabot's terraform entry pointed at `/infra/terraform`, which contains no `.tf` files; the first run failed with "No files found". Now one entry per environment. Re-check after the next run rather than assuming the fix worked |
