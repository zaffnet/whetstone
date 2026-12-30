#!/usr/bin/env bash
set -euo pipefail

here="$(cd "${BASH_SOURCE[0]%/*}" && pwd -P)"
cd "$(jq -r '.cwd // "."')"
root="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
cd "$root"
[[ -f pyproject.toml ]] || exit 0
unset VIRTUAL_ENV

# A Stop hook runs on every turn; only files this turn touched are worth checking.
changed=()
while IFS= read -r -d '' file; do
  [[ -z "$(find "./$file" -mtime -30s)" ]] || changed+=("./$file")
done < <(
  git diff -z --name-only --diff-filter=d HEAD -- '*.py' '*.pyi' 2>/dev/null
  git ls-files -z --others --exclude-standard -- '*.py' '*.pyi'
)
((${#changed[@]})) || exit 0

checker=./run-typecheck.sh
if [[ ! -r $checker ]]; then
  checker="$here/../bin/run-typecheck.sh"
  uv run --no-sync python -c 'import mypy, basedpyright' &>/dev/null || exit 0
fi

report="$(bash "$checker" "${changed[@]}" 2>&1)" && exit 0
printf '%s\n' "The type checkers reported findings on the files the last turn changed.
Fix the root cause of each; do not silence a checker. Re-read a file before editing it.

${report:0:16000}" >&2
exit 2
