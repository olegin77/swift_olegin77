#!/usr/bin/env bash
# ============================================================================
# swift_olegin77 — iOS Swift Build installer
# Installs the Claude Code build into the GLOBAL ~/.claude on a fresh machine.
# Idempotent: backs up anything it overwrites to ~/.claude/backups/<timestamp>/.
# Usage:  bash install.sh            (interactive)
#         bash install.sh --yes      (no prompts)
# ============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO_DIR/claude-build"
DEST="${CLAUDE_HOME:-${HOME:-.}/.claude}"
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DEST/backups/install-$TS"
ASSUME_YES=0
[[ "${1:-}" == "--yes" || "${1:-}" == "-y" ]] && ASSUME_YES=1

c() { printf "\033[%sm%s\033[0m\n" "$1" "$2"; }
info() { c "36" "▸ $1"; }
ok()   { c "32" "✓ $1"; }
warn() { c "33" "⚠ $1"; }
err()  { c "31" "✗ $1"; }

ask() {
  [[ $ASSUME_YES -eq 1 ]] && return 0
  read -r -p "$1 [y/N] " a; [[ "$a" =~ ^[Yy]$ ]]
}

# ---------------------------------------------------------------------------
echo
c "1;35" "📱 swift_olegin77 — iOS Swift Build → $DEST"
echo

# 0. Sanity: payload present ------------------------------------------------
[[ -d "$SRC" ]] || { err "Source payload not found: $SRC (run from the repo root)"; exit 1; }

# 1. Prerequisites -----------------------------------------------------------
info "Checking prerequisites"
MISSING=0
need() { command -v "$1" >/dev/null 2>&1 && ok "$1" || { warn "$1 missing — $2"; MISSING=1; }; }
need node "install Node 18+ (brew install node)"
need python3 "install Python 3 (preinstalled on macOS / brew install python)"
need git "install git"
need xcodebuild "install Xcode + run: sudo xcode-select -s /Applications/Xcode.app"
need swiftlint "brew install swiftlint"
need swiftformat "brew install swiftformat"
if ! command -v claude >/dev/null 2>&1; then
  warn "claude CLI missing — install Claude Code: https://claude.com/claude-code"
  MISSING=1
fi
[[ $MISSING -eq 1 ]] && warn "Some tools are missing — the build installs anyway; install them for full gates." || ok "All prerequisites present"

# Offer to install the Swift tools via brew on macOS
if [[ "$(uname)" == "Darwin" ]] && command -v brew >/dev/null 2>&1; then
  command -v swiftlint   >/dev/null 2>&1 || { ask "Install swiftlint via brew?"   && brew install swiftlint   || true; }
  command -v swiftformat >/dev/null 2>&1 || { ask "Install swiftformat via brew?" && brew install swiftformat || true; }
fi

# 2. Backup existing config --------------------------------------------------
echo
info "Backing up existing config to $BACKUP"
mkdir -p "$BACKUP"
for item in CLAUDE.md settings.json agents skills hooks refs rules workflows; do
  if [[ -e "$DEST/$item" ]]; then
    mkdir -p "$BACKUP"
    cp -a "$DEST/$item" "$BACKUP/" 2>/dev/null || true
  fi
done
ok "Backup done ($(ls -1 "$BACKUP" 2>/dev/null | wc -l | tr -d ' ') item(s))"

# 3. Install payload ---------------------------------------------------------
echo
info "Installing build payload"
mkdir -p "$DEST"/{agents,skills,hooks,refs,rules,workflows}

cp -a "$SRC/CLAUDE.md"  "$DEST/CLAUDE.md"
cp -a "$SRC/settings.json" "$DEST/settings.json"
# expand $HOME in the hook paths is fine — Claude runs hook commands through a shell.

cp -a "$SRC/agents/."    "$DEST/agents/"
cp -a "$SRC/skills/."    "$DEST/skills/"
cp -a "$SRC/hooks/."     "$DEST/hooks/"
cp -a "$SRC/refs/."      "$DEST/refs/"
cp -a "$SRC/rules/."     "$DEST/rules/"
cp -a "$SRC/workflows/." "$DEST/workflows/"
chmod +x "$DEST"/hooks/*.js "$DEST"/hooks/*.py 2>/dev/null || true
ok "Payload installed (agents, skills, hooks, refs, rules, workflows)"

# 4. MCP servers -------------------------------------------------------------
echo
info "MCP servers"
if [[ -f "$REPO_DIR/.env" ]]; then
  ok ".env found — generating project .mcp.json from template"
  set -a; # shellcheck disable=SC1091
  source "$REPO_DIR/.env"; set +a
  python3 - "$REPO_DIR/.mcp.json.example" "$REPO_DIR/app/.mcp.json" <<'PY'
import json, os, re, sys
src, dst = sys.argv[1], sys.argv[2]
raw = open(src).read()
for k, v in os.environ.items():
    raw = raw.replace("${%s}" % k, v)
left = re.findall(r"\$\{[A-Z_][A-Z0-9_]*\}", raw)
if left:
    sys.stderr.write("  ⚠ unexpanded placeholders (key absent from .env): %s\n" % ", ".join(sorted(set(left))))
json.loads(raw)  # validate JSON
os.makedirs(os.path.dirname(dst), exist_ok=True)
open(dst, "w").write(raw)
print("  wrote", dst)
PY
  ok "app/.mcp.json written (keys from .env). Open the app/ folder with Claude Code to use them."
else
  warn "No .env — copy .env.example to .env and fill keys, then re-run: bash install.sh"
  warn "Or register MCP servers manually with: claude mcp add ..."
fi

# 5. Plugins -----------------------------------------------------------------
echo
info "Plugins (design + review + docs)"
if command -v claude >/dev/null 2>&1; then
  cat <<'EOF'
  Run these once to add the marketplaces + plugins this build expects:
    claude plugin marketplace add anthropics/claude-plugins-official
    claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
    claude plugin marketplace add EveryInc/compound-engineering-plugin
    claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill
    claude plugin install context7@claude-plugins-official
    claude plugin install figma@claude-plugins-official
    claude plugin install playwright@claude-plugins-official
    claude plugin install compound-engineering@compound-engineering-plugin
    claude plugin install coderabbit@claude-plugins-official
    claude plugin install semgrep@claude-plugins-official
EOF
else
  warn "claude CLI not found — install it, then see the plugin commands in README.md"
fi

echo
c "1;32" "✅ Done. Open your iOS project with Claude Code."
c "0"    "   Model doctrine: Fable plans → Opus executes → Fable verifies."
c "0"    "   Feature work:   /workflow ios-feature  (pass the goal as the argument)"
c "0"    "   Rollback:       restore from $BACKUP"
echo
