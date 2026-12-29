#!/bin/sh
# Bound to ctrl+b f in config.toml. Opens a workspace for the focused pane's repo,
# with two tabs in fixed spots:
#   ctrl+1  Workshop:        Sana, your designer (claude --agent sana), and the repo's RFCs in Glow beside it
#   ctrl+2  Mission Control: Chitti, your lead (claude --agent chitti), who runs the ticket agents
# Outside a repo it lists the repos in ~/code to pick from (fzf; esc cancels).
# If the repo's workspace is already open, it jumps there instead.
set -eu
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

cwd=$(herdr pane current | jq -r '.result.pane.foreground_cwd // .result.pane.cwd')
dir=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "$dir" ]; then
  pick=$(for d in "$HOME"/code/*/; do [ -d "$d.git" ] && basename "$d"; done |
         fzf --prompt='  repo › ' --height=100% --reverse --no-info --pointer='▌' \
             --color='bg+:#073642,fg+:#c5d1d1,pointer:#529ef9,prompt:#529ef9,hl:#d49a0a,hl+:#d49a0a') || exit 0
  dir="$HOME/code/$pick"
fi
name=$(basename "$dir")

open=$(herdr workspace list | jq -r --arg n "$name" '.result.workspaces[] | select(.label == $n) | .workspace_id' | head -1)
if [ -n "$open" ]; then
  herdr workspace focus "$open" >/dev/null
  exit 0
fi

# Tab 1: Workshop
made=$(herdr workspace create --cwd "$dir" --label "$name" --focus)
ws=$(echo "$made" | jq -r '.result.workspace.workspace_id // .result.root_pane.workspace_id')
design=$(echo "$made" | jq -r '.result.root_pane.pane_id')
herdr tab rename "$(echo "$made" | jq -r '.result.root_pane.tab_id')" Workshop >/dev/null
herdr pane rename "$design" sana >/dev/null
if ls "$dir"/docs/rfc-*/README.md >/dev/null 2>&1; then
  rfc=$(herdr pane split "$design" --direction right --ratio 0.5 --cwd "$dir" | jq -r '.result.pane.pane_id')
  herdr pane rename "$rfc" rfcs >/dev/null
  herdr pane run "$rfc" "glow -s ~/.config/glow/solarized.json -w 90 docs" >/dev/null
fi
herdr pane run "$design" "claude --agent sana -n '$name · Sana' --remote-control '$name · Sana'" >/dev/null

# Tab 2: Mission Control
chitti=$(herdr tab create --workspace "$ws" --cwd "$dir" --label "Mission Control" --no-focus | jq -r '.result.root_pane.pane_id')
herdr pane rename "$chitti" chitti >/dev/null
herdr pane run "$chitti" "claude --agent chitti -n '$name · Chitti' --remote-control '$name · Chitti'" >/dev/null

herdr pane focus --pane "$design" --direction left >/dev/null 2>&1 || true
