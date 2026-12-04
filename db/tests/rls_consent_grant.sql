-- Tests for 0003_consent_grant.sql.
-- Run with: psql -v ON_ERROR_STOP=1 -f db/tests/rls_consent_grant.sql
--
-- Numbered C-01..C-12 to avoid colliding with the T-xx threats in
-- docs/quality/tenancy-isolation-tests.md. Every test either passes or raises.
--
-- The point of C-07 and C-08 together: the schema must allow recording a
-- guardian's consent over a refusal, because that is a real and defensible
-- decision someone made. It must not allow recording a guardian's consent with
-- no evidence at all. Those are different rules, and a naive CHECK constraint
-- would confuse them.

\set ON_ERROR_STOP on

INSERT INTO tenant (id, legal_name, mode, region) VALUES
  ('11111111-1111-4111-8111-111111111111', 'Agency A (synthetic)', 'POOLED', 'us-east1'),
  ('22222222-2222-4222-8222-222222222222', 'Agency B (synthetic)', 'POOLED', 'us-east1')
ON CONFLICT DO NOTHING;

BEGIN;
SET LOCAL row_security = off;
INSERT INTO person (id, tenant_id, legal_name, date_of_birth) VALUES
  ('aaaaaaaa-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 'Person A (synthetic)', '1990-01-01'),
  ('bbbbbbbb-0000-4000-8000-000000000001', '22222222-2222-4222-8222-222222222222', 'Person B (synthetic)', '1991-01-01')
ON CONFLICT DO NOTHING;

-- Two grants for tenant A and one for tenant B, seeded as superuser.
INSERT INTO consent_grant
  (id, tenant_id, subject_person_id, scope_type, scope_ref, granter_kind,
   capacity_basis, assent, status, effective_from, evidence_ref)
VALUES
  ('c0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'aaaaaaaa-0000-4000-8000-000000000001', 'GOAL',
   '90000000-0000-4000-8000-000000000001', 'SELF',
   'Person grants for themself', 'GIVEN', 'GRANTED', '2026-01-01', NULL),
  ('c0000000-0000-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111',
   'aaaaaaaa-0000-4000-8000-000000000001', 'DATA_SHARING',
   '90000000-0000-4000-8000-000000000002', 'GUARDIAN',
   'Article 81 guardian, order on file', 'REFUSED', 'GRANTED', '2026-02-01', 'court-order-2026-014'),
  ('c0000000-0000-4000-8000-000000000003', '22222222-2222-4222-8222-222222222222',
   'bbbbbbbb-0000-4000-8000-000000000001', 'TREATMENT',
   '90000000-0000-4000-8000-000000000003', 'SELF',
   'Person grants for themself', 'GIVEN', 'GRANTED', '2026-01-15', NULL)
ON CONFLICT DO NOTHING;
COMMIT;

-- C-01: a tenant sees only its own grants
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE total int; other int;
BEGIN
  SELECT count(*) INTO total FROM consent_grant;
  SELECT count(*) INTO other FROM consent_grant
   WHERE tenant_id = '22222222-2222-4222-8222-222222222222';
  IF total <> 2 THEN RAISE EXCEPTION 'C-01: expected 2 visible rows, saw %', total; END IF;
  IF other <> 0 THEN RAISE EXCEPTION 'C-01: saw % rows of another tenant', other; END IF;
END $$;
ROLLBACK;

-- C-02: no tenant context means no rows and no writes
BEGIN;
SET LOCAL ROLE app_rw;
DO $$
DECLARE total int; wrote boolean := false;
BEGIN
  SELECT count(*) INTO total FROM consent_grant;
  IF total <> 0 THEN RAISE EXCEPTION 'C-02: expected 0 rows without context, saw %', total; END IF;

  BEGIN
    INSERT INTO consent_grant
      (tenant_id, subject_person_id, scope_type, scope_ref, granter_kind,
       capacity_basis, assent, status, effective_from)
    VALUES ('11111111-1111-4111-8111-111111111111',
            'aaaaaaaa-0000-4000-8000-000000000001', 'GOAL',
            '90000000-0000-4000-8000-000000000010', 'SELF',
            'no context', 'GIVEN', 'PROPOSED', '2026-03-01');
    wrote := true;
  EXCEPTION WHEN OTHERS THEN wrote := false;
  END;

  IF wrote THEN RAISE EXCEPTION 'C-02: insert succeeded without tenant context'; END IF;
END $$;
ROLLBACK;

-- C-03: a tenant cannot write a grant into another tenant
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE wrote boolean := false;
BEGIN
  BEGIN
    INSERT INTO consent_grant
      (tenant_id, subject_person_id, scope_type, scope_ref, granter_kind,
       capacity_basis, assent, status, effective_from)
    VALUES ('22222222-2222-4222-8222-222222222222',
            'bbbbbbbb-0000-4000-8000-000000000001', 'GOAL',
            '90000000-0000-4000-8000-000000000011', 'SELF',
            'cross-tenant attempt', 'GIVEN', 'PROPOSED', '2026-03-01');
    wrote := true;
  EXCEPTION WHEN OTHERS THEN wrote := false;
  END;
  IF wrote THEN RAISE EXCEPTION 'C-03: cross-tenant insert succeeded'; END IF;
END $$;
ROLLBACK;

-- C-04: tenant_id is immutable
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE moved boolean := false;
BEGIN
  BEGIN
    UPDATE consent_grant SET tenant_id = '22222222-2222-4222-8222-222222222222'
     WHERE id = 'c0000000-0000-4000-8000-000000000001';
    moved := true;
  EXCEPTION WHEN OTHERS THEN moved := false;
  END;
  IF moved THEN RAISE EXCEPTION 'C-04: tenant_id was changed'; END IF;
END $$;
ROLLBACK;

-- C-05: scope is write-once. A grant for this goal cannot become a grant for
-- another goal; a new grant supersedes it.
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE moved boolean := false;
BEGIN
  BEGIN
    UPDATE consent_grant SET scope_ref = '90000000-0000-4000-8000-000000000099'
     WHERE id = 'c0000000-0000-4000-8000-000000000001';
    moved := true;
  EXCEPTION WHEN OTHERS THEN moved := false;
  END;
  IF moved THEN RAISE EXCEPTION 'C-05: scope_ref was changed in place'; END IF;
END $$;
ROLLBACK;

-- C-06: a guardian's GRANTED consent without evidence is refused
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE wrote boolean := false;
BEGIN
  BEGIN
    INSERT INTO consent_grant
      (tenant_id, subject_person_id, scope_type, scope_ref, granter_kind,
       capacity_basis, assent, status, effective_from, evidence_ref)
    VALUES ('11111111-1111-4111-8111-111111111111',
            'aaaaaaaa-0000-4000-8000-000000000001', 'RESTRICTION',
            '90000000-0000-4000-8000-000000000020', 'GUARDIAN',
            'asserted, nothing on file', 'ABSENT', 'GRANTED', '2026-03-01', NULL);
    wrote := true;
  EXCEPTION WHEN OTHERS THEN wrote := false;
  END;
  IF wrote THEN RAISE EXCEPTION 'C-06: guardian grant stored with no evidence'; END IF;
END $$;
ROLLBACK;

-- C-07: self-consent needs no form. The rule is scoped to third parties.
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE wrote boolean := false;
BEGIN
  BEGIN
    INSERT INTO consent_grant
      (tenant_id, subject_person_id, scope_type, scope_ref, granter_kind,
       capacity_basis, assent, status, effective_from, evidence_ref)
    VALUES ('11111111-1111-4111-8111-111111111111',
            'aaaaaaaa-0000-4000-8000-000000000001', 'SUPPORT_ACTIVITY',
            '90000000-0000-4000-8000-000000000021', 'SELF',
            'person chose this', 'GIVEN', 'GRANTED', '2026-03-01', NULL);
    wrote := true;
  EXCEPTION WHEN OTHERS THEN wrote := false;
  END;
  IF NOT wrote THEN RAISE EXCEPTION 'C-07: self-consent was refused without evidence'; END IF;
END $$;
ROLLBACK;

-- C-08: guardian consent over a refusal is storable. The product must not
-- block recording a disputed decision, and must not hide it either.
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE wrote boolean := false; a text;
BEGIN
  BEGIN
    INSERT INTO consent_grant
      (tenant_id, subject_person_id, scope_type, scope_ref, granter_kind,
       capacity_basis, assent, status, effective_from, evidence_ref)
    VALUES ('11111111-1111-4111-8111-111111111111',
            'aaaaaaaa-0000-4000-8000-000000000001', 'TREATMENT',
            '90000000-0000-4000-8000-000000000022', 'GUARDIAN',
            'guardian order on file', 'REFUSED', 'GRANTED', '2026-03-01',
            'court-order-2026-014');
    wrote := true;
  EXCEPTION WHEN OTHERS THEN wrote := false;
  END;
  IF NOT wrote THEN RAISE EXCEPTION 'C-08: could not store consent over a refusal'; END IF;

  SELECT assent INTO a FROM consent_grant
   WHERE scope_ref = '90000000-0000-4000-8000-000000000022';
  IF a <> 'REFUSED' THEN RAISE EXCEPTION 'C-08: assent was lost, saw %', a; END IF;
END $$;
ROLLBACK;

-- C-09: status only moves forward. A refused grant is not quietly granted.
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE moved boolean := false;
BEGIN
  BEGIN
    UPDATE consent_grant SET status = 'REFUSED'
     WHERE id = 'c0000000-0000-4000-8000-000000000001';
    UPDATE consent_grant SET status = 'GRANTED'
     WHERE id = 'c0000000-0000-4000-8000-000000000001';
    moved := true;
  EXCEPTION WHEN OTHERS THEN moved := false;
  END;
  IF moved THEN RAISE EXCEPTION 'C-09: illegal transition was allowed'; END IF;
END $$;
ROLLBACK;

-- C-10: withdrawal keeps the row, stamps the time, and stays visible
BEGIN;
SET LOCAL ROLE app_rw;
SELECT set_config('app.tenant_id', '11111111-1111-4111-8111-111111111111', true);
DO $$
DECLARE stamp timestamptz; n int;
BEGIN
  UPDATE consent_grant
     SET status = 'WITHDRAWN', withdrawal_reason = 'person changed their mind'
   WHERE id = 'c0000000-0000-4000-8000-000000000001';

  SELECT withdrawn_at INTO stamp FROM consent_grant
   WHERE id = 'c0000000-0000-4000-8000-000000000001';
  IF stamp IS NULL THEN RAISE EXCEPTION 'C-10: withdrawn_at was not stamped'; END IF;

  SELECT count(*) INTO n FROM consent_grant WHERE id = 'c0000000-0000-4000-8000-000000000001';
  IF n <> 1 THEN RAISE EXCEPTION 'C-10: withdrawn grant disappeared'; END IF;
END $$;
ROLLBACK;

-- C-11: the application cannot delete a consent record
DO $$
BEGIN
  IF has_table_privilege('app_rw', 'consent_grant', 'DELETE') THEN
    RAISE EXCEPTION 'C-11: app_rw can DELETE consent_grant';
  END IF;
END $$;

-- C-12: RLS is enabled and forced. A policy that is only enabled is a policy
-- the owner ignores.
DO $$
DECLARE r bool; f bool;
BEGIN
  SELECT relrowsecurity, relforcerowsecurity INTO r, f
    FROM pg_class WHERE oid = 'consent_grant'::regclass;
  IF NOT r THEN RAISE EXCEPTION 'C-12: RLS not enabled on consent_grant'; END IF;
  IF NOT f THEN RAISE EXCEPTION 'C-12: RLS not forced on consent_grant'; END IF;
END $$;

\echo 'Consent grant tests passed'
