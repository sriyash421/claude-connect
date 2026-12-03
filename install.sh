#!/usr/bin/env bash
# claude-connect installer
#   curl -fsSL https://raw.githubusercontent.com/sriyash421/claude-connect/main/install.sh | bash
# Uninstall:
#   curl -fsSL https://raw.githubusercontent.com/sriyash421/claude-connect/main/install.sh | bash -s -- --uninstall
set -euo pipefail

REPO="${CLAUDE_CONNECT_REPO:-sriyash421/claude-connect}"
REF="${CLAUDE_CONNECT_REF:-main}"
PREFIX="${CLAUDE_CONNECT_PREFIX:-$HOME/.local/share/claude-connect}"
BIN_DIR="${CLAUDE_CONNECT_BIN:-$HOME/.local/bin}"
SKILL_LINK="$HOME/.claude/skills/connect"

say()  { printf '\033[1m%s\033[0m\n' "$*"; }
warn() { printf '\033[33mwarning:\033[0m %s\n' "$*"; }
die()  { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ "${1:-}" == "--uninstall" ]]; then
  if [[ -x "$BIN_DIR/claude-connect" ]]; then "$BIN_DIR/claude-connect" stop >/dev/null 2>&1 || true; fi
  [[ -L "$SKILL_LINK" ]] && rm -f "$SKILL_LINK"
  rm -rf "$PREFIX" "$BIN_DIR/claude-connect"
  say "claude-connect removed. Your shares and settings are still in ~/.claude-connect (delete it to remove them)."
  exit 0
fi

command -v python3 >/dev/null || die "python3 is required (macOS: xcode-select --install)"
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' || die "python3 3.9+ is required"
command -v curl >/dev/null || die "curl is required"
command -v tar  >/dev/null || die "tar is required"

say "Installing claude-connect ($REPO@$REF) ..."
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$REF" | tar -xz -C "$tmp" --strip-components=1
[[ -f "$tmp/skill/scripts/connect.py" ]] || die "download looks wrong (no skill/scripts/connect.py)"

mkdir -p "$PREFIX" "$BIN_DIR"
rm -rf "$PREFIX/skill"
cp -R "$tmp/skill" "$PREFIX/skill"

cat > "$BIN_DIR/claude-connect" <<EOF
#!/usr/bin/env bash
export CLAUDE_CONNECT_SKILL_DIR="$PREFIX/skill"
exec python3 "$PREFIX/skill/scripts/connect.py" "\$@"
EOF
chmod +x "$BIN_DIR/claude-connect"

"$BIN_DIR/claude-connect" install-skill

# If a worker is already running from an older install, restart it on the new code.
if "$BIN_DIR/claude-connect" status 2>/dev/null | grep -q "worker: running"; then
  "$BIN_DIR/claude-connect" start >/dev/null && say "restarted the background worker"
fi

command -v claude >/dev/null || warn "Claude Code (claude) not found. Install it: https://docs.claude.com/en/docs/claude-code"
command -v npx    >/dev/null || warn "Node.js not found. It's needed once, to deploy your relay (brew install node)."

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "$BIN_DIR is not on your PATH. Add this to your shell profile:  export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

say ""
say "Done. Next:"
echo "  1. Restart Claude Code so it sees the new skill."
echo "  2. In any repo, type:  /connect"
echo "     (first run deploys your relay to Cloudflare; a browser opens once to log in)"
echo ""
echo "  Friends don't need to install anything: they paste your link into their agent."
