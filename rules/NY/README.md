# New York (OPWDD)

| Rule set | Status | Note |
|---|---|---|
| [`incident.rules.yaml`](incident.rules.yaml) | draft, inert | Every rule is draft: the Part 624 deadline is unconfirmed and the IRMA filing mechanism is undecided |

Do not set `status: active` on any rule here until:

1. The cited provision is read, not inferred, and its `verification` is raised from `unverified`.
2. The notification deadline is confirmed with the agency's compliance team (open item O-02 in [ooad.md](../../docs/architecture/ooad.md#10-open-items)).
3. A named regulatory owner is recorded in [../README.md](../README.md).
4. The filing mechanism (assisted entry vs API to IRMA) is decided (open item O-05).
