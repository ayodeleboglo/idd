# Cairn

Cairn is a person-centered support platform for agencies serving people with intellectual and developmental disabilities: plans, shift-level task delivery, documentation, scoped consent, incident capture and regulatory reporting.

**Repository name:** `idd` is the working slug, not the brand. See [ADR-0008](docs/architecture/adr/0008-product-name.md) and [the naming study](docs/product/naming.md).

[![CI](https://github.com/ayodeleboglo/idd/actions/workflows/ci.yml/badge.svg)](https://github.com/ayodeleboglo/idd/actions/workflows/ci.yml)
[![Security Scan](https://github.com/ayodeleboglo/idd/actions/workflows/security.yml/badge.svg)](https://github.com/ayodeleboglo/idd/actions/workflows/security.yml)
[![Model & Rules Validation](https://github.com/ayodeleboglo/idd/actions/workflows/model-validate.yml/badge.svg)](https://github.com/ayodeleboglo/idd/actions/workflows/model-validate.yml)

> **Status: design phase.** This repository currently holds architecture, models, rule specifications and the engineering scaffold. No product code, no dataset, no deployment. `src/` is intentionally empty.

---

## What This Is

Direct support professionals (DSPs) carry several plans per person — behavioral, medical, nutritional, psychological, plus a staff action plan — and execute them shift by shift. Today that work is spread across paper checklists, document folders and state portals. This project specifies software that unifies those artifacts around the person, captures documentation and incidents once, and reports to each regulator without re-keying.

The architecture is **rule-based**: a jurisdiction-neutral core plus a versioned rule base per jurisdiction and program, so a new state or country is configuration, not a fork.

**EIHAB Human Services (NY, NJ, PA) is a case study, not a customer, sponsor or design partner.** Nothing here is endorsed by EIHAB, and no EIHAB data is in this repository. See [docs/architecture/sources.md](docs/architecture/sources.md) for what is public, what is inferred, and what is unverified.

---

## Start Here

| If you want to... | Read |
|---|---|
| Understand what is being built and why | [docs/architecture/ooad.md](docs/architecture/ooad.md) |
| See who is affected, and how consent is scoped | [docs/architecture/stakeholders.md](docs/architecture/stakeholders.md) |
| See why the product is not called "idd" | [docs/product/naming.md](docs/product/naming.md) |
| Understand the pipeline and where AI is allowed | [docs/architecture/devsecops.md](docs/architecture/devsecops.md) |
| See the decisions and their rationale | [docs/architecture/adr/](docs/architecture/adr/) |
| Trace regulation to requirement | [docs/compliance/regulatory-matrix.md](docs/compliance/regulatory-matrix.md) |
| Check a source or a claim | [docs/architecture/sources.md](docs/architecture/sources.md) |
| Understand how we build software | [docs/SDLC.md](docs/SDLC.md) |
| Contribute code or docs | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Review the design as an outside model or researcher | [docs/reviews/ai-handoff.md](docs/reviews/ai-handoff.md) |
| Add my own review as a model or outsider | [docs/reviews/contributions/](docs/reviews/contributions/) |
| Understand the engineering and quality standards | [docs/quality/README.md](docs/quality/README.md) |

---

## Quick Start

Documentation work needs nothing installed. To check models and rules locally:

```bash
git clone https://github.com/ayodeleboglo/idd.git
cd idd

# Validate rule files against the JSON Schema (needs python3 + jsonschema)
python3 -m pip install --user jsonschema pyyaml
python3 scripts/validate_rules.py rules/

# Well-formedness check on the VDML exchange file
python3 -c "import xml.dom.minidom,sys; xml.dom.minidom.parse('model/vdml/idd-value-model.xml'); print('XML OK')"

# Full environment bootstrap (when implementation starts)
chmod +x scripts/setup.sh && ./scripts/setup.sh
./scripts/healthcheck.sh
```

New to the project? Read [docs/ONBOARDING.md](docs/ONBOARDING.md) after the architecture index.

---

## Repository Structure

```
.
├── .github/
│   ├── workflows/            # CI, security, and model/rule validation
│   ├── Issue_template/       # Bug, feature, security-finding templates
│   ├── Discussion_template/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── CODEOWNERS
├── docs/
│   ├── SDLC.md               # How we build software
│   ├── ONBOARDING.md         # Start here if you are new
│   ├── SECURITY-RUNBOOK.md   # Dispositioning security findings
│   ├── MIGRATION.md
│   ├── architecture/
│   │   ├── README.md         # Index and reading order
│   │   ├── enterprise-architecture.md  # Ecosystem, capabilities, processes, task detail
│   │   ├── ooad.md           # Object-oriented analysis and design
│   │   ├── ooad-l4.md        # Invariants, operations, schema, API contracts
│   │   ├── sources.md        # Source register with verification status
│   │   ├── cloud-services.md # Managed services, BAA status, cost model by stage
│   │   └── adr/              # Architecture decision records
│   ├── compliance/
│   │   └── regulatory-matrix.md   # Regulation → requirement → rule trace
│   ├── quality/
│   │   ├── README.md         # Standards map: 15288, 12207, 29148, 1012, 29119, 25010
│   │   ├── vv-plan.md        # Verification and validation plan
│   │   ├── tenancy-isolation-tests.md  # Tenant isolation test specification (V-1)
│   │   ├── restore-rehearsal.md        # Cloud SQL restore drill and its checks
│   │   └── regression-strategy.md  # Code and rule regression
│   └── reviews/
│       ├── ai-handoff.md     # Brief for external AI/human reviewers
│       ├── synthesis.md      # Author's synthesis of reviewer responses
│       └── contributions/    # One file per outside review, with a template
├── infra/
│   ├── terraform/            # Cloud SQL module, staging and production environments
│   └── scripts/              # Guarded operational drills (restore rehearsal)
├── db/
│   ├── migrations/           # Versioned schema and RLS migrations
│   └── tests/                # Fixtures and isolation assertions run in CI
├── model/
│   ├── sysml/                # SysML v2 textual requirements model
│   ├── vdml/                 # Value delivery model (illustrative XML)
│   └── uml/                  # UML/XMI exports (empty until tooling added)
├── rules/
│   ├── schema/               # JSON Schema for rule sets
│   ├── NY/  NJ/  PA/         # Jurisdiction rule sets (NJ/PA pending)
│   └── README.md             # Rule authoring and review process
├── scripts/                  # setup, healthcheck, validate_rules
├── src/                      # Product code (empty by design)
├── AGENTS.md                 # Orientation for AI assistants and outside contributors
├── Dockerfile
├── docker-compose.yml
├── CHANGELOG.md
├── CONTRIBUTING.md
└── SECURITY.md
```

**Where things go.** Diagrams and rationale live in `docs/architecture/`, never in chat threads. Anything that encodes a legal obligation lives in `rules/` and must cite its source. Machine models live in `model/` in text form so they diff in review.

---

## Planned Stack

Not yet committed; recorded here so reviews have something concrete to argue with.

| Layer | Choice | Note |
|---|---|---|
| Client (DSP) | Mobile-first PWA, offline queue | Shifts happen in homes and community settings with poor connectivity |
| Client prototypes | Lovable, synthetic data only | Prototype and UX exploration; never PHI, never a direct database ([ADR-0005](docs/architecture/adr/0005-lovable-frontend.md)) |
| Client (admin) | Web app | Supervisors, clinicians, compliance, billing |
| Backend | Modular monolith (Python) | Domain modules, not microservices at this scale |
| Database | PostgreSQL on Cloud SQL, pooled tenancy with row-level security | Versioned plans as immutable rows (ADR-0004); one schema, `tenant_id` everywhere, dedicated database on demand (ADR-0007) |
| Rules | Declarative rule sets in YAML/JSON, versioned | See ADR-0001 and `rules/README.md` |
| Models | SysML v2 text in Git, VDML, UML/XMI | See ADR-0002 |
| Hosting | Google Cloud: Cloud Run, Cloud SQL, Cloud Storage, Cloud Tasks, Identity Platform, KMS, Secret Manager | Free tier for synthetic prototypes only; PHI only on a paid, BAA-covered configuration ([ADR-0006](docs/architecture/adr/0006-hosting-and-phi-boundary.md)). Service list and cost model: [cloud-services.md](docs/architecture/cloud-services.md) |
| Interop | FHIR-shaped data model; claims via clearinghouse later | Design target only |

---

## Boundaries and Non-Goals

- **No real personal data in this repository.** Test fixtures use synthetic people only. A committed incident narrative about a real person is a reportable breach, not a bug.
- **No clinical decision-making by software.** Rules prompt, require and escalate. They never decide care.
- **No "compliance certified" claims.** The regulatory matrix states what is traced to a source and what is still unverified. HIPAA, OPWDD, NJ and PA requirements are legal questions for the agency's compliance team.
- **EIHAB is a case study.** Using a real agency as a scenario is fine; implying endorsement is not.

---

## Contributing and Security

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch naming, commit format and PR expectations. Security policy in [SECURITY.md](SECURITY.md); findings are dispositioned per [docs/SECURITY-RUNBOOK.md](docs/SECURITY-RUNBOOK.md).
