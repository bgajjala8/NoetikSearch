#!/bin/sh
# Bound to ctrl+b i in config.toml: a pop-up board of what needs you, from git and
# GitHub only (no AI, so it opens fast). Inside a repo it shows that repo; anywhere
# else it shows every repo in ~/code. Any key closes it.
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

blue=$(printf '\033[38;2;82;158;249m'); yellow=$(printf '\033[38;2;212;154;10m')
red=$(printf '\033[38;2;248;98;101m'); grey=$(printf '\033[38;2;110;139;149m')
bold=$(printf '\033[1m'); off=$(printf '\033[0m')

cwd=$(herdr pane current 2>/dev/null | jq -r '.result.pane.foreground_cwd // .result.pane.cwd // empty')
here=$(git -C "${cwd:-$PWD}" rev-parse --show-toplevel 2>/dev/null || true)

if [ -n "$here" ]; then
  repos=$here
else
  # Every git repo in ~/code, skipping worktrees (their .git is a file, not a folder).
  repos=$(for d in "$HOME"/code/*/; do [ -d "$d.git" ] && echo "${d%/}"; done)
fi

# One PR per line: "<needs|running|broken>\t#<n> <title>"
classify='.[] | (
  [.statusCheckRollup[]? | (.conclusion // .state // "")] as $c |
  if any($c[]; test("FAILURE|ERROR|CANCELLED|TIMED_OUT|ACTION_REQUIRED")) then "broken"
  elif any(.statusCheckRollup[]?; ((.status // "COMPLETED") != "COMPLETED") or ((.state // "") | test("PENDING|EXPECTED"))) then "running"
  elif ([.labels[]?.name] | index("needs-you")) or (.isDraft | not) then "needs"
  else "running" end
) + "\t#\(.number) \(.title[0:48])"'

printf '\n  %sInbox%s\n\n' "$bold" "$off"
for repo in $repos; do
  name=$(basename "$repo")
  trees=$(git -C "$repo" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')
  trees=$((trees - 1))
  prs=$(cd "$repo" && gh pr list --state open --limit 30 \
        --json number,title,isDraft,statusCheckRollup,labels 2>/dev/null | jq -r "$classify" 2>/dev/null)
  issues=$(cd "$repo" && gh issue list --state open --label needs-you --limit 10 \
        --json number,title --jq '.[] | "#\(.number) \(.title[0:48])"' 2>/dev/null)

  needs=$(printf '%s\n' "$prs" | sed -n 's/^needs	//p')
  running=$(printf '%s\n' "$prs" | sed -n 's/^running	//p')
  broken=$(printf '%s\n' "$prs" | sed -n 's/^broken	//p')

  printf '  %s%s%s\n' "$bold" "$name" "$off"
  quiet=1
  if [ -n "$needs$issues" ]; then
    quiet=0
    printf '%s\n%s\n' "$needs" "$issues" | sed '/^$/d' | while IFS= read -r l; do
      printf '    %s● NEEDS YOU%s  %s\n' "$blue" "$off" "$l"; done
  fi
  if [ "$trees" -gt 0 ] || [ -n "$running" ]; then
    quiet=0
    [ "$trees" -gt 0 ] && printf '    %s◐ RUNNING%s    %s ticket(s) in worktrees\n' "$yellow" "$off" "$trees"
    printf '%s\n' "$running" | sed '/^$/d' | while IFS= read -r l; do
      printf '    %s◐ RUNNING%s    %s\n' "$yellow" "$off" "$l"; done
  fi
  if [ -n "$broken" ]; then
    quiet=0
    printf '%s\n' "$broken" | while IFS= read -r l; do
      printf '    %s✕ BROKEN%s     %s\n' "$red" "$off" "$l"; done
  fi
  [ "$quiet" = 1 ] && printf '    %sall quiet%s\n' "$grey" "$off"
  printf '\n'
done

printf '  %sany key closes%s ' "$grey" "$off"
if [ -t 0 ]; then
  old=$(stty -g); stty -icanon -echo
  dd bs=1 count=1 >/dev/null 2>&1
  stty "$old"
fi
