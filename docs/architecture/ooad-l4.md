# OOAD Level 4: operations, invariants, schema and contracts

> **Status:** design-level detail, no code. This file exists because [ooad.md](ooad.md) stops at class relationships and responsibilities — enough to argue about, not enough to build or test against. L4 means: what each aggregate allows, what the database refuses, what the API promises, and what an error means.
>
> **Assumption:** "L4" here is operation-and-schema detail, the level below the component view. [enterprise-architecture.md](enterprise-architecture.md) §0 defines the ladder and states where it stops. ADR-0002 still applies: SysML text is the requirements source, this is the design beneath it.

## 1. Aggregates and their invariants

An invariant is only real if something enforces it. The "enforced by" column is the honest part: a rule in a document enforces nothing.

| ID | Invariant | Enforced by | Consequence if only in code |
|---|---|---|---|
| INV-01 | An approved `PlanVersion` is immutable; content changes create a new version | `REVOKE UPDATE` on approved rows plus a `BEFORE UPDATE` trigger | A retroactive edit erases what staff actually followed |
| INV-02 | At most one `PlanVersion` is in force per plan at any instant | Partial unique index on `(plan_id)` where `status = 'IN_FORCE'` | Two checklists for one person, staff follow either |
| INV-03 | An `Incident` is persisted before any rule evaluation | Transaction ordering in `IncidentService.capture`; test asserts row exists when rules throw | A safety report lost to a validation error |
| INV-04 | `AuditEntry` is append-only | No `UPDATE`/`DELETE` grant to the app role; trigger rejects both | An auditable system that can be quietly edited |
| INV-05 | `tenant_id` never changes on an existing row | `BEFORE UPDATE` trigger raising on change | A record can migrate between agencies |
| INV-06 | A `RegulatoryFiling` requires a completed `IncidentReview` | FK to review plus `CHECK (review_id IS NOT NULL)` | Filing without review, or review invented to allow filing |
| INV-07 | Notification `due_at` is computed from the rule set version in force at capture and that version is stored | `notification_task.rule_set_version` non-null | Recomputing after a rule change silently moves a deadline |
| INV-08 | Incidents are never soft-deleted | No delete path in the repository; `deleted_at` absent from the table | A "deleted" incident that still happened |
| INV-09 | Every `Person` has at least one `JurisdictionBinding` | Deferred constraint at commit, or creation inside the same transaction | A person with no rules applied |
| INV-10 | An `Approval` records a basis (own consent, supported decision, guardian, committee) | `approval.basis NOT NULL` | Consent asserted without a basis |
| INV-11 | A `TaskInstance` belongs to the shift's tenant and the plan version that generated it | Composite FK `(tenant_id, plan_version_id)` | Checklist item from a superseded plan |
| INV-12 | Every tenant-owned table has `FORCE ROW LEVEL SECURITY` | Schema conformance test L0 ([tenancy-isolation-tests.md](../quality/tenancy-isolation-tests.md)) | Owner bypasses isolation |
| INV-13 | A consent grant's subject, scope and basis never change after insert; a change of mind is a new grant or a withdrawal | `guard_consent_grant()` raises; `updated_at` bumped | IN PLACE EDIT; a rewrite of history |
| INV-14 | A third party's `GRANTED` consent carries inspectable evidence; self-consent does not need a form | `guard_consent_grant()` raises when `granter_kind <> 'SELF'` and `evidence_ref` is null | Guardian authority with nothing behind it |

## 2. Operations

Signatures are language-neutral on purpose; the Python implementation should keep these names so the traceability table stays true.

### 2.1 Incident aggregate

| Operation | Preconditions | Effects | Authorisation |
|---|---|---|---|
| `capture(draft) → Incident` | Actor has shift or staff relationship to person in tenant | Row created `SUBMITTED`, audit entry, outbox event; **no rule call before commit** | Any staff in tenant |
| `evaluate(incidentId, ruleSetVersion) → ObligationSet` | Incident exists and is submitted | Level, obligations, `reportable` cache, notification tasks | System |
| `review(incidentId, level, rationale, actor) → IncidentReview` | Incident submitted; actor is supervisor or compliance | Review row, possible level change, audit, recompute obligations | Supervisor, compliance |
| `file(incidentId, channel, reference) → RegulatoryFiling` | Review exists and is complete | Filing row, status transitions, audit | Compliance |
| `recordRejection(filingId, reason)` | Filing exists | Status `REJECTED`, obligation re-opened | Compliance |
| `close(incidentId, reason)` | All obligations terminal | Status `CLOSED`, audit | Compliance |

