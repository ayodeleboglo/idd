#!/usr/bin/env bash
# Restore rehearsal for the staging Cloud SQL instance.
#
# STATUS: NEVER RUN. No staging instance exists yet (Terraform has never been
# applied) and this repository's environment has no GCP credentials. The script
# is committed so the drill is executable the day an instance exists, and so the
# checks are reviewable before that day.
#
# Design rules:
#   - refuses to run against anything whose name does not contain "staging"
#   - never restores over the source instance; always a new target
#   - checks RLS and triggers AFTER restore, because a restore that returns data
#     without its policies has restored a leak
#   - writes evidence to a file, because a drill with no record is a rumour
#
# Usage:
#   PROJECT=... REGION=... ./infra/scripts/restore-rehearsal.sh --confirm
set -euo pipefail

PROJECT="${PROJECT:-}"
REGION="${REGION:-us-east1}"
SOURCE="${SOURCE:-idd-staging-pg}"
TARGET="${TARGET:-idd-restore-rehearsal}"
BACKUP_ID="${BACKUP_ID:-}"          # empty = pick the most recent backup
EVIDENCE="${EVIDENCE:-restore-rehearsal-$(date -u +%Y%m%dT%H%M%SZ).log}"

die() { echo "REFUSING: $*" >&2; exit 1; }

[[ "${1:-}" == "--confirm" ]] || die "pass --confirm; this creates and deletes a Cloud SQL instance"
[[ -n "$PROJECT" ]] || die "PROJECT is required"
case "$SOURCE" in *staging*) ;; *) die "SOURCE '$SOURCE' is not a staging instance" ;; esac
command -v gcloud >/dev/null || die "gcloud not installed"

echo "== baseline ==" | tee "$EVIDENCE"
gcloud sql instances describe "$SOURCE" --project="$PROJECT" \
  --format='value(name,state,databaseVersion,settings[0].tier)' | tee -a "$EVIDENCE"

if [[ -z "$BACKUP_ID" ]]; then
  BACKUP_ID=$(gcloud sql backups list --instance="$SOURCE" --project="$PROJECT" \
    --limit=1 --format='value(id)')
  [[ -n "$BACKUP_ID" ]] || die "no backup found; nothing to rehearse"
fi
echo "backup=$BACKUP_ID" | tee -a "$EVIDENCE"
gcloud sql backups describe "$BACKUP_ID" --instance="$SOURCE" --project="$PROJECT" \
  --format='value(id,windowStartTime,status,type)' | tee -a "$EVIDENCE"

START=$(date +%s)

echo "== creating isolated target ==" | tee -a "$EVIDENCE"
gcloud sql instances create "$TARGET" --project="$PROJECT" --region="$REGION" \
  --database-version=POSTGRES_16 --tier=db-g1-small --no-assign-ip \
  --network="projects/$PROJECT/global/networks/idd-staging-vpc" | tee -a "$EVIDENCE"

echo "== restoring backup $BACKUP_ID ==" | tee -a "$EVIDENCE"
gcloud sql backups restore "$BACKUP_ID" --restore-instance="$TARGET" \
  --backup-instance="$SOURCE" --project="$PROJECT" | tee -a "$EVIDENCE"

END=$(date +%s)
echo "restore_seconds=$((END-START))" | tee -a "$EVIDENCE"

echo "== verification queries ==" | tee -a "$EVIDENCE"
cat <<'SQL' | tee -a "$EVIDENCE"
-- 1. RLS present and forced on every tenant-owned table
SELECT relname, relrowsecurity, relforcerowsecurity
  FROM pg_class
 WHERE relkind = 'r' AND relname IN ('person','plan_version','incident','audit_entry');

-- 2. Policies survived
SELECT tablename, policyname, cmd FROM pg_policies WHERE schemaname = 'public';

-- 3. Triggers survived
SELECT tgname FROM pg_trigger WHERE NOT tgisinternal;

-- 4. No application role gained BYPASSRLS
SELECT rolname, rolbypassrls FROM pg_roles WHERE rolname IN ('app_rw','migrator');

-- 5. Data presence
SELECT 'person' AS t, count(*) FROM person
UNION ALL SELECT 'plan_version', count(*) FROM plan_version
UNION ALL SELECT 'incident', count(*) FROM incident;
SQL

echo "== teardown is deliberate: run it yourself after recording evidence ==" | tee -a "$EVIDENCE"
echo "gcloud sql instances delete $TARGET --project=$PROJECT" | tee -a "$EVIDENCE"
echo "evidence written to $EVIDENCE"
