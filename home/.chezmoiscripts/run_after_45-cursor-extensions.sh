#!/usr/bin/env bash
set -euo pipefail

export PATH="$PATH:$HOME/Applications/Cursor.app/Contents/Resources/app/bin:/Applications/Cursor.app/Contents/Resources/app/bin"
command -v cursor >/dev/null || exit 0

installed="$(cursor --list-extensions)"
while read -r ext; do
  grep -qxFi -- "$ext" <<<"$installed" || cursor --install-extension "$ext" --force </dev/null
done <"$HOME/.cursor/extensions.txt"