`capture` never calls the rule engine inside the same transaction that writes the incident. It commits first, then evaluates; a rule crash must not roll back a safety report. That is INV-03 expressed as an operation.

### 2.2 Plan aggregate

| Operation | Preconditions | Effects | Authorisation |
|---|---|---|---|
| `draft(planId) → PlanVersion` | Plan exists in tenant | New version `DRAFT`, previous untouched | Clinician, coordinator |
| `setGoals(versionId, goals)` | Version is `DRAFT` | Goals replaced wholesale, never patched across versions | Clinician |
| `recordApproval(versionId, basis, actor, decidedOn)` | Version is `DRAFT`; basis valid for decision area | Approval row | Approver with authority |
| `approve(versionId, effectiveFrom)` | Approval exists; effective date not in the past beyond policy | Status `IN_FORCE`, prior version `SUPERSEDED`, tasks projected | Approver |
| `supersede(versionId, reason)` | Version in force | Status `SUPERSEDED`, new version required | Approver |
| `projectTasks(versionId) → TaskInstance[]` | Version in force | Task instances for future shifts | System |

### 2.3 Person, shift and documentation

| Operation | Preconditions | Effects |
|---|---|---|
| `createPerson(minimumFields)` | Tenant context | Person plus at least one jurisdiction binding, same transaction |
| `recordDecisionSupport(personId, area, basis, from, to)` | Person exists | `SupportRelationship` row |
| `startShift(shiftId, actor)` | Actor assigned | Shift acknowledgement, audit |
| `completeTask(taskInstanceId, outcome, note?)` | Instance belongs to open shift | Outcome, audit, exception if required field missing |
| `recordObservation(personId, behaviourId, value, at)` | Behaviour definition exists in tenant | Data point with operational definition reference |
| `closeShift(shiftId)` | No required task open, or exceptions recorded | Shift closed, billing-relevant facts emitted |

## 3. Physical schema

PostgreSQL 16. Every tenant-owned table carries `tenant_id`, RLS enabled and forced ([ADR-0007](adr/0007-tenancy-model.md)). Six core tables are specified in full; the pattern applies to all nineteen entities.

**The migrations are the source of truth, not this section.** `db/migrations/0002` and `0003` have been executed and tested; the DDL below is the design view and may drift. Where they disagree, the migration wins and this section gets fixed. `consent_grant` (0003) is deliberately not duplicated here.

```sql
CREATE TABLE tenant (
  id            uuid PRIMARY KEY,
  legal_name    text NOT NULL,
  mode          text NOT NULL CHECK (mode IN ('POOLED','SILO')),
  region        text NOT NULL,
  created_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE person (
  id            uuid PRIMARY KEY,
  tenant_id     uuid NOT NULL REFERENCES tenant (id),
  legal_name    text NOT NULL,
  preferred_name text,
  date_of_birth date NOT NULL,
  pronouns      text,
  communication_needs text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id)            -- enables composite FKs that carry tenant
);
CREATE INDEX ON person (tenant_id);

CREATE TABLE plan (
  id            uuid PRIMARY KEY,
  tenant_id     uuid NOT NULL REFERENCES tenant (id),
  person_id     uuid NOT NULL,
  plan_type     text NOT NULL,
  title         text NOT NULL,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, person_id) REFERENCES person (tenant_id, id)
);

CREATE TABLE plan_version (
  id            uuid PRIMARY KEY,
  tenant_id     uuid NOT NULL REFERENCES tenant (id),
  plan_id       uuid NOT NULL,
  version_no    integer NOT NULL CHECK (version_no > 0),
  status        text NOT NULL CHECK (status IN ('DRAFT','IN_FORCE','SUPERSEDED','WITHDRAWN')),
  effective_from date,
  author        text NOT NULL,
  content_ref   text NOT NULL,
  approved_at   timestamptz,
  created_at    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id),
  UNIQUE (plan_id, version_no),
  FOREIGN KEY (tenant_id, plan_id) REFERENCES plan (tenant_id, id),
  CHECK (status <> 'IN_FORCE' OR effective_from IS NOT NULL),
  CHECK (status <> 'IN_FORCE' OR approved_at IS NOT NULL)
);

-- INV-02: one version in force per plan
CREATE UNIQUE INDEX one_in_force_per_plan
  ON plan_version (plan_id) WHERE status = 'IN_FORCE';

CREATE TABLE incident (
  id            uuid PRIMARY KEY,
  tenant_id     uuid NOT NULL REFERENCES tenant (id),
  person_id     uuid NOT NULL,
  shift_id      uuid,
  category_code text NOT NULL,
  level         text CHECK (level IN ('L-1','L-2','L-3','L-4')),
  status        text NOT NULL CHECK (status IN ('SUBMITTED','UNDER_REVIEW','FILING','CLOSED')),
  occurred_at   timestamptz NOT NULL,
  location      text,
  narrative     text NOT NULL,
  reportable    boolean,              -- cached evaluation, not the authority
  rule_set_version text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, person_id) REFERENCES person (tenant_id, id)
);
-- A future occurred_at is rejected by the service layer and a trigger, not by a
-- CHECK constraint: now() is not immutable and PostgreSQL refuses it there.
-- Writing the constraint anyway is a favourite way to make a schema look
-- rigorous while failing to apply.

CREATE TABLE regulatory_filing (
  id            uuid PRIMARY KEY,
  tenant_id     uuid NOT NULL REFERENCES tenant (id),
  incident_id   uuid NOT NULL,
  review_id     uuid NOT NULL,
  target_system text NOT NULL,
  status        text NOT NULL CHECK (status IN ('PENDING','SUBMITTED','REJECTED','ACCEPTED')),
  reference     text,
  filed_at      timestamptz,
  created_at    timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (tenant_id, incident_id) REFERENCES incident (tenant_id, id),
  CHECK (status <> 'SUBMITTED' OR filed_at IS NOT NULL)
);
-- review_id is NOT NULL and carries a composite FK to incident_review (tenant_id, id);
-- that table's DDL follows the identical pattern and is omitted here for length,
-- not because it may be skipped.

CREATE TABLE audit_entry (
  id            bigserial PRIMARY KEY,
  tenant_id     uuid NOT NULL REFERENCES tenant (id),
  actor         text NOT NULL,
  action        text NOT NULL,
  record_type   text NOT NULL,
  record_id     uuid,
  before        jsonb,
  after         jsonb,
  reason        text,
  at            timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON audit_entry (tenant_id, at DESC);
CREATE INDEX ON audit_entry (record_type, record_id);
```

