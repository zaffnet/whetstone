#!/usr/bin/env bash
set -euo pipefail

if git diff --cached --quiet; then
  echo 'No staged changes to commit.' >&2
  exit 1
fi

message="$(
  {
    cat <<'PROMPT'
Write a commit message for the staged diff below. Print only the message, with no code fence.

- First line: Conventional Commits, <type>(scope): <subject>, 72 characters or fewer.
- Types: feat, fix, refactor, chore, docs, test, ci, style, perf, build, revert.
- Subject: imperative mood, starts lowercase, no full stop, names the component.
- Add a body, after an empty line, unless the diff is small and self-explanatory. Say what
  changed and why. Keep lines at 100 characters or fewer and the message under 100 words.
- For a design doc, describe the design decision.
- Do not invent issue numbers, breaking changes, or claims about testing or review.
PROMPT
    git log --oneline -n 10
    git diff --cached --stat
    git diff --cached -W | head -c 500000 || true
  } | claude -p --tools '' --safe-mode --strict-mcp-config --no-session-persistence \
    --model "${CLAUDE_MODEL:-opus}" --effort high
)"
[[ -n $message ]] || exit 1

printf '%s\n' "$message"
if [[ ${1:-} != -y && ${1:-} != --yes ]]; then
  read -r -p 'Proceed? (Y/n) ' answer
  [[ -z $answer || $answer == [Yy]* ]] || exit 0
fi
git commit -m "$message"
