#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors
load_plugin helpers

local tmp="$(mktemp -d)"
trap 'command rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/proj" "$tmp/empty"
print -r -- '#!/bin/sh
echo "rustc 1.82.0 (f6e511eec 2024-10-15)"' >| "$tmp/bin/rustc"
chmod +x "$tmp/bin/rustc"
: >| "$tmp/proj/Cargo.toml"
path=( "$tmp/bin" $path )

cd "$tmp/proj"
load_plugin pr-rust
run_hooks

assert_match '1\.82\.0$' "$(plain "$pr_rust")" 'version shown inside a Cargo project'

PR_RUST_SYMBOL=X
run_hooks
assert_match 'X 1\.82\.0$' "$(plain "$pr_rust")" 'PR_RUST_SYMBOL set after load is used'

PR_RUST_SYMBOL='%'
run_hooks
assert_match '%' "$(plain "$pr_rust")" 'a literal % in the symbol is shown'
assert_eq 0 "$(plain "$pr_rust" | grep -c '%{')" 'a literal % does not open a prompt escape'
PR_RUST_SYMBOL=X

cd "$tmp/empty"
run_hooks
assert_eq '' "$pr_rust" 'empty without Cargo.toml'

harness_finish