Three schema decisions worth defending:

- **`UNIQUE (tenant_id, id)` everywhere**, so every foreign key can carry the tenant. A cross-tenant reference then fails at the database, not at review (T-05 in the isolation spec).
- **No `deleted_at` on incident or audit.** A "soft delete" of a safety record is a lie with a timestamp.
- **`reportable` is cached, `rule_set_version` is stored.** The first is a query convenience; the second is why a deadline can still be reconstructed after a rule set changes.

### 3.1 Enforcement, not documentation

```sql
ALTER TABLE person ENABLE ROW LEVEL SECURITY;
ALTER TABLE person FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON person
  USING (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

-- INV-01 / INV-04 / INV-05, enforced rather than promised
CREATE FUNCTION reject_mutation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'append-only or immutable row: % on %', TG_OP, TG_TABLE_NAME;
END $$;

CREATE TRIGGER audit_append_only BEFORE UPDATE OR DELETE ON audit_entry
  FOR EACH ROW EXECUTE FUNCTION reject_mutation();

CREATE TRIGGER tenant_id_immutable BEFORE UPDATE ON person
  FOR EACH ROW WHEN (OLD.tenant_id <> NEW.tenant_id)
  EXECUTE FUNCTION reject_mutation();
```

Approved plan versions are protected by withdrawing the privilege rather than by a trigger, because a trigger can be disabled in a migration and a missing grant is louder.

## 4. API contracts

Base path `/v1`. Every request carries a verified token; `tenant_id` comes from the token and never from the body. Errors never include another tenant's data, including in messages.

| Endpoint | Purpose | Success | Failure modes that matter |
|---|---|---|---|
| `POST /incidents` | Capture | `201` incident plus obligations pending | `422` missing fields **with the incident retained**; `409` duplicate idempotency key returns the original |
| `GET /incidents/{id}` | Read one | `200` | `404` for both missing and other-tenant: no existence oracle |
| `GET /incidents` | List | `200` page | `200` empty, never a global list |
| `POST /incidents/{id}/review` | Classify | `201` review | `409` if already reviewed without `override=true` and reason |
| `POST /incidents/{id}/filings` | Record filing | `201` | `409` if no completed review (INV-06) |
| `POST /incidents/{id}/filings/{fid}/rejection` | Record rejection | `200` | re-opens obligation |
| `GET /obligations` | Deadlines for a tenant | `200` | `200` empty when context unset; never cross-tenant |
| `POST /plans/{id}/versions` | Draft | `201` | `409` if a draft exists for the same author and plan |
| `POST /plans/{id}/versions/{vid}/approve` | Approve | `200` | `409` if approval basis missing; `422` if effective date invalid |
| `POST /sync` | Offline batch | `200` per-item results | Partial success is normal; each item is idempotent |

