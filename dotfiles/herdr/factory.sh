#!/bin/sh
# Bound to ctrl+b f in config.toml. Opens a workspace for the focused pane's repo:
#   left:  "design" Claude (you + /rfc), and under it Glow listing every RFC in docs/, if the repo has any
#   right: "factory": your lead engineer (claude --agent lead), which runs the ticket agents
set -eu
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

cwd=$(herdr pane current | jq -r '.result.pane.foreground_cwd // .result.pane.cwd')
dir=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || echo "$cwd")
name=$(basename "$dir")

left=$(herdr workspace create --cwd "$dir" --label "$name" --focus | jq -r '.result.root_pane.pane_id')
right=$(herdr pane split "$left" --direction right --ratio 0.5 --cwd "$dir" | jq -r '.result.pane.pane_id')
herdr pane rename "$left" design >/dev/null
herdr pane rename "$right" factory >/dev/null

if ls "$dir"/docs/rfc-*/README.md >/dev/null 2>&1; then
  doc=$(herdr pane split "$left" --direction down --ratio 0.5 --cwd "$dir" | jq -r '.result.pane.pane_id')
  herdr pane rename "$doc" rfc >/dev/null
  herdr pane run "$doc" "glow -s ~/.config/glow/solarized.json -w 90 docs" >/dev/null
fi

herdr pane run "$left" claude >/dev/null
herdr pane run "$right" "claude --agent lead" >/dev/null
herdr pane focus --pane "$right" --direction left >/dev/null 2>&1 || true
[ -n "${doc:-}" ] && herdr pane focus --pane "$doc" --direction up >/dev/null 2>&1 || true
