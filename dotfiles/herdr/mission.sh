#!/bin/sh
# Bound to ctrl+b i in config.toml: opens a "Mission Control" tab in the current
# workspace with Chitti, your lead (claude --agent chitti), full width.
# Its subagents show live under the prompt; /tasks opens any one of them.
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

chitti=$(herdr tab create --workspace "$ws" --cwd "$dir" --label "Mission Control" --focus | jq -r '.result.root_pane.pane_id')
herdr pane rename "$chitti" chitti >/dev/null
# Same name factory.sh gives her: chitti-<repo>-<project>, after the workspace's label.
pair=$(herdr workspace get "$ws" | jq -r '.result.workspace.label' | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9\n' '-' | sed 's/^-*//; s/-*$//')
herdr pane run "$chitti" "claude --agent chitti --name chitti${pair:+-$pair}" >/dev/null
