#!/bin/sh
# Link this repo's config into place. Existing real files are backed up as <name>.bak.
# Usage: ./install.sh           link everything
#        ./install.sh --dry     show what it would do
#        ./install.sh --check   list anything not linked (a tool may have replaced a link)
set -eu

repo=$(cd "$(dirname "$0")" && pwd)
mode=${1:-}
apps="$HOME/Library/Application Support"
missing=0

link() {  # link <source in repo> <target>
  src=$1 dst=$2
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    [ "$mode" = "--check" ] || echo "ok      $dst"
    return
  fi
  case $mode in
    --check) echo "NOT LINKED  $dst"; missing=1; return ;;
    --dry)   echo "would   $dst -> $src"; return ;;
  esac
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    rm "$dst"            # an old link (e.g. the repo moved): replace it, keep any real .bak
  elif [ -e "$dst" ]; then
    rm -rf "$dst.bak"
    mv "$dst" "$dst.bak"
    echo "backup  $dst.bak"
  fi
  ln -s "$src" "$dst"
  echo "linked  $dst"
}

# --- Claude Code ---
link "$repo/claude/CLAUDE.md"     "$HOME/.claude/CLAUDE.md"
link "$repo/claude/settings.json" "$HOME/.claude/settings.json"
link "$repo/claude/statusline.sh" "$HOME/.claude/statusline.sh"
for dir in "$repo"/claude/skills/*/; do
  name=$(basename "$dir")
  link "$repo/claude/skills/$name" "$HOME/.claude/skills/$name"
done
for file in "$repo"/claude/agents/*.md; do
  link "$file" "$HOME/.claude/agents/$(basename "$file")"
done

# --- Shell and terminal ---
d="$repo/dotfiles"
link "$d/zsh/.zshrc"    "$HOME/.zshrc"
link "$d/zsh/.zprofile" "$HOME/.zprofile"
link "$d/zsh/config"    "$HOME/.config/zsh"
link "$d/ghostty/config" "$apps/com.mitchellh.ghostty/config.ghostty"
for file in "$d"/ghostty/themes/*; do
  link "$file" "$HOME/.config/ghostty/themes/$(basename "$file")"
done

# --- herdr (files only: its folder also holds sockets and logs) ---
for file in config.toml factory.sh rfc.sh board.sh mission.sh; do
  link "$d/herdr/$file" "$HOME/.config/herdr/$file"
done

# --- Other tools ---
link "$d/git/gitconfig"         "$HOME/.gitconfig"
link "$d/lazygit/config.yml"    "$apps/lazygit/config.yml"
link "$d/glow/solarized.json"   "$HOME/.config/glow/solarized.json"

if [ "$mode" = "--check" ]; then
  [ "$missing" = 0 ] && echo "All linked." || { echo "Run ./install.sh to fix."; exit 1; }
fi
