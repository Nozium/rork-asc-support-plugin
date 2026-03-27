#!/bin/bash
# check-env.sh — ASC API / Fastlane / RevenueCat MCP environment checker
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

ok()   { echo -e "  ${GREEN}✓${NC} $1"; }
warn() { echo -e "  ${YELLOW}!${NC} $1"; }
fail() { echo -e "  ${RED}✗${NC} $1"; }

ERRORS=0

# ── 1. ASC API Key ──────────────────────────────────────────
echo ""
echo "=== ASC API Key (asc_key.json) ==="

ASC_KEY_PATH="${1:-fastlane/asc_key.json}"

if [ ! -f "$ASC_KEY_PATH" ]; then
  fail "File not found: $ASC_KEY_PATH"
  ERRORS=$((ERRORS + 1))
else
  ok "File exists: $ASC_KEY_PATH"

  # Validate JSON and required fields
  if ! ruby -rjson -e '
    j = JSON.parse(File.read(ARGV[0]))
    errors = 0

    # key_id
    if j["key_id"] && !j["key_id"].empty?
      puts "  \e[32m✓\e[0m key_id: #{j["key_id"]}"
    else
      puts "  \e[31m✗\e[0m key_id: MISSING"
      errors += 1
    end

    # issuer_id
    if j["issuer_id"] && !j["issuer_id"].empty?
      puts "  \e[32m✓\e[0m issuer_id: SET (#{j["issuer_id"].length} chars)"
    else
      puts "  \e[31m✗\e[0m issuer_id: MISSING"
      errors += 1
    end

    # key (p8)
    key = j["key"] || ""
    if key.include?("BEGIN EC PRIVATE KEY") && key.include?("END EC PRIVATE KEY")
      puts "  \e[32m✓\e[0m key: Valid EC private key format"
    elsif key.include?("BEGIN PRIVATE KEY")
      puts "  \e[32m✓\e[0m key: Valid private key format"
    elsif !key.empty?
      puts "  \e[33m!\e[0m key: Present but unexpected format"
    else
      puts "  \e[31m✗\e[0m key: MISSING"
      errors += 1
    end

    exit errors
  ' "$ASC_KEY_PATH" 2>/dev/null; then
    ERRORS=$((ERRORS + 1))
  fi
fi

# ── 2. Fastlane ─────────────────────────────────────────────
echo ""
echo "=== Fastlane ==="

if command -v fastlane &>/dev/null; then
  ok "fastlane installed: $(fastlane --version 2>/dev/null | head -1)"
else
  fail "fastlane not installed (brew install fastlane)"
  ERRORS=$((ERRORS + 1))
fi

if [ -f "fastlane/Fastfile" ]; then
  ok "Fastfile exists"

  # Try BUNDLE_ID constant first, then App.find("...") pattern
  BUNDLE_ID=$(grep -m1 'BUNDLE_ID\s*=' fastlane/Fastfile | sed 's/.*= *"//' | sed 's/".*//' || true)
  if [ -z "$BUNDLE_ID" ] || [ "$BUNDLE_ID" = "your.bundle.id.here" ]; then
    BUNDLE_ID=$(grep -m1 'App\.find(' fastlane/Fastfile | sed 's/.*App\.find("//' | sed 's/".*//' || true)
  fi
  if [ -n "$BUNDLE_ID" ] && [ "$BUNDLE_ID" != "your.bundle.id.here" ]; then
    ok "BUNDLE_ID: $BUNDLE_ID"
  else
    warn "BUNDLE_ID not configured (still default or empty)"
  fi

  # List available lanes
  LANES=$(grep -E '^\s*lane :' fastlane/Fastfile | sed 's/.*lane ://' | sed 's/ .*//' | tr '\n' ', ' | sed 's/,$//')
  if [ -n "$LANES" ]; then
    ok "Lanes: $LANES"
  fi
else
  warn "No Fastfile found"
fi

# ── 3. RevenueCat MCP ───────────────────────────────────────
echo ""
echo "=== RevenueCat MCP ==="

