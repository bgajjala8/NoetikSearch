#!/bin/sh
# Bound to ctrl+b f in config.toml. One project = one workspace = one Sana + Chitti pair.
# Lists the projects of the focused pane's repo (its project/<name> branches), plus
# "new project" and the repo itself. Outside a repo, pick the repo first (esc cancels).
# A repo can have several projects open. Each gets its own herdr worktree, ~/code/<repo>-<name>,
# and two tabs in fixed spots:
#   ctrl+1  Workshop:        Sana, your designer, and the RFCs in Glow beside her
#   ctrl+2  Mission Control: Chitti, your lead, who runs the ticket agents
# If the project is already open, it jumps there instead.
set -eu
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

pick() {  # pick <prompt>: choose one line from stdin
  fzf --prompt="  $1 › " --height=100% --reverse --no-info --pointer='▌' \
      --color='bg+:#073642,fg+:#c5d1d1,pointer:#529ef9,prompt:#529ef9,hl:#d49a0a,hl+:#d49a0a'
}
fail() {  # show the message until enter, because the popup closes with the script
  printf '\n  %s\n\n  Press enter to close.' "$1"
  read -r _ || true
  exit 1
}

# 1. The repo. From inside a worktree, this is still the main checkout.
cwd=$(herdr pane current | jq -r '.result.pane.foreground_cwd // .result.pane.cwd')
git_dir=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
if [ -n "$git_dir" ]; then
  root=$(dirname "$git_dir")
else
  root="$HOME/code/$(for d in "$HOME"/code/*/; do [ -d "$d.git" ] && basename "$d"; done | pick repo)" || exit 0
fi
repo=$(basename "$root")

# 2. The project.
new="+ new project"
whole="$repo (no project)"
projects=$(git -C "$root" for-each-ref --format='%(refname)' refs/heads/project refs/remotes/origin/project |
           sed 's|^refs/heads/project/||; s|^refs/remotes/origin/project/||' | sort -u)
choice=$(printf '%s\n' "$projects" "$new" "$whole" | sed '/^$/d' | pick "$repo") || exit 0
case $choice in
  "$whole") project="" ;;
  "$new")
    printf '\n  Name the project (two or three words): '
    read -r typed || exit 0
    project=$(printf '%s' "$typed" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//; s/-*$//')
    [ -n "$project" ] || exit 0 ;;
  *) project=$choice ;;
esac

# 3. Its folder. Empty means the project has no worktree yet.
branch="project/$project"
dir=$root
label=$repo
if [ -n "$project" ]; then
  dir=$(herdr worktree list --cwd "$root" |
        jq -r --arg b "$branch" '.result.worktrees[] | select(.branch == $b) | .path' | head -1)
  # Checked out in the main folder? Then the repo's own workspace is the project's.
  [ "$dir" = "$root" ] || label="$repo/$project"
fi

# 4. Already open? Jump there.
open=$(herdr workspace list | jq -r --arg n "$label" '.result.workspaces[] | select(.label == $n) | .workspace_id' | head -1)
if [ -n "$open" ]; then
  herdr workspace focus "$open" >/dev/null
  exit 0
fi

# 5. Open the workspace. herdr makes the worktree when there isn't one.
if [ "$dir" = "$root" ]; then
  made=$(herdr workspace create --cwd "$root" --label "$label" --focus)
elif [ -n "$dir" ]; then
  made=$(herdr worktree open --cwd "$root" --path "$dir" --label "$label" --focus 2>&1) || fail "$made"
else
  dir="$(dirname "$root")/$repo-$project"
  git -C "$root" fetch -q origin 2>/dev/null || true
  if git -C "$root" show-ref -q --verify "refs/heads/$branch"; then
    made=$(herdr worktree create --cwd "$root" --branch "$branch" --path "$dir" --label "$label" --focus 2>&1) || fail "$made"
  else
    base="origin/$branch"
    git -C "$root" show-ref -q --verify "refs/remotes/$base" || base=origin/main
    made=$(herdr worktree create --cwd "$root" --branch "$branch" --base "$base" --path "$dir" --label "$label" --focus 2>&1) || fail "$made"
    # A new project starts from main but must never push to it.
    git -C "$root" branch -q --unset-upstream "$branch" 2>/dev/null || true
  fi
fi
ws=$(echo "$made" | jq -r '.result.workspace.workspace_id // .result.root_pane.workspace_id')
design=$(echo "$made" | jq -r '.result.root_pane.pane_id')
pair=$(echo "$label" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9\n' '-' | sed 's/^-*//; s/-*$//')

# Tab 1: Workshop
herdr tab rename "$(echo "$made" | jq -r '.result.root_pane.tab_id')" Workshop >/dev/null
herdr pane rename "$design" sana >/dev/null
if ls "$dir"/docs/rfc-*/README.md >/dev/null 2>&1; then
  rfc=$(herdr pane split "$design" --direction right --ratio 0.5 --cwd "$dir" | jq -r '.result.pane.pane_id')
  herdr pane rename "$rfc" rfcs >/dev/null
  herdr pane run "$rfc" "glow -s ~/.config/glow/solarized.json -w 90 docs" >/dev/null
fi
herdr pane run "$design" "claude --agent sana --name sana-$pair" >/dev/null

# Tab 2: Mission Control
chitti=$(herdr tab create --workspace "$ws" --cwd "$dir" --label "Mission Control" --no-focus | jq -r '.result.root_pane.pane_id')
herdr pane rename "$chitti" chitti >/dev/null
herdr pane run "$chitti" "claude --agent chitti --name chitti-$pair" >/dev/null

herdr pane focus --pane "$design" --direction left >/dev/null 2>&1 || true
