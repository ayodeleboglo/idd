# Regression Strategy

> **Status: planned.** No test suite exists yet. This states what regression must mean before code arrives, because regression scope chosen late is chosen badly.

## 1. What regression means in this product

Two different things get called regression, and conflating them is how compliance defects ship:

1. **Code regression** — a change breaks behaviour that used to work. Standard concern, standard answer: a suite that runs on every pull request.
2. **Rule regression** — a change to a jurisdiction rule set changes an obligation. This is not a normal code change: it can silently alter when a report is due, who is notified, or whether a filing is required. It needs its own suite, its own fixtures, and its own approval.

Most projects test the first and ignore the second. In this product the second is the one that causes regulatory findings.

## 2. Relationship to plan history

Plan versions are immutable ([ADR-0004](../architecture/adr/0004-modular-monolith.md)). That is a regression-testable property, not just a design intention: approving version 3 must not alter version 2, and a note from March must still resolve to the version in force in March. These are tests, not documentation.

## 3. Test levels

| Level | Scope | Runs | Notes |
|---|---|---|---|
| **Unit** | Domain logic, deadline arithmetic, state machine transitions | Every push | Fast; deadline maths tested with a frozen clock, including DST boundaries |
| **Rule tests** | Each rule's `given`/`expect` pairs from its YAML | Every push | Already the schema requirement; the runner does not exist yet |
| **Contract** | Rule set version to engine behaviour; filing adapter to channel | Every push | A new rule set version must not change unrelated obligations |
| **Integration** | API, persistence, audit trail, filing adapters (stubbed) | Every PR | Filing adapters use recorded fixtures, never a live regulator system |
| **UI / end-to-end** | Shift context, incident submission, offline queue | Every PR (smoke), nightly (full) | Lovable-generated UI is included here, not trusted ahead of it |
| **Non-functional** | Access-control negative tests, audit completeness, accessibility | Every PR (access), nightly (rest) | A permission regression is a privacy incident, so it is not nightly-only |

## 4. Golden fixtures

Synthetic, versioned, and jurisdiction-shaped:

- **Jurisdictions**: at least NY and NJ, plus one deliberately minimal fourth jurisdiction used to prove REQ-009 (configuration-only extension).
- **Incidents**: one per level, plus the boundary cases — submitted at 23:58 on a holiday, reclassified upward after review, submitted offline and synced late, submitted with a missing required field.
- **Plans**: a behaviour plan requiring committee approval, a withdrawal-for-safety case, a plan superseded mid-shift.
- **Deadline cases**: the two-hour guardian clock, same-business-day, next-business-day, and the deliberately unresolved NJ Level B clock held in a draft rule so the ambiguity is visible in the suite.

Fixtures are generated and committed as data. No fixture may derive from a real person's record.

## 5. Rule-version regression

Every rule set carries a version and effective dates. A change requires:

1. The rule's own `given`/`expect` tests, including a negative test.
2. A run of the full rule suite for that jurisdiction, because a new rule can change the outcome of an old trigger through ordering or precedence.
3. A check that historical incidents are unaffected: a rule is judged by the version in force on the incident date, so a new version must not retroactively change a closed incident's obligations. This is a specific, testable property and a common way compliance systems go wrong.
4. Approval by the named regulatory owner. CI can prove a rule is sourced; it cannot prove it is correct.

## 6. CI gates

| Gate | Blocking | What it proves |
|---|---|---|
| Lint and build | Yes | Code runs |
| Unit + rule tests | Yes | Behaviour and obligations unchanged |
| Contract tests | Yes | Rule versions do not leak into each other |
| Access-control negative tests | Yes | A role cannot see what it should not |
| Audit completeness | Yes | Every mutation is attributable |
| Accessibility check | Yes on changed UI | WCAG 2.1 AA (NFR-10) |
| Rule schema and traceability | Yes | Already implemented in `model-validate.yml` |
| Full e2e and performance | No (nightly) | Breadth without blocking every PR |

## 7. Flaky tests

A flaky test in a compliance product is worse than a missing test, because it trains people to ignore red. Policy: a flaky test is quarantined within one working day with an issue, and quarantine removes its gate. It is not retried until it passes.

## 8. Coverage

Coverage percentage is not an objective. The objective (QO-1) is that every V-1 requirement has a test that fails when the behaviour breaks. A mutation-style check on deadline arithmetic and state transitions is worth more than 90% line coverage on form handlers.

## 9. What must exist before the first production deployment

1. Unit and rule suites running on every PR, with V-1 requirements covered.
2. Access-control negative tests per role.
3. A demonstrated offline-then-sync incident path, including the duplicate-submission case.
4. Audit-trail tamper test.
5. Plan-version immutability test, including "which version was in force on this date".
6. Filing adapter tests against recorded channel fixtures for at least one jurisdiction.
7. A rollback position: what happens to a rule that was activated wrongly, and how its effect is corrected without rewriting history.
