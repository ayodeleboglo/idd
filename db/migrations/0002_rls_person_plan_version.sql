-- 0002_rls_person_plan_version.sql
--
-- Row-level security for the two tables that carry the most sensitive facts:
-- person (who someone is) and plan_version (what staff were told to do).
--
-- Requires 0001 to have created the tables. Runs as the schema owner (migrator),
-- never as the application role: a migration that cannot create policies is not
-- a migration, and an application that can is a privilege escalation waiting to
-- happen.
--
-- Idempotent by intent. Re-running must not fail and must not widen access.

BEGIN;

-- ---------------------------------------------------------------------------
-- Roles
--
-- In production these are created by the bootstrap, not by a migration. They are
-- guarded here so that a fresh database and a test harness behave identically.
-- app_rw deliberately has no BYPASSRLS: the whole design depends on that.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_rw') THEN
    CREATE ROLE app_rw NOLOGIN NOBYPASSRLS;
  END IF;
END $$;

-- Defensive: if someone granted BYPASSRLS to the application role in a panic,
-- this migration takes it back rather than trusting the grant.
ALTER ROLE app_rw NOBYPASSRLS;

-- ---------------------------------------------------------------------------
-- Tenant immutability
--
-- INV-05. A row may not move between agencies, ever. Enforced here rather than
-- in application code because the failure is silent and irreversible.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION enforce_tenant_immutable()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.tenant_id IS DISTINCT FROM OLD.tenant_id THEN
    RAISE EXCEPTION 'tenant_id is immutable on %', TG_TABLE_NAME
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

-- ---------------------------------------------------------------------------
-- person
-- ---------------------------------------------------------------------------
ALTER TABLE person ENABLE ROW LEVEL SECURITY;
ALTER TABLE person FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation ON person;
CREATE POLICY tenant_isolation ON person
  FOR ALL
  TO app_rw
  USING (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

DROP TRIGGER IF EXISTS person_tenant_immutable ON person;
CREATE TRIGGER person_tenant_immutable
  BEFORE UPDATE ON person
  FOR EACH ROW EXECUTE FUNCTION enforce_tenant_immutable();

-- ---------------------------------------------------------------------------
-- plan_version
--
-- Two rules, both from INV-01/INV-02:
--   1. Only a DRAFT may be edited or deleted.
--   2. A DRAFT may move to IN_FORCE, SUPERSEDED or WITHDRAWN; anything already
--      in force is frozen, because staff followed it and a regulator will ask
--      what it said.
-- ---------------------------------------------------------------------------
ALTER TABLE plan_version ENABLE ROW LEVEL SECURITY;
ALTER TABLE plan_version FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation ON plan_version;
CREATE POLICY tenant_isolation ON plan_version
  FOR ALL
  TO app_rw
  USING (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

DROP TRIGGER IF EXISTS plan_version_tenant_immutable ON plan_version;
CREATE TRIGGER plan_version_tenant_immutable
  BEFORE UPDATE ON plan_version
  FOR EACH ROW EXECUTE FUNCTION enforce_tenant_immutable();

CREATE OR REPLACE FUNCTION guard_plan_version()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF OLD.status <> 'DRAFT' THEN
      RAISE EXCEPTION 'cannot delete a plan version with status %', OLD.status
        USING ERRCODE = 'check_violation';
    END IF;
    RETURN OLD;
  END IF;

  -- Once out of DRAFT, the row is a record of what was in force, not a working copy.
  IF OLD.status <> 'DRAFT' THEN
    RAISE EXCEPTION 'plan_version % is immutable (status %)', OLD.id, OLD.status
      USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS plan_version_guard ON plan_version;
CREATE TRIGGER plan_version_guard
  BEFORE UPDATE OR DELETE ON plan_version
  FOR EACH ROW EXECUTE FUNCTION guard_plan_version();

-- ---------------------------------------------------------------------------
-- Grants
--
-- Least privilege, stated so that a later GRANT is a visible diff rather than a
-- habit. No DELETE anywhere: incidents and plans are not tidy-up candidates.
-- ---------------------------------------------------------------------------
REVOKE ALL ON TABLE person, plan_version FROM PUBLIC;
GRANT SELECT, INSERT, UPDATE ON TABLE person TO app_rw;
GRANT SELECT, INSERT, UPDATE ON TABLE plan_version TO app_rw;
REVOKE DELETE ON TABLE person, plan_version FROM app_rw;

COMMIT;

-- ---------------------------------------------------------------------------
-- Verification (run by hand or by db/tests/rls_person_plan_version.sql)
--
--   SELECT relname, relrowsecurity, relforcerowsecurity
--     FROM pg_class WHERE relname IN ('person','plan_version');
--
-- Expect true, true for both. Then, as app_rw with app.tenant_id set to one
-- tenant, a SELECT must return zero rows belonging to the other.
-- ---------------------------------------------------------------------------
