#!/usr/bin/env bash
# The Mission Control dashboard (left pane of ctrl+b i, see mission.sh).
# Reads git and GitHub only (no AI). Refreshes every minute.
#   r  refresh now     q  close Mission Control
# Usage: board.sh [dir]   dir = a repo, or ~/code for every repo (default: ~/code)
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

e=$'\033'
blue="$e[38;2;82;158;249m"; yellow="$e[38;2;212;154;10m"; red="$e[38;2;248;98;101m"
green="$e[38;2;148;177;9m"; teal="$e[38;2;50;185;170m"; grey="$e[38;2;110;139;149m"
text="$e[38;2;197;209;209m"; bold="$e[1m"; off="$e[0m"

dir=${1:-$HOME/code}
if git -C "$dir" rev-parse --show-toplevel >/dev/null 2>&1; then
  repos=$(git -C "$dir" rev-parse --show-toplevel)
else
  # Every git repo in the folder, skipping worktrees (their .git is a file, not a folder).
  repos=$(for d in "$dir"/*/; do [ -d "$d.git" ] && echo "${d%/}"; done)
fi

# One PR per line: "<needs|running|broken><TAB>#<n> <title>"
classify='.[] | (
  [.statusCheckRollup[]? | (.conclusion // .state // "")] as $c |
  if any($c[]; test("FAILURE|ERROR|CANCELLED|TIMED_OUT|ACTION_REQUIRED")) then "broken"
  elif any(.statusCheckRollup[]?; ((.status // "COMPLETED") != "COMPLETED") or ((.state // "") | test("PENDING|EXPECTED"))) then "running"
  elif ([.labels[]?.name] | index("needs-you")) or (.isDraft | not) then "needs"
  else "running" end
) + "\t#\(.number) \(.title[0:44])"'

draw() {
  local out="" n_needs=0 n_run=0 n_broken=0 repo name trees prs issues line
  for repo in $repos; do
    name=$(basename "$repo")
    trees=$(( $(git -C "$repo" worktree list --porcelain 2>/dev/null | grep -c '^worktree ') - 1 ))
    prs=$(cd "$repo" && gh pr list --state open --limit 30 \
          --json number,title,isDraft,statusCheckRollup,labels 2>/dev/null | jq -r "$classify" 2>/dev/null)
    issues=$(cd "$repo" && gh issue list --state open --label needs-you --limit 10 \
          --json number,title --jq '.[] | "#\(.number) \(.title[0:44])"' 2>/dev/null)

    out+="  ${bold}${text}${name}${off}\n"
    local quiet=1
    while IFS= read -r line; do [ -z "$line" ] && continue
      out+="    ${blue}●${off} ${text}${line}${off}\n"; n_needs=$((n_needs+1)); quiet=0
    done <<< "$(printf '%s\n' "$prs" | sed -n 's/^needs	//p'; printf '%s\n' "$issues")"
    while IFS= read -r line; do [ -z "$line" ] && continue
      out+="    ${red}✕${off} ${text}${line}${off}  ${red}CI failed${off}\n"; n_broken=$((n_broken+1)); quiet=0
    done <<< "$(printf '%s\n' "$prs" | sed -n 's/^broken	//p')"
    while IFS= read -r line; do [ -z "$line" ] && continue
      out+="    ${yellow}◐${off} ${grey}${line}${off}\n"; n_run=$((n_run+1)); quiet=0
    done <<< "$(printf '%s\n' "$prs" | sed -n 's/^running	//p')"
    if [ "$trees" -gt 0 ]; then
      out+="    ${yellow}◐${off} ${grey}${trees} ticket(s) in worktrees${off}\n"; n_run=$((n_run+trees)); quiet=0
    fi
    [ "$quiet" = 1 ] && out+="    ${green}✓${off} ${grey}all quiet${off}\n"
    out+="\n"
  done

  printf '%s[H%s[2J' "$e" "$e"
  printf '\n  %s%s󰀘  Mission Control%s   %s%s%s\n\n' "$bold" "$teal" "$off" "$grey" "$(date '+%a %H:%M')" "$off"
  printf '  %s● %d needs you%s   %s✕ %d broken%s   %s◐ %d running%s\n\n' \
    "$blue" "$n_needs" "$off" "$red" "$n_broken" "$off" "$yellow" "$n_run" "$off"
  printf "%b" "$out"
  printf '  %sr refresh · q close%s' "$grey" "$off"
}

quit() {
  printf '%s[?25h' "$e"
  ws=$(herdr pane current 2>/dev/null | jq -r '.result.pane.workspace_id // empty')
  case $(herdr workspace get "$ws" 2>/dev/null | jq -r '.result.workspace.label // .result.label // empty') in
    "Mission Control"*) herdr workspace close "$ws" >/dev/null 2>&1 ;;
  esac
  exit 0
}
trap quit INT TERM
printf '%s[?25l' "$e"

while true; do
  draw
  if [ ! -t 0 ]; then printf '\n'; exit 0; fi   # not a terminal (a test): draw once
  read -rsn1 -t 60 key
  [ "$key" = q ] && quit
done
