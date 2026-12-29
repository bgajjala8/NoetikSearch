#!/bin/sh
# Bound to ctrl+b i in config.toml: opens a "Mission Control" tab in the current workspace.
#   left:  the live dashboard (board.sh): what needs you, what's running, what's broken
#   right: Chitti, your lead (claude --agent lead), to act on it
# Inside a repo it watches that repo; anywhere else, every repo in ~/code.
# If the tab is already open, ctrl+b i jumps to it.
set -eu
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

pane=$(herdr pane current)
ws=$(echo "$pane" | jq -r '.result.pane.workspace_id')

open=$(herdr tab list | jq -r --arg ws "$ws" '.result.tabs[] | select(.workspace_id == $ws and .label == "Mission Control") | .tab_id' | head -1)
if [ -n "$open" ]; then
  herdr tab focus "$open" >/dev/null
  exit 0
fi

cwd=$(echo "$pane" | jq -r '.result.pane.foreground_cwd // .result.pane.cwd')
dir=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || echo "$HOME/code")

left=$(herdr tab create --workspace "$ws" --cwd "$dir" --label "Mission Control" --focus | jq -r '.result.root_pane.pane_id')
right=$(herdr pane split "$left" --direction right --ratio 0.45 --cwd "$dir" | jq -r '.result.pane.pane_id')
herdr pane rename "$left" dashboard >/dev/null
herdr pane rename "$right" chitti >/dev/null
herdr pane run "$left" "exec ~/.config/herdr/board.sh '$dir'" >/dev/null
herdr pane run "$right" "claude --agent lead" >/dev/null
