#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_RUST_SYMBOL:=''}

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
  zpm load zpm-zsh/helpers
fi

typeset -g pr_rust=''
typeset -g _pr_rust_key=''
typeset -g _pr_rust_version=''

function _pr_rust() {
  pr_rust=''

  (( $+commands[rustc] )) || return 0
  is-recursive-exist Cargo.toml || return 0

  # rustup picks the toolchain per directory, so the directory is part of the key.
  local key="$PWD|${commands[rustc]}"
  if [[ $key != "$_pr_rust_key" ]]; then
    local -a words=( ${(s: :)"$(command rustc --version)"} )
    _pr_rust_version=$words[2]
    _pr_rust_key=$key
  fi

  pr_rust=" %{${c[orange]}${c[bold]}%}${PR_RUST_SYMBOL//\%/%%}%{${c[reset]}%} %{${c[orange]}${c[bold]}%}$_pr_rust_version%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _pr_rust
add-zsh-hook precmd _pr_rust
_pr_rust
