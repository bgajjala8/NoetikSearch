#!/bin/sh
# Link claude/ into ~/.claude. Existing real files are backed up as <name>.bak.
# Usage: ./install.sh          link everything
#        ./install.sh --dry    show what it would do
set -eu

repo=$(cd "$(dirname "$0")" && pwd)
dest="$HOME/.claude"
dry=${1:-}

link() {  # link <source in repo> <target>
  src=$1 dst=$2
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok      $dst"
    return
  fi
  if [ "$dry" = "--dry" ]; then
    echo "would   $dst -> $src"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak"
    echo "backup  $dst.bak"
  fi
  ln -s "$src" "$dst"
  echo "linked  $dst"
}

link "$repo/claude/CLAUDE.md" "$dest/CLAUDE.md"

for dir in "$repo"/claude/skills/*/; do
  name=$(basename "$dir")
  link "$repo/claude/skills/$name" "$dest/skills/$name"
done

for file in "$repo"/claude/agents/*.md; do
  link "$file" "$dest/agents/$(basename "$file")"
done
