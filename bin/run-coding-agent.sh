#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
[[ ${1:-} != claude && ${1:-} != --claude ]] || shift

if [[ -f CLAUDE.local.md && -f AGENTS.md ]]; then
  cat AGENTS.md CLAUDE.local.md >AGENTS.override.md
else
  rm -f AGENTS.override.md
fi

repos="${REFERENCE_REPOS:-}"
if [[ -z $repos && -f .reference-repos ]]; then
  repos="$(grep -v '^#' .reference-repos || true)"
fi
args=(--effort high --model "${CLAUDE_MODEL:-opus}")
for repo in $repos; do
  git -C "../$repo" pull -q || echo "warning: could not pull $repo; mounting it as is" >&2
  args+=(--add-dir "../$repo")
done

exec claude "${args[@]}" "$@"
