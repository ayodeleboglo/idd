#!/usr/bin/env bash
# setup.sh — Project bootstrap script
#
# WHY THIS SCRIPT EXISTS:
# New developer onboarding and consistent environment setup.
# If this script passes, the environment is ready.
# If it fails, it tells you exactly what to fix.
#
# USAGE: ./scripts/setup.sh
# Run from the project root directory.

set -euo pipefail

# ─────────────────────────────────────────────
# Colours for output
# ─────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No colour

ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
fail() { echo -e "${RED}[FAIL]${NC} $1"; exit 1; }
info() { echo -e "  → $1"; }

echo ""
echo "╔══════════════════════════════════════╗"
echo "║     Project Setup & Bootstrap        ║"
echo "╚══════════════════════════════════════╝"
echo ""

# ─────────────────────────────────────────────
# STEP 1: Check prerequisites
# ─────────────────────────────────────────────
echo "Step 1: Checking prerequisites..."

# Git
if command -v git &> /dev/null; then
  GIT_VERSION=$(git --version | awk '{print $3}')
  ok "Git $GIT_VERSION installed"
else
  fail "Git is not installed. Install from https://git-scm.com"
fi

# ─────────────────────────────────────────────
# STEP 2: Install Gitleaks (pre-commit secrets scanning)
# WHY: Catches secrets BEFORE they reach GitHub, not after.
# Running Gitleaks locally is a developer safety net.
# ─────────────────────────────────────────────
echo ""
echo "Step 2: Installing Gitleaks (secrets scanner)..."

if command -v gitleaks &> /dev/null; then
  GITLEAKS_VERSION=$(gitleaks version 2>/dev/null || echo "installed")
  ok "Gitleaks $GITLEAKS_VERSION already installed"
else
  OS=$(uname -s | tr '[:upper:]' '[:lower:]')
  ARCH=$(uname -m)

  if [[ "$ARCH" == "x86_64" ]]; then ARCH="x64"; fi
  if [[ "$ARCH" == "arm64" ]]; then ARCH="arm64"; fi

  GITLEAKS_VERSION="8.18.4"
  info "Downloading Gitleaks v$GITLEAKS_VERSION for $OS/$ARCH..."

  if [[ "$OS" == "darwin" ]]; then
    if command -v brew &> /dev/null; then
      brew install gitleaks
      ok "Gitleaks installed via Homebrew"
    else
      warn "Homebrew not found. Install Gitleaks manually from https://github.com/gitleaks/gitleaks/releases"
    fi
  elif [[ "$OS" == "linux" ]]; then
    DOWNLOAD_URL="https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_linux_${ARCH}.tar.gz"
    curl -sL "$DOWNLOAD_URL" | tar -xz -C /tmp gitleaks
    sudo mv /tmp/gitleaks /usr/local/bin/gitleaks
    ok "Gitleaks installed to /usr/local/bin/gitleaks"
  else
    warn "Automatic Gitleaks install not supported on $OS. Install manually from https://github.com/gitleaks/gitleaks/releases"
  fi
fi

# ─────────────────────────────────────────────
# STEP 3: Install pre-commit hooks
# WHY: Hooks run Gitleaks on every commit locally.
# If you commit a secret, the hook catches it before the push.
# ─────────────────────────────────────────────
echo ""
echo "Step 3: Installing Git hooks..."

# Install pre-commit hook for Gitleaks
HOOKS_DIR=".git/hooks"
PRE_COMMIT_HOOK="$HOOKS_DIR/pre-commit"

if [ -d "$HOOKS_DIR" ]; then
  cat > "$PRE_COMMIT_HOOK" << 'HOOK'
#!/usr/bin/env bash
# Pre-commit hook: Gitleaks secrets scan
# Runs before every commit. If it fails, the commit is blocked.

if command -v gitleaks &> /dev/null; then
  echo "Running Gitleaks secrets scan..."
  gitleaks protect --staged --config=.gitleaks.toml --verbose
  if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Gitleaks found potential secrets in your staged changes."
    echo ""
    echo "If this is a real secret:"
    echo "  1. Do NOT commit it"
    echo "  2. Remove it and use environment variables (.env.example shows the pattern)"
    echo "  3. If already committed elsewhere: rotate the credential immediately"
    echo ""
    echo "If this is a false positive:"
    echo "  1. See docs/SECURITY-RUNBOOK.md Section 1"
    echo "  2. Document the false positive in your PR"
    echo "  3. Tag @template-owner to add an allowlist entry"
    echo ""
    exit 1
  fi
  echo "✅ No secrets detected"
