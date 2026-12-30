#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/.cursor/skills"
if [[ -d $dir && ! -L $dir ]]; then
  echo "$dir is a real directory; applying would delete it. Move what you need to ~/.agents/skills, then remove it." >&2
  exit 1
fi
