-- 0003_consent_grant.sql
--
-- WHY THIS EXISTS:
-- Approval.basis recorded that *someone* agreed, not what they agreed to. That
-- is how a whole plan gets implemented on the strength of one guardian's
-- signature. A grant is scoped: this goal, this treatment, this activity, this
-- recipient, from this date, on this basis, with this assent.
--
-- WHAT THIS DOES NOT DO:
-- It does not decide capacity, and it does not decide which domains a guardian
-- may decide. Both are legal questions that vary by jurisdiction and live in
-- the rule sets (ADR-0001). This table records assertions, not verdicts.
--
-- SCOPE_REF IS POLYMORPHIC, AND HAS NO FOREIGN KEY:
-- A grant points at a goal, a treatment, a task definition or an external
-- recipient, which live in different aggregates. The reference is enforced in
-- the service and covered by tests. This is the only deliberate exception to
-- the composite-FK rule in this schema (ooad.md §4.4).

BEGIN;

-- Application role: created in 0002 if it did not exist, asserted again here so
-- this migration fails loudly rather than silently granting to nobody.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_rw') THEN
    RAISE EXCEPTION 'app_rw must exist before 0003 (run 0002 first)';
  END IF;
END $$;

CREATE TABLE consent_grant (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id         uuid NOT NULL REFERENCES tenant (id),
  subject_person_id uuid NOT NULL,

  scope_type        text NOT NULL
                    CHECK (scope_type IN ('GOAL','TREATMENT','SUPPORT_ACTIVITY','DATA_SHARING','RESTRICTION')),
  scope_ref         uuid NOT NULL,

  granter_kind      text NOT NULL
                    CHECK (granter_kind IN ('SELF','GUARDIAN','COMMITTEE','COURT','EMERGENCY')),
  granter_ref       uuid,
  capacity_basis    text NOT NULL,

  assent            text NOT NULL
                    CHECK (assent IN ('GIVEN','ABSENT','REFUSED','NOT_OBTAINED')),
  status            text NOT NULL DEFAULT 'PROPOSED'
                    CHECK (status IN ('PROPOSED','GRANTED','REFUSED','WITHDRAWN','EXPIRED')),

  effective_from    date NOT NULL,
  effective_to      date,
  evidence_ref      text,

  granted_at        timestamptz,
  withdrawn_at      timestamptz,
  withdrawal_reason text,

  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),

  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, subject_person_id) REFERENCES person (tenant_id, id),
  CONSTRAINT consent_grant_effective_range
    CHECK (effective_to IS NULL OR effective_to >= effective_from)
);

CREATE INDEX consent_grant_subject_idx ON consent_grant (tenant_id, subject_person_id);
CREATE INDEX consent_grant_scope_idx   ON consent_grant (tenant_id, scope_type, scope_ref);

-- Tenant immutability, reusing the function defined in 0002.
DROP TRIGGER IF EXISTS consent_grant_tenant_immutable ON consent_grant;
CREATE TRIGGER consent_grant_tenant_immutable
  BEFORE UPDATE ON consent_grant
  FOR EACH ROW EXECUTE FUNCTION enforce_tenant_immutable();

-- Lifecycle guard. A grant is evidence, so most of it is write-once: the
-- subject, the scope and who granted it never change after insert. What changes
-- is status, and only forward. A withdrawn grant keeps its row.
CREATE OR REPLACE FUNCTION guard_consent_grant() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    -- A third party asserting authority must point at something a human can
    -- inspect. Self-consent needs no form; a guardian's consent without
    -- evidence is exactly the record an inspection will ask for.
    IF NEW.granter_kind <> 'SELF' AND NEW.status = 'GRANTED'
       AND NEW.evidence_ref IS NULL THEN
      RAISE EXCEPTION 'consent_grant: GRANTED by % requires evidence_ref', NEW.granter_kind;
    END IF;

    IF NEW.status = 'GRANTED' AND NEW.granted_at IS NULL THEN
      NEW.granted_at := now();
    END IF;
    IF NEW.status = 'WITHDRAWN' THEN
      RAISE EXCEPTION 'consent_grant: insert with status WITHDRAWN; insert then withdraw';
    END IF;
    RETURN NEW;
  END IF;

  -- UPDATE
  IF NEW.tenant_id         IS DISTINCT FROM OLD.tenant_id
     OR NEW.subject_person_id IS DISTINCT FROM OLD.subject_person_id
     OR NEW.scope_type       IS DISTINCT FROM OLD.scope_type
     OR NEW.scope_ref        IS DISTINCT FROM OLD.scope_ref
     OR NEW.granter_kind     IS DISTINCT FROM OLD.granter_kind
     OR NEW.capacity_basis   IS DISTINCT FROM OLD.capacity_basis THEN
    RAISE EXCEPTION 'consent_grant: scope, subject and basis are immutable; supersede the grant instead';
  END IF;

  IF NEW.status IS DISTINCT FROM OLD.status THEN
    IF NOT (
         (OLD.status = 'PROPOSED'  AND NEW.status IN ('GRANTED','REFUSED','WITHDRAWN'))
      OR (OLD.status = 'GRANTED'   AND NEW.status IN ('WITHDRAWN','EXPIRED'))
    ) THEN
      RAISE EXCEPTION 'consent_grant: illegal transition % -> %', OLD.status, NEW.status;
    END IF;

    IF NEW.status = 'GRANTED' AND NEW.granted_at IS NULL THEN
      NEW.granted_at := now();
    END IF;
    IF NEW.status = 'WITHDRAWN' AND NEW.withdrawn_at IS NULL THEN
      NEW.withdrawn_at := now();
    END IF;
  END IF;

  NEW.updated_at := now();
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS consent_grant_guard ON consent_grant;
CREATE TRIGGER consent_grant_guard
  BEFORE INSERT OR UPDATE ON consent_grant
  FOR EACH ROW EXECUTE FUNCTION guard_consent_grant();

-- Tenancy: same pattern as 0002, and FORCE is not optional. Without FORCE the
-- owner silently bypasses every policy below.
ALTER TABLE consent_grant ENABLE ROW LEVEL SECURITY;
ALTER TABLE consent_grant FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation ON consent_grant;
CREATE POLICY tenant_isolation ON consent_grant
  USING (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

-- Least privilege: read, propose, and move a grant through its lifecycle.
-- Deleting a consent record is not an application operation.
GRANT SELECT, INSERT, UPDATE ON consent_grant TO app_rw;
REVOKE DELETE ON consent_grant FROM app_rw;

COMMIT;