else
  echo "⚠️  Gitleaks not installed — skipping pre-commit scan"
  echo "   Run ./scripts/setup.sh to install it"
fi
HOOK

  chmod +x "$PRE_COMMIT_HOOK"
  ok "Pre-commit Gitleaks hook installed"
else
  warn "Not in a git repository — hooks not installed. Run from project root."
fi

# ─────────────────────────────────────────────
# STEP 4: Docker check
# WHY: Docker is the primary deployment vehicle.
# You need it to run the local stack and to validate images before pushing.
# ─────────────────────────────────────────────
echo ""
echo "Step 4: Checking Docker..."

if command -v docker &> /dev/null; then
  DOCKER_VERSION=$(docker --version | awk '{print $3}' | tr -d ',')
  ok "Docker $DOCKER_VERSION installed"

  # Check Docker daemon is running (common gotcha on new machines)
  if docker info &> /dev/null 2>&1; then
    ok "Docker daemon is running"
  else
    warn "Docker is installed but the daemon is not running."
    info "Start Docker Desktop (Mac/Windows) or: sudo systemctl start docker (Linux)"
  fi

  # Check Docker Compose v2 plugin (docker compose, not docker-compose)
  if docker compose version &> /dev/null 2>&1; then
    COMPOSE_VERSION=$(docker compose version --short 2>/dev/null || echo "v2")
    ok "Docker Compose $COMPOSE_VERSION available"
  else
    warn "Docker Compose v2 not found. Install Docker Desktop >= 3.6 or docker-compose-plugin."
  fi
else
  warn "Docker not installed — you will not be able to run the local stack."
  info "Install Docker Desktop: https://docs.docker.com/get-docker/"
  info "CI container scanning will still pass; this only affects local development."
fi

# ─────────────────────────────────────────────
# STEP 5: Project-specific setup
# CUSTOMISE THIS SECTION FOR YOUR STACK
# ─────────────────────────────────────────────
echo ""
echo "Step 5: Installing project dependencies..."

# --- Node.js ---
# if [ -f "package.json" ]; then
#   if command -v node &> /dev/null; then
#     ok "Node.js $(node --version) found"
#     npm install
#     ok "npm dependencies installed"
#   else
#     fail "Node.js not installed. Required version: see .nvmrc or package.json > engines"
#   fi
# fi

# --- Python ---
# if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then
#   if command -v python3 &> /dev/null; then
#     ok "Python $(python3 --version) found"
#     python3 -m venv .venv
#     source .venv/bin/activate
#     pip install -r requirements.txt
#     ok "Python dependencies installed in .venv"
#   else
#     fail "Python 3 not installed. Required version: 3.12+"
#   fi
# fi

# --- Go ---
# if [ -f "go.mod" ]; then
#   if command -v go &> /dev/null; then
#     ok "Go $(go version | awk '{print $3}') found"
#     go mod download
#     ok "Go modules downloaded"
#   else
#     fail "Go not installed. Required version: 1.22+"
#   fi
# fi

info "No project-specific setup configured yet."
info "Edit scripts/setup.sh Step 5 to install your dependencies."

# ─────────────────────────────────────────────
# STEP 6: Environment file
# ─────────────────────────────────────────────
echo ""
echo "Step 6: Environment configuration..."

if [ -f ".env" ]; then
  ok ".env file already exists"
else
  if [ -f ".env.example" ]; then
    cp .env.example .env
    warn ".env created from .env.example — fill in your values before running the app"
  else
    warn "No .env.example found — create one based on your app's required variables"
  fi
fi

# ─────────────────────────────────────────────
# DONE
# ─────────────────────────────────────────────
echo ""
echo "╔══════════════════════════════════════╗"
echo "║         Setup Complete ✅             ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo "  1. Fill in your .env values"
echo "  2. Run ./scripts/healthcheck.sh to verify"
echo "  3. Read docs/ONBOARDING.md if this is your first time on this project"
echo ""
