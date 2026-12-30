#!/usr/bin/env bash
input=$(cat)
cd "$(jq -r '.workspace.current_dir // .cwd // "."' <<<"$input")" || exit
export GIT_OPTIONAL_LOCKS=0

branch='' arrows=''
if git rev-parse --git-dir &>/dev/null; then
  branch=$(git symbolic-ref --short -q HEAD || printf '@%s' "$(git rev-parse --short HEAD)")
  git diff-index --quiet HEAD -- 2>/dev/null || branch+='*'
  read -r behind ahead < <(git rev-list --left-right --count '@{u}...HEAD' 2>/dev/null)
  ((behind > 0)) && arrows+="⇣$behind"
  ((ahead > 0)) && arrows+="⇡$ahead"
fi

jq -r -L "${BASH_SOURCE[0]%/*}" --arg branch "$branch" --arg arrows "$arrows" \
  'include "statusline"; session($branch; $arrows)' <<<"$input"
