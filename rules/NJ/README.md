# New Jersey (DDD)

Researched 2026-12-04. **No rules written yet** — the research is good enough to specify against, not yet good enough to activate rules.

## What the research established

Sources S30–S44 in [docs/architecture/sources.md](../../docs/architecture/sources.md).

| Obligation | Detail | Source |
|---|---|---|
| Report all incidents | Provider staff must report within the jurisdiction's timeframes; failure to report is an offence under Stephen Komninos' Law | S31, S35 |
| Level-based deadlines | A+ immediate; A by close of business, next day if night/holiday/weekend; B per the jurisdiction's clock | S32, S33 |
| Guardian notification | In person or by phone within two hours of all incidents | S32, S35 |
| Emergency | Call 911 for a life-threatening emergency (Danielle's Law) | S32 |
| Abuse, neglect, exploitation | Notify DDD by telephone immediately; hotline 1-800-832-9173 | S32, S35 |
| Filing channel | Initial reports to ORM via DDD UpDoc; follow-ups to NJIRMS where the agency has access, otherwise UpDoc | S30, S36, S37 |
| Deaths | Reportable under Administrative Order 2:05 via code DT101, same business day | S39 |
| Routing | Reports go to one of four ORM sub-units, assigned by county of occurrence and supervising entity | S32, S44 |
| Procedure manual | N.J.A.C. 10:44A-2.2 requires documented reporting and investigation procedures, with contacts posted | S34 |

This is structurally different from New York, not merely different in values: different level taxonomy, different routing, different channels, and a two-hour guardian clock that New York does not impose in the same form. That is the strongest evidence in this project for the rule-base design ([ADR-0001](../../docs/architecture/adr/0001-rule-based-architecture.md)).

## Blockers before any NJ rule becomes active

1. **Level B clock is contradictory at source.** S32 says "by the following day after the incident occurs"; S33 says "within 24 hours of learning of the incident". Different clocks produce different deadlines. Needs DDD clarification or a documented reading by the agency compliance team. Recorded as requirement clause L-3 in [the SysML model](../../model/sysml/idd-platform.sysml).
2. **No filing API is documented.** UpDoc and NJIRMS appear to be web uploads. The design assumes assisted filing (prepare, guide, confirm, record reference) until an API is confirmed. See REQ-012.
3. **County routing is agency configuration**, not something to infer. The system must be told which ORM sub-unit applies, per setting type.
4. **No named regulatory owner** for NJ yet (see [../README.md](../README.md)).
5. **Licensing standard beyond 10:44A** (for example day habilitation under 10:44B/10:44C) not read.

## Planned rule IDs

`NJ-INC-001` level and deadline · `NJ-INC-002` two-hour guardian notice · `NJ-INC-003` emergency escalation · `NJ-INC-004` abuse hotline call · `NJ-INC-005` filing channel · `NJ-INC-006` death reporting. None written; each needs the blockers above cleared first.
