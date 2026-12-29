#!/bin/sh
# Bound to ctrl+b f in config.toml. Opens a workspace for the focused pane's repo,
# with two tabs in fixed spots:
#   ctrl+1  Workshop:        design Claude (you + /rfc), and the repo's RFCs in Glow beside it
#   ctrl+2  Mission Control: Chitti, your lead (claude --agent lead), who runs the ticket agents
set -eu
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

cwd=$(herdr pane current | jq -r '.result.pane.foreground_cwd // .result.pane.cwd')
dir=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || echo "$cwd")
name=$(basename "$dir")

# Tab 1: Workshop
made=$(herdr workspace create --cwd "$dir" --label "$name" --focus)
ws=$(echo "$made" | jq -r '.result.workspace.workspace_id // .result.root_pane.workspace_id')
design=$(echo "$made" | jq -r '.result.root_pane.pane_id')
herdr tab rename "$(echo "$made" | jq -r '.result.root_pane.tab_id')" Workshop >/dev/null
herdr pane rename "$design" design >/dev/null
if ls "$dir"/docs/rfc-*/README.md >/dev/null 2>&1; then
  rfc=$(herdr pane split "$design" --direction right --ratio 0.5 --cwd "$dir" | jq -r '.result.pane.pane_id')
  herdr pane rename "$rfc" rfcs >/dev/null
  herdr pane run "$rfc" "glow -s ~/.config/glow/solarized.json -w 90 docs" >/dev/null
fi
herdr pane run "$design" claude >/dev/null

# Tab 2: Mission Control
chitti=$(herdr tab create --workspace "$ws" --cwd "$dir" --label "Mission Control" --no-focus | jq -r '.result.root_pane.pane_id')
herdr pane rename "$chitti" chitti >/dev/null
herdr pane run "$chitti" "claude --agent lead" >/dev/null

herdr pane focus --pane "$design" --direction left >/dev/null 2>&1 || true
