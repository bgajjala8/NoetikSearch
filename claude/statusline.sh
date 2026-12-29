#!/bin/bash
# Powerline status line for Claude Code (Solarized colors, Nerd Font glyphs).
# Segments: dir | git branch (yellow when dirty) | model | context bar
input=$(cat)
JQ=$(command -v jq || echo /usr/bin/jq)
dir=$(echo "$input" | $JQ -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | $JQ -r '.model.display_name // empty')
used=$(echo "$input" | $JQ -r '.context_window.used_percentage // empty')

fg() { printf '\033[38;2;%sm' "$1"; }
bg() { printf '\033[48;2;%sm' "$1"; }
R='\033[0m'; SEP=$'\ue0b0'
BLUE='38;139;210'; GREEN='133;153;0'; YELLOW='181;137;0'; VIOLET='108;113;196'
BASE02='7;54;66'; CYAN='42;161;152'; RED='220;50;47'; LIGHT='253;246;227'; DARK='0;43;54'

out=""; prev=""
seg() {  # seg <bg> <fg> <text>
  if [ -n "$prev" ]; then out+="$(bg "$1")$(fg "$prev")$SEP"; fi
  out+="$(bg "$1")$(fg "$2") $3 "; prev=$1
}

[ -n "$dir" ] && seg "$BLUE" "$LIGHT" $'\uf07c '"$(basename "$dir")"

if [ -n "$dir" ] && git -C "$dir" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$dir" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null || git -C "$dir" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
  color=$GREEN; mark=""
  if [ -n "$(git -C "$dir" --no-optional-locks status --porcelain 2>/dev/null | head -n1)" ]; then color=$YELLOW; mark=" !"; fi
  seg "$color" "$DARK" $'\ue725 '"$branch$mark"
fi

[ -n "$model" ] && seg "$VIOLET" "$LIGHT" $'\U000f06a9 '"$model"

if [ -n "$used" ]; then
  pct=$(printf '%.0f' "$used"); filled=$(( pct / 10 )); bar=""
  for i in 1 2 3 4 5 6 7 8 9 10; do [ "$i" -le "$filled" ] && bar+="█" || bar+="░"; done
  c=$CYAN; [ "$pct" -ge 50 ] && c=$YELLOW; [ "$pct" -ge 80 ] && c=$RED
  seg "$BASE02" "$c" "$bar $pct%"
fi

[ -n "$prev" ] && out+="$R$(fg "$prev")$SEP$R"
printf '%b\n' "$out"
