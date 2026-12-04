#!/usr/bin/env bash
# healthcheck.sh — Environment validation
#
# WHY THIS SCRIPT EXISTS:
# Confirms the environment is correctly set up before a developer writes code.
# Run this if CI passes remotely but something fails locally.
# Run this after setting up on a new machine.
#
# EXIT CODES:
# 0 = All checks passed
# 1 = One or more checks failed

set -uo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PASS=0
FAIL=0

ok()   { echo -e "${GREEN}[OK]${NC}   $1";   ((PASS++)); }
fail() { echo -e "${RED}[FAIL]${NC} $1 — $2"; ((FAIL++)); }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

echo ""
echo "Running environment health checks..."
echo ""

# ─────────────────────────────────────────────
# GIT
# ─────────────────────────────────────────────
if command -v git &> /dev/null; then
  ok "Git $(git --version | awk '{print $3}') installed"
else
  fail "Git not found" "Install from https://git-scm.com"
fi

# Pre-commit hook active
if [ -f ".git/hooks/pre-commit" ] && [ -x ".git/hooks/pre-commit" ]; then
  ok "Pre-commit hook active (Gitleaks)"
else
  fail "Pre-commit hook not installed" "Run ./scripts/setup.sh to install it"
fi

# ─────────────────────────────────────────────
# SECURITY TOOLS
# ─────────────────────────────────────────────
if command -v gitleaks &> /dev/null; then
  ok "Gitleaks installed (secrets scanner)"
else
  fail "Gitleaks not installed" "Run ./scripts/setup.sh"
fi

# .gitleaks.toml exists
if [ -f ".gitleaks.toml" ]; then
  ok ".gitleaks.toml configuration present"
else
  fail ".gitleaks.toml missing" "Pull latest from the template repository"
fi

# ─────────────────────────────────────────────
# ENVIRONMENT CONFIGURATION
# ─────────────────────────────────────────────
if [ -f ".env" ]; then
  ok ".env file present"
  # Check that .env is not committed (in .gitignore)
  if git check-ignore -q .env 2>/dev/null; then
    ok ".env is in .gitignore (will not be committed)"
  else
    fail ".env is NOT in .gitignore" "Add .env to .gitignore IMMEDIATELY — risk of secret exposure"
  fi
else
  warn ".env not found — copy from .env.example and fill in values"
fi

if [ -f ".env.example" ]; then
  ok ".env.example present"
else
  warn ".env.example not found — new developers won't know what variables are required"
fi

# ─────────────────────────────────────────────
# DOCKER
# Docker is the primary deployment vehicle. These checks confirm
# the local environment can build and run containers.
# ─────────────────────────────────────────────
if command -v docker &> /dev/null; then
  ok "Docker $(docker --version | awk '{print $3}' | tr -d ',') installed"

  if docker info &> /dev/null 2>&1; then
    ok "Docker daemon is running"
  else
    fail "Docker daemon not running" "Start Docker Desktop or: sudo systemctl start docker"
  fi

  if docker compose version &> /dev/null 2>&1; then
    ok "Docker Compose v2 available"
  else
    fail "Docker Compose v2 not found" "Install Docker Desktop >= 3.6 or docker-compose-plugin"
  fi

  # Validate Dockerfile exists (expected for container-based projects)
  if [ -f "Dockerfile" ]; then
    ok "Dockerfile present"
  else
    warn "Dockerfile not found — expected for container-based projects"
  fi

  # Validate docker-compose.yml exists
  if [ -f "docker-compose.yml" ]; then
    ok "docker-compose.yml present"
  else
    warn "docker-compose.yml not found — expected for local development"
  fi

  # Validate .dockerignore exists (missing this = slow builds + potential secret leaks)
  if [ -f ".dockerignore" ]; then
    ok ".dockerignore present (keeps images lean)"
  else
    fail ".dockerignore missing" "Without it, sensitive files may be sent to the Docker build context"
  fi
else
  fail "Docker not installed" "Install Docker Desktop: https://docs.docker.com/get-docker/"
fi

# ─────────────────────────────────────────────
# PROJECT-SPECIFIC CHECKS
# CUSTOMISE THIS SECTION FOR YOUR STACK
# ─────────────────────────────────────────────

# --- Node.js ---
# if [ -f "package.json" ]; then
#   if command -v node &> /dev/null; then
#     ok "Node.js $(node --version) installed"
#   else
#     fail "Node.js not installed" "Required: $(cat .nvmrc 2>/dev/null || echo 'see package.json engines')"
#   fi
#   if [ -d "node_modules" ]; then
#     ok "node_modules present (dependencies installed)"
#   else
#     fail "node_modules not found" "Run: npm install"
#   fi
# fi

# --- Python ---
# if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then
#   if command -v python3 &> /dev/null; then
#     ok "Python $(python3 --version | awk '{print $2}') installed"
#   else
#     fail "Python 3 not installed" "Required: 3.12+"
#   fi
#   if [ -d ".venv" ]; then
#     ok "Virtual environment (.venv) present"
#   else
#     warn ".venv not found — run ./scripts/setup.sh or python3 -m venv .venv && pip install -r requirements.txt"
#   fi
# fi

# ─────────────────────────────────────────────
# SUMMARY
# ─────────────────────────────────────────────
echo ""
echo "────────────────────────────────────────"
echo "Results: ${PASS} passed | ${FAIL} failed"
echo "────────────────────────────────────────"

if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo -e "${RED}Environment is not ready. Fix the FAIL items above.${NC}"
  echo "If you're stuck, see docs/ONBOARDING.md or ping the Template Owner."
  echo ""
  exit 1
else
  echo ""
  echo -e "${GREEN}Environment is ready. You're good to go.${NC}"
  echo ""
  exit 0
fi
