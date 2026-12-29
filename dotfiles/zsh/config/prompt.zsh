# Native zsh prompt approximating the fish tide v6 setup:
#   ╭─ [ pwd: blue block ][ git: green block, yellow when dirty ]
#   ╰─ ❯ (green, red on failure)        status  duration>3s  jobs  user@host(ssh)  time
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' unstagedstr '!'
zstyle ':vcs_info:git:*' formats '%b|%c%u%m'
zstyle ':vcs_info:git:*' actionformats '%b %a|%c%u%m'
zstyle ':vcs_info:git*+set-message:*' hooks git-untracked
+vi-git-untracked() {
  [[ -n $(git ls-files --others --exclude-standard --directory --no-empty-directory 2>/dev/null | head -1) ]] \
    && hook_com[misc]+='?'
}

typeset -g _p_start _p_dur _p_venv
_p_preexec() { _p_start=$EPOCHREALTIME }
_p_precmd() {
  local -i ms=0
  [[ -n $_p_start ]] && ms=$(( (EPOCHREALTIME - _p_start) * 1000 ))
  _p_start=
  _p_dur=
  if (( ms >= 3000 )); then
    local -i s=$(( ms / 1000 ))
    (( s >= 60 )) && _p_dur="$(( s / 60 ))m $(( s % 60 ))s" || _p_dur="${s}s"
    _p_dur="%F{8}${_p_dur}%f "
  fi
  _p_venv=
  [[ -n $VIRTUAL_ENV ]] && _p_venv="%F{4}(${VIRTUAL_ENV:t})%f "
  vcs_info
  _p_build_left
}

# Powerline segments (Nerd Font glyphs, Solarized colors for a dark background)
_P_SEP=$'\ue0b0' _P_DIR=$'\uf07c' _P_GIT=$'\ue725'
_p_build_left() {
  local dir='%(5~|…/%3~|%~)'
  _p_left="%K{#268bd2}%F{#fdf6e3} $_P_DIR $dir "
  if [[ -n $vcs_info_msg_0_ ]]; then
    local branch=${vcs_info_msg_0_%%|*} marks=${vcs_info_msg_0_#*|} bg='#859900'
    [[ -n $marks ]] && bg='#b58900'
    _p_left+="%K{$bg}%F{#268bd2}$_P_SEP%F{#002b36} $_P_GIT $branch${marks:+ $marks} %k%F{$bg}$_P_SEP%f"
  else
    _p_left+="%k%F{#268bd2}$_P_SEP%f"
  fi
}
zmodload zsh/datetime
add-zsh-hook preexec _p_preexec
add-zsh-hook precmd _p_precmd

setopt PROMPT_SUBST
_p_ctx='' ; [[ -n $SSH_CONNECTION ]] && _p_ctx=' %F{3}%n@%m%f'
PROMPT=$'%F{8}╭─%f ${_p_left}\n%F{8}╰─%f %(?.%F{10}.%F{9})❯%f '
RPROMPT='%(?..%F{1}✘ %?%f )${_p_dur}%(1j.%F{6}✦%j%f .)${_p_venv}'"$_p_ctx"'%F{8}%*%f'
ZLE_RPROMPT_INDENT=0
