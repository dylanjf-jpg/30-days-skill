#!/usr/bin/env bash
# One-shot setup for the last30days skill on macOS/Linux.
#  1. Makes sure Python 3.12+ is available (installs uv + a managed Python 3.12 if needed)
#  2. Optionally installs yt-dlp (YouTube / TikTok sources)
#  3. Links the skill into ~/.claude/skills so Claude Code picks it up as /last30days
#  4. Creates ~/.config/last30days/.env from .env.example (if it doesn't exist yet)
#  5. Runs a preflight check
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$REPO_DIR/skills/last30days"
CLAUDE_SKILLS="$HOME/.claude/skills"
CONFIG_DIR="$HOME/.config/last30days"

say() { printf '\n==> %s\n' "$*"; }

# --- 1. Python 3.12+ -------------------------------------------------------
find_py() {
  for py in python3.14 python3.13 python3.12 python3; do
    if command -v "$py" >/dev/null 2>&1 && "$py" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3,12) else 1)' 2>/dev/null; then
      command -v "$py"; return 0
    fi
  done
  if command -v uv >/dev/null 2>&1; then
    uv python find '>=3.12' 2>/dev/null && return 0
  fi
  return 1
}

say "Checking for Python 3.12+"
if ! PY="$(find_py)"; then
  if ! command -v uv >/dev/null 2>&1; then
    say "Installing uv (Python manager from astral.sh)"
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
  fi
  say "Installing a managed Python 3.12 via uv (~30MB, one-time)"
  uv python install 3.12
  PY="$(uv python find '>=3.12')"
fi
echo "Using Python: $PY ($("$PY" --version))"

# --- 2. yt-dlp (optional, free YouTube/TikTok source) ----------------------
if ! command -v yt-dlp >/dev/null 2>&1; then
  if command -v uv >/dev/null 2>&1; then
    say "Installing yt-dlp (enables YouTube + keyless TikTok)"
    uv tool install yt-dlp || echo "yt-dlp install failed; YouTube will be skipped."
  elif command -v brew >/dev/null 2>&1; then
    brew install yt-dlp || true
  else
    echo "Skipping yt-dlp (no uv or brew). YouTube source will be off."
  fi
fi

# --- 3. Link skill into Claude Code -----------------------------------------
say "Linking skill into $CLAUDE_SKILLS/last30days"
mkdir -p "$CLAUDE_SKILLS"
if [ -e "$CLAUDE_SKILLS/last30days" ] && [ ! -L "$CLAUDE_SKILLS/last30days" ]; then
  echo "A non-symlink $CLAUDE_SKILLS/last30days already exists; leaving it alone."
else
  ln -sfn "$SKILL_DIR" "$CLAUDE_SKILLS/last30days"
fi

# --- 4. Config file ----------------------------------------------------------
mkdir -p "$CONFIG_DIR"
if [ ! -f "$CONFIG_DIR/.env" ]; then
  cp "$REPO_DIR/.env.example" "$CONFIG_DIR/.env"
  chmod 600 "$CONFIG_DIR/.env"
  echo "Created $CONFIG_DIR/.env - add any API keys you want there (all optional)."
fi

# --- 5. Preflight ------------------------------------------------------------
say "Preflight"
"$PY" "$SKILL_DIR/scripts/last30days.py" --preflight || true

cat <<EOF

Done. Try it:
  • In Claude Code:   /last30days <any topic>
  • From a terminal:  "$PY" "$SKILL_DIR/scripts/last30days.py" "AI coding agents"
EOF