# Check env var
if [ -n "${REVENUECAT_API_V2_SECRET_KEY:-}" ]; then
  KEY_LEN=${#REVENUECAT_API_V2_SECRET_KEY}
  KEY_PREFIX="${REVENUECAT_API_V2_SECRET_KEY:0:6}..."
  ok "REVENUECAT_API_V2_SECRET_KEY: SET ($KEY_LEN chars, prefix: $KEY_PREFIX)"
else
  warn "REVENUECAT_API_V2_SECRET_KEY: NOT SET"
  echo "    Set with: export REVENUECAT_API_V2_SECRET_KEY=\"sk_...\""
fi

# Check .mcp.json (Project scope — shared via git)
MCP_FOUND=false
if [ -f ".mcp.json" ]; then
  if grep -q "revenuecat" .mcp.json 2>/dev/null; then
    ok ".mcp.json: RevenueCat MCP configured (Project scope)"
    MCP_FOUND=true
  else
    ok ".mcp.json exists (no RevenueCat entry)"
  fi
fi

# Check ~/.claude.json (User/Local scope — per-project mcpServers)
CLAUDE_JSON="$HOME/.claude.json"
if [ -f "$CLAUDE_JSON" ]; then
  PROJECT_DIR="$(pwd)"
  if ruby -rjson -e '
    j = JSON.parse(File.read(ARGV[0]))
    proj = j.dig("projects", ARGV[1])
    if proj && proj["mcpServers"] && proj["mcpServers"]["revenuecat"]
      rc = proj["mcpServers"]["revenuecat"]
      puts "url=#{rc["url"]}"
      if rc["headers"] && rc["headers"]["Authorization"]
        auth = rc["headers"]["Authorization"]
        puts "auth=#{auth[0..12]}..." if auth.length > 12
      end
      exit 0
    else
      exit 1
    end
  ' "$CLAUDE_JSON" "$PROJECT_DIR" 2>/dev/null; then
    ok "~/.claude.json: RevenueCat MCP configured (Local scope for this project)"
    MCP_FOUND=true
  fi
fi

if [ "$MCP_FOUND" = false ]; then
  warn "RevenueCat MCP: NOT CONFIGURED for this project"
  echo "    Option A: Add .mcp.json to project root (shared, uses env var)"
  echo "    Option B: Run /mcp in Claude Code to add per-project in ~/.claude.json"
fi

# ── 4. Maestro (Screenshot Capture) ────────────────────────
echo ""
echo "=== Maestro (Screenshot Capture) ==="

if command -v maestro &>/dev/null; then
  MAESTRO_VER=$(maestro --version 2>/dev/null | head -1)
  ok "maestro installed: $MAESTRO_VER"
else
  warn "maestro not installed (optional — needed for /evaluate-previews)"
  echo "    Install with: curl -fsSL \"https://get.maestro.mobile.dev\" | bash"
fi

# Check for Maestro AI key (optional — enables assertWithAI)
if [ -n "${MAESTRO_CLI_AI_KEY:-}" ]; then
  KEY_PREFIX="${MAESTRO_CLI_AI_KEY:0:10}..."
  ok "MAESTRO_CLI_AI_KEY: SET (prefix: $KEY_PREFIX)"
else
  warn "MAESTRO_CLI_AI_KEY: NOT SET (optional — enables Maestro AI evaluation)"
  echo "    Set with: export MAESTRO_CLI_AI_KEY=\"sk-ant-api-...\""
fi

# ── 5. Gitignore Safety ─────────────────────────────────────
echo ""
echo "=== Gitignore Safety ==="

SENSITIVE_FILES=("fastlane/asc_key.json" "Local.xcconfig" ".env" ".env.local")

for f in "${SENSITIVE_FILES[@]}"; do
  if git check-ignore -q "$f" 2>/dev/null; then
    ok "$f: gitignored"
  elif [ -f "$f" ]; then
    fail "$f: EXISTS but NOT gitignored"
    ERRORS=$((ERRORS + 1))
  else
    echo -e "  ${NC}-${NC} $f: not present"
  fi
done

# ── Summary ─────────────────────────────────────────────────
echo ""
if [ $ERRORS -eq 0 ]; then
  echo -e "${GREEN}All checks passed.${NC}"
else
  echo -e "${RED}$ERRORS issue(s) found.${NC}"
fi

exit $ERRORS
