#!/usr/bin/env zsh
#
# 见微 (jiàn wēi) — "see the small details"
# Vish Vishvanath 2026
#
# A minimal, modern zsh prompt theme that surfaces repo status at a glance.
#
# Borrowed ideas from:
#   fino-time · pure · https://gist.github.com/smileart/3750104
#
# Prompt anatomy:
#
#   ╭─[20:15:00]  user@host:~/project
#   ├ main  ✘ ~3 +2 ?1
#   ╰─⎆〉
#    ↑               ↑      ↑  ↑  ↑
#    exit status     │      │  │  └─ ?N cyan   = untracked files
#    (red "err" on   │      │  └──── +N green  = staged/added
#     non-zero)      │      └─────── ~N orange  = modified files
#                    └────────────── ✘ red      = dirty repo
#                                    ✔ green    = clean repo
#
# SSH users: hostname: prefix appears before the path.
#
# How to use: source this file from your ~/.zshrc or ~/.zlogin (or symlink it there).
# For best results, use a Powerline-patched font and a terminal with good Unicode support

setopt prompt_subst

autoload -Uz vcs_info

# ── vcs_info: version-control metadata ────────────────────────────────
zstyle ':vcs_info:*' enable hg bzr git
zstyle ':vcs_info:*:*' nvcsformats ""

# %b  branch name    %a  action (rebase/merge/…)
zstyle ':vcs_info:*:*' formats "%b"
zstyle ':vcs_info:*:*' actionformats "%b"

# ── repo info: git-status summary ─────────────────────────────────────
# Caches the result for 2 seconds to avoid re-running `git status` on
# rapid consecutive prompts (e.g. holding ↵  through blank prompts).
typeset -g __jw_git_dir=""
typeset -g __jw_git_status=""
typeset -gi __jw_git_secs=0

repo_info() {
  [[ -z "$vcs_info_msg_0_" ]] && return

  local GST=""
  if [[ "$1" == "verbose" ]]; then
    local git_status
    # ── cache lookup ──
    if [[ "$PWD" == "$__jw_git_dir" && $(( SECONDS - __jw_git_secs )) -lt 2 ]]; then
      git_status="$__jw_git_status"
    else
      git_status="$(command git status --porcelain 2>/dev/null)"
      __jw_git_dir="$PWD"
      __jw_git_status="$git_status"
      __jw_git_secs=$SECONDS
    fi

    if [[ -z "$git_status" ]]; then
      GST=" %F{green}✔%f"                              # clean
    else
      local -i untracked=0 added=0 modified=0
      local line
      while IFS= read -r line; do
        case "${line:0:2}" in
          '??') ((untracked++)) ;;
          'A ') ((added++)) ;;
          ' M'|'M '|'MM'|'AM') ((modified++)) ;;
        esac
      done <<< "$git_status"

      local parts=()
      (( modified ))  && parts+="%F{208}~${modified}%f"     # orange
      (( added ))     && parts+="%F{green}+${added}%f"      # green
      (( untracked )) && parts+="%F{cyan}?${untracked}%f"   # cyan

      GST=" %F{red}✘%f ${(j: :)parts}"                     # dirty
    fi
  fi

  echo "\n%B%F{255}├ %F{blue}${vcs_info_msg_0_%%/.}%f${GST}"
}

# ── precmd: runs before every prompt ──────────────────────────────────
precmd() {
  vcs_info
  #    time          user@host:   cwd              git info
  print -P "\n╭─[%F{039}%*%f] $(user_info)%B %~$(repo_info verbose)%f"
}

# Only show user@host: when connected over SSH
user_info() {
  if [[ -n $SSH_TTY ]]; then
    echo "%F{033}%n%f%F{239}@%f%F{033}%m%f%F{239}:%f"
  fi
}

# ── prompt char ───────────────────────────────────────────────────────
# ⎆〉 on success,  err─⌲ on non-zero exit
PROMPT='╰─%(?.⎆〉.%F{red}err─⌲%f )'




