`POST /incidents` accepting `Idempotency-Key` is not polish: a DSP on a flaky connection will retry, and a duplicate incident is a duplicate statutory clock.

### 4.1 Error taxonomy

| Code | Meaning | Client behaviour |
|---|---|---|
| `E-1001` | Required field missing | Show field, keep the record |
| `E-1002` | Unknown category for jurisdiction | Offer the jurisdiction's category list |
| `E-2001` | Not authorised for this person or tenant | No detail, no existence confirmation |
| `E-2002` | Tenant context absent | Fail closed; never default |
| `E-3001` | Invalid state transition | Show current state and allowed next steps |
| `E-3002` | Review required before filing | Link to review |
| `E-4001` | Rule set version unavailable | Capture succeeds; obligations marked `PENDING_RULES`, alerted |
| `E-5001` | Notification channel failed | Retry with backoff; escalate to supervisor at deadline minus margin |

`E-4001` is the important one: if the rule engine is down, incidents still get captured and obligations are visibly pending. A system that refuses capture because rules are unavailable has inverted its priorities.

## 5. Events and queues

Outbox, written in the same transaction as the aggregate change ([ooad §7.3](ooad.md#73-design-patterns-that-earn-their-place)).

| Event | Payload (no narrative, no free text) | Consumer |
|---|---|---|
| `incident.captured` | incident id, tenant, person id, category, occurred_at | rule evaluation |
| `incident.level_changed` | incident id, previous, new, actor | notification recompute |
| `obligation.due` | obligation id, kind, due_at, incident id | notification fan-out |
| `obligation.overdue` | obligation id, minutes late | escalation |
| `filing.recorded` | filing id, channel, status | compliance dashboard |
| `plan.approved` | plan id, version id, effective_from | task projection |

Payloads carry identifiers, never narratives. A queue message with a narrative is a PHI copy in a system that may not be covered — the same reasoning as the push notification rule in [cloud-services.md](cloud-services.md).

## 6. State machine, at transition level

| From | Event | To | Guard | Side effect |
|---|---|---|---|---|
| — | `capture` | `SUBMITTED` | person in tenant; narrative non-empty | audit, outbox |
| `SUBMITTED` | `evaluate` | `SUBMITTED` | rule set available | obligations, level |
| `SUBMITTED` | `review` | `UNDER_REVIEW` | actor is supervisor/compliance | review row |
| `UNDER_REVIEW` | `confirm` | `FILING` | level requires filing | filing obligation |
| `UNDER_REVIEW` | `dismiss` | `CLOSED` | reason recorded; not reportable | audit |
| `FILING` | `file` | `FILING` | review complete | filing row |
| `FILING` | `all_filed` | `CLOSED` | every obligation terminal | audit |
| any | `reclassify` | same | reason required, actor compliance | audit, recompute |

A dismissal without a reason is the single most examined decision in a survey. The guard is not bureaucracy.

## 7. Traceability

| Requirement | Invariant / operation | Test level |
|---|---|---|
| REQ-003 plan version integrity | INV-01, INV-02, `approve` | L1 unit, integration |
| REQ-004 incident capture | INV-03, `capture`, `POST /incidents` | V-1, negative tests |
| REQ-005 scoped access | INV-12, RLS policies | L0-L2 isolation suite |
| REQ-006 audit trail | INV-04, `audit_entry` triggers | audit completeness |
| REQ-010 level classification | `evaluate`, state machine | rule tests |
| REQ-011 notification fan-out | INV-07, `obligation.due` | deadline tests with synthetic clocks |
| REQ-012 filing adapter | INV-06, `file`, rejection path | integration |

## 8. Open items

| ID | Item |
|---|---|
| L4-01 | `shift_id` and `task_instance` DDL deferred until scheduling semantics are settled (open item O-08 affects rule precedence, not this) |
| L4-02 | Whether `audit_entry.before/after` stores full snapshots or diffs: snapshots are simpler and larger, diffs are smaller and reconstruct badly |
| L4-03 | JSONB payload shape for `content_ref` plan content: FHIR-shaped is the target, not yet profiled (O-06) |
| L4-04 | Rate limiting and statement timeouts per tenant, before the first pooled pilot |
