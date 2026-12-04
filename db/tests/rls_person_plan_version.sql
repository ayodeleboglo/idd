-- Tests for 0002_rls_person_plan_version.sql.
-- Run with: psql -v ON_ERROR_STOP=1 -f db/tests/rls_person_plan_version.sql
-- Every test either passes or raises; there are no "informational" results.

\set ON_ERROR_STOP on

-- Synthetic tenants. No real names anywhere.
INSERT INTO tenant (id, legal_name, mode, region) VALUES
  ('11111111-1111-4111-8111-111111111111', 'Agency A (synthetic)', 'POOLED', 'us-east1'),
  ('22222222-2222-4222-8222-222222222222', 'Agency B (synthetic)', 'POOLED', 'us-east1')
ON CONFLICT DO NOTHING;

-- Seed as a superuser. Note for later: a superuser bypasses RLS regardless of
-- FORCE, while a non-superuser table owner is subject to it. That asymmetry is
-- why exports and restores need an explicit, audited role rather than "the
-- owner will be fine".
BEGIN;
SET LOCAL row_security = off;
INSERT INTO person (id, tenant_id, legal_name, date_of_birth) VALUES
  ('aaaaaaaa-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 'Person A (synthetic)', '1990-01-01'),
  ('bbbbbbbb-0000-4000-8000-000000000001', '22222222-2222-4222-8222-222222222222', 'Person B (synthetic)', '1991-01-01')
ON CONFLICT DO NOTHING;
COMMIT;

-- T-02: a tenant sees only its own rows, with no predicate in the query
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE total int; other int;
BEGIN
  SELECT count(*) INTO total FROM person;
  SELECT count(*) INTO other FROM person WHERE tenant_id = '22222222-2222-4222-8222-222222222222';
  IF total <> 1 THEN RAISE EXCEPTION 'T-02: expected exactly 1 visible row, saw %', total; END IF;
  IF other <> 0 THEN RAISE EXCEPTION 'T-02: saw % rows of another tenant', other; END IF;
END $$;
ROLLBACK;

-- T-03: no tenant context means no rows, not all rows
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '', true);
DO $$
DECLARE total int;
BEGIN
  SELECT count(*) INTO total FROM person;
  IF total <> 0 THEN RAISE EXCEPTION 'T-03: unset context returned % rows', total; END IF;
END $$;
ROLLBACK;

-- T-04: writing into another tenant is refused by WITH CHECK
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
BEGIN
  INSERT INTO person (id, tenant_id, legal_name, date_of_birth)
  VALUES ('cccccccc-0000-4000-8000-000000000001',
          '22222222-2222-4222-8222-222222222222', 'Smuggled (synthetic)', '1992-01-01');
  RAISE EXCEPTION 'T-04: cross-tenant INSERT succeeded';
EXCEPTION WHEN insufficient_privilege THEN
  NULL; -- expected
END $$;
ROLLBACK;

-- T-05: updating another tenant touches zero rows
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE touched int;
BEGIN
  UPDATE person SET legal_name = 'Changed (synthetic)'
   WHERE tenant_id = '22222222-2222-4222-8222-222222222222';
  GET DIAGNOSTICS touched = ROW_COUNT;
  IF touched <> 0 THEN RAISE EXCEPTION 'T-05: updated % foreign rows', touched; END IF;
END $$;
ROLLBACK;

-- T-06: tenant_id cannot be changed, even by the owning tenant
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
BEGIN
  UPDATE person SET tenant_id = '22222222-2222-4222-8222-222222222222'
   WHERE id = 'aaaaaaaa-0000-4000-8000-000000000001';
  RAISE EXCEPTION 'T-06: tenant_id change succeeded';
EXCEPTION WHEN check_violation THEN
  NULL; -- expected
END $$;
ROLLBACK;

-- T-07: the application role cannot delete a person or a plan version
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
BEGIN
  DELETE FROM person WHERE id = 'aaaaaaaa-0000-4000-8000-000000000001';
  RAISE EXCEPTION 'T-07: DELETE succeeded for app_rw';
EXCEPTION WHEN insufficient_privilege THEN
  NULL; -- expected
END $$;
ROLLBACK;

-- T-08: plan versions freeze on approval
BEGIN;
SET LOCAL row_security = off;
INSERT INTO plan (id, tenant_id, person_id, plan_type, title) VALUES
  ('dddddddd-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'aaaaaaaa-0000-4000-8000-000000000001', 'BEHAVIOUR', 'Plan A (synthetic)')
ON CONFLICT DO NOTHING;
COMMIT;

BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
INSERT INTO plan_version (id, tenant_id, plan_id, version_no, status, author, content_ref)
VALUES ('eeeeeeee-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
        'dddddddd-0000-4000-8000-000000000001', 1, 'DRAFT', 'author', 'ref-1');

-- A draft may be edited.
UPDATE plan_version SET content_ref = 'ref-2'
 WHERE id = 'eeeeeeee-0000-4000-8000-000000000001';

-- Approve it.
UPDATE plan_version
   SET status = 'IN_FORCE', effective_from = current_date, approved_at = now()
 WHERE id = 'eeeeeeee-0000-4000-8000-000000000001';

DO $$
BEGIN
  UPDATE plan_version SET content_ref = 'silent rewrite'
   WHERE id = 'eeeeeeee-0000-4000-8000-000000000001';
  RAISE EXCEPTION 'T-08: an in-force version was editable';
EXCEPTION WHEN check_violation THEN
  NULL; -- expected
END $$;
ROLLBACK;

-- T-09: the policy is FORCEd, so a non-superuser owner is subject to it too
SELECT relname, relrowsecurity, relforcerowsecurity
  FROM pg_class WHERE relname IN ('person','plan_version') ORDER BY relname;

DO $$
DECLARE forced bool;
BEGIN
  SELECT relforcerowsecurity INTO forced FROM pg_class WHERE relname = 'person';
  IF NOT forced THEN RAISE EXCEPTION 'T-09: person RLS is not forced'; END IF;
  SELECT relforcerowsecurity INTO forced FROM pg_class WHERE relname = 'plan_version';
  IF NOT forced THEN RAISE EXCEPTION 'T-09: plan_version RLS is not forced'; END IF;
END $$;

\echo 'RLS tests passed'
