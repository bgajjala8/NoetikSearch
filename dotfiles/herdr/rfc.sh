#!/bin/sh
# Bound to ctrl+b d in config.toml: pops up every RFC of the focused pane's repo in Glow.
# q closes it. Works from any pane, as long as that pane is inside a repo with docs/rfc-*.
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

cwd=$(herdr pane current 2>/dev/null | jq -r '.result.pane.foreground_cwd // .result.pane.cwd // empty')
dir=$(git -C "${cwd:-$PWD}" rev-parse --show-toplevel 2>/dev/null || git -C "$PWD" rev-parse --show-toplevel 2>/dev/null || true)

if [ -z "$dir" ] || ! ls "$dir"/docs/rfc-*/README.md >/dev/null 2>&1; then
  printf '\n  No RFCs here. Open this from a pane inside a repo with docs/rfc-NNN/.\n\n  Press enter to close.'
  read -r _
  exit 0
fi

cd "$dir" && exec glow -s "$HOME/.config/glow/solarized.json" -w 100 docs
