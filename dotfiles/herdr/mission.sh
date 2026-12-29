#!/bin/sh
# Bound to ctrl+b i in config.toml: Mission Control.
#   left:  the live dashboard (board.sh): what needs you, what's running, what's broken
#   right: Chitti, your lead (claude --agent lead), to act on it
# Inside a repo it watches that repo; anywhere else, every repo in ~/code.
# Pressing ctrl+b i again jumps back to the open Mission Control.
set -eu
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

open=$(herdr workspace list | jq -r '.result.workspaces[] | select(.label | startswith("Mission Control")) | .workspace_id' | head -1)
if [ -n "$open" ]; then
  herdr workspace focus "$open" >/dev/null
  exit 0
fi

cwd=$(herdr pane current | jq -r '.result.pane.foreground_cwd // .result.pane.cwd')
dir=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || echo "$HOME/code")
label="Mission Control"
[ "$dir" != "$HOME/code" ] && label="Mission Control · $(basename "$dir")"

left=$(herdr workspace create --cwd "$dir" --label "$label" --focus | jq -r '.result.root_pane.pane_id')
right=$(herdr pane split "$left" --direction right --ratio 0.45 --cwd "$dir" | jq -r '.result.pane.pane_id')
herdr pane rename "$left" dashboard >/dev/null
herdr pane rename "$right" chitti >/dev/null
herdr pane run "$left" "exec ~/.config/herdr/board.sh '$dir'" >/dev/null
herdr pane run "$right" "claude --agent lead" >/dev/null
