-- Test fixture: the subset of ooad-l4.md §3 needed to exercise the RLS migration.
-- NOT a production migration. The real 0001 will be generated from the model;
-- this exists so the policy migration can be tested before that lands.

CREATE TABLE tenant (
  id         uuid PRIMARY KEY,
  legal_name text NOT NULL,
  mode       text NOT NULL CHECK (mode IN ('POOLED','SILO')),
  region     text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE person (
  id                  uuid PRIMARY KEY,
  tenant_id           uuid NOT NULL REFERENCES tenant (id),
  legal_name          text NOT NULL,
  preferred_name      text,
  date_of_birth       date NOT NULL,
  pronouns            text,
  communication_needs text,
  created_at          timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id)
);
CREATE INDEX ON person (tenant_id);

CREATE TABLE plan (
  id        uuid PRIMARY KEY,
  tenant_id uuid NOT NULL REFERENCES tenant (id),
  person_id uuid NOT NULL,
  plan_type text NOT NULL,
  title     text NOT NULL,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, person_id) REFERENCES person (tenant_id, id)
);

CREATE TABLE plan_version (
  id             uuid PRIMARY KEY,
  tenant_id      uuid NOT NULL REFERENCES tenant (id),
  plan_id        uuid NOT NULL,
  version_no     integer NOT NULL CHECK (version_no > 0),
  status         text NOT NULL CHECK (status IN ('DRAFT','IN_FORCE','SUPERSEDED','WITHDRAWN')),
  effective_from date,
  author         text NOT NULL,
  content_ref    text NOT NULL,
  approved_at    timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id),
  UNIQUE (plan_id, version_no),
  FOREIGN KEY (tenant_id, plan_id) REFERENCES plan (tenant_id, id),
  CHECK (status <> 'IN_FORCE' OR effective_from IS NOT NULL),
  CHECK (status <> 'IN_FORCE' OR approved_at IS NOT NULL)
);
CREATE UNIQUE INDEX one_in_force_per_plan ON plan_version (plan_id) WHERE status = 'IN_FORCE';
