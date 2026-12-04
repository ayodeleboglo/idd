#!/usr/bin/env python3
"""Validate jurisdiction rule sets against the schema and the traceability rules.

Checks, in order:
  1. Every YAML file under rules/ (except rules/schema/) validates against
     rules/schema/rule.schema.json.
  2. Every rule's requirement IDs exist in model/sysml/idd-platform.sysml.
  3. Every active rule cites only verified/identified sources, and carries no
     placeholder deadline ("TBD").
  4. Rule IDs are unique across all rule sets.
  5. A rule set marked active names an owner.

Exit code 1 on any failure, so CI blocks the merge.

Usage:
    python3 scripts/validate_rules.py            # validate everything under rules/
    python3 scripts/validate_rules.py rules/NY   # validate one jurisdiction
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

try:
    import yaml
    from jsonschema import Draft202012Validator
except ImportError:  # pragma: no cover
    sys.exit("Missing dependencies. Run: python3 -m pip install --user jsonschema pyyaml")

ROOT = Path(__file__).resolve().parent.parent
SCHEMA_PATH = ROOT / "rules" / "schema" / "rule.schema.json"
SYSML_PATH = ROOT / "model" / "sysml" / "idd-platform.sysml"


def load_schema() -> dict:
    return json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))


def known_requirements() -> set[str]:
    """Requirement IDs declared in the SysML model. Missing model file is fatal."""
    if not SYSML_PATH.exists():
        raise SystemExit(f"SysML model not found: {SYSML_PATH}")
    text = SYSML_PATH.read_text(encoding="utf-8")
    ids = set(re.findall(r'"(REQ-\d{3})"', text))
    if not ids:
        raise SystemExit("No REQ-### ids found in the SysML model")
    return ids


def rule_files(targets: list[str]) -> list[Path]:
    if not targets:
        base = ROOT / "rules"
        return sorted(p for p in base.rglob("*.yaml") if "schema" not in p.parts)
    files: list[Path] = []
    for t in targets:
        p = (ROOT / t) if not Path(t).is_absolute() else Path(t)
        files.extend(sorted(p.rglob("*.yaml")) if p.is_dir() else [p])
    return files


def main(argv: list[str]) -> int:
    schema = load_schema()
    validator = Draft202012Validator(schema)
    reqs = known_requirements()

    files = rule_files(argv)
    if not files:
        print("No rule files found.")
        return 0

    failures: list[str] = []
    seen_rule_ids: dict[str, str] = {}
    counts = {"files": 0, "rules": 0, "active": 0, "draft": 0}

    for path in files:
        try:
            rel = path.relative_to(ROOT)
        except ValueError:
            rel = path  # ad-hoc file outside the repo (used by the negative test)
        counts["files"] += 1
        try:
            doc = yaml.safe_load(path.read_text(encoding="utf-8"))
        except yaml.YAMLError as exc:
            failures.append(f"{rel}: YAML parse error: {exc}")
            continue

        errors = sorted(validator.iter_errors(doc), key=lambda e: list(e.path))
        for err in errors:
            where = "/".join(str(x) for x in err.path) or "<root>"
            failures.append(f"{rel}: schema: {where}: {err.message}")
        if errors:
            continue

        ruleset = doc["ruleset"]
        owner = (ruleset.get("owner") or "").strip().lower()
        if ruleset["status"] == "active" and owner in ("", "unassigned", "tbd"):
            failures.append(f"{rel}: ruleset is active but has no named owner")

        for rule in ruleset["rules"]:
            counts["rules"] += 1
            counts["active" if rule["status"] == "active" else "draft"] += 1

            rid = rule["id"]
            if rid in seen_rule_ids:
                failures.append(f"{rel}: duplicate rule id {rid} (also in {seen_rule_ids[rid]})")
            seen_rule_ids[rid] = str(rel)

            for req in rule["requirements"]:
                if req not in reqs:
                    failures.append(f"{rel}: {rid}: requirement {req} not declared in the SysML model")

            if rule["status"] == "active":
                for src in rule["sources"]:
                    if src["verification"] == "unverified":
                        failures.append(
                            f"{rel}: {rid}: active rule cites an unverified source "
                            f"({src['citation']})"
                        )
                for action in rule["then"]:
                    deadline = action.get("deadline")
                    if deadline is not None and str(deadline).strip().upper() == "TBD":
                        failures.append(
                            f"{rel}: {rid}: active rule has a placeholder deadline"
                        )

    print(f"Checked {counts['files']} file(s): {counts['rules']} rules "
          f"({counts['active']} active, {counts['draft']} not active)")
    if failures:
        print("\nFAIL")
        for f in failures:
            print(f"  - {f}")
        return 1
    print("OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
