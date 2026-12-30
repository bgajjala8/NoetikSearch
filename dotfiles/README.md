# dotfiles

zsh, Ghostty, herdr, Glow, git and lazygit config for macOS.
`../install.sh` links each file into place. Edit here, never in `~/.config`.

## What goes where

```
zsh/.zshrc           ~/.zshrc
zsh/.zprofile        ~/.zprofile
zsh/config/          ~/.config/zsh
ghostty/config       ~/Library/Application Support/com.mitchellh.ghostty/config.ghostty
ghostty/themes/      ~/.config/ghostty/themes
herdr/config.toml    ~/.config/herdr/config.toml
herdr/factory.sh     ~/.config/herdr/factory.sh
herdr/rfc.sh         ~/.config/herdr/rfc.sh
herdr/mission.sh     ~/.config/herdr/mission.sh
glow/solarized.json  ~/.config/glow/solarized.json
git/gitconfig        ~/.gitconfig
lazygit/config.yml   ~/Library/Application Support/lazygit/config.yml
fish/                old fish config, not in use
```

## zsh

No framework, starts in about 30 ms. `.zshrc` sources `~/.config/zsh/`:

- `env.zsh`: history, options, completion
- `path.zsh`, `aliases.zsh`, `functions.zsh`
- `prompt.zsh`: two-line powerline prompt (folder block, git block, `❯`, exit code, run time, clock)
- `plugins.zsh`: direnv, zoxide (`z`, `zi`), fzf, autosuggestions, syntax highlighting

## Ghostty

Solarized Dark - Vivid, PlemolJP Console NF at 15pt, thicker strokes, taller cells.
0.8 opacity with blur. Left Option is Alt.

## herdr

Uses Ghostty's own palette and background (`theme = "terminal"`). Every key starts with `ctrl+b`:

| Key | Does |
| --- | --- |
| `f` | Pick or start a project in the current repo. Each one gets its own workspace: tab 1 Workshop (Sana + RFCs), tab 2 Mission Control (Chitti) |
| `d` | Pop up the current repo's RFCs in Glow. `q` closes it |
| `i` | Mission Control tab: Chitti, your lead. Its agents show under the prompt; `/tasks` opens one |
| `h` `j` `k` `l` | Move between panes |
| `v` / `-` | Split side by side / top and bottom |
| `r` | Resize mode: arrows, then `esc` |
| `z` | Full screen on or off |
| `x` | Close pane |
| `b` | Hide the sidebar |
| `?` | Every key |

No prefix: `ctrl+1` Workshop, `ctrl+2` Mission Control.

## Glow

`glow/solarized.json`: colored headings with no `##` marks, gold code, teal links.

```
glow -p -s ~/.config/glow/solarized.json docs/rfc-001/README.md
```

## git

delta as the pager, zdiff3 conflicts. lazygit renders diffs with delta.

## New machine

```sh
brew install git-delta lazygit direnv fzf fd bat zoxide glow herdr jq \
  zsh-autosuggestions zsh-syntax-highlighting
git clone git@github.com:bgajjala8/noetik.git ~/code/noetik
~/code/noetik/install.sh
```

Install the PlemolJP Console NF font, then run `herdr integration install claude`.
