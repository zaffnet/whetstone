---
name: sync-machine-config-to-repo
description: "Find dotfiles, configs, apps, and packages on this Mac that whetstone does not manage yet, add the worthwhile ones on a branch, and open a PR. Use only when the user runs /sync-machine-config-to-repo."
disable-model-invocation: true
user-invocable: true
argument-hint: "[--report-only]"
tools: Read Edit Write Glob Grep Bash AskUserQuestion
effort: high
---

# sync-machine-config-to-repo

The goal is that `just apply` on a second machine reproduces more of this one. With
`--report-only`, scan and report without editing, deleting, or opening a PR.

## Preflight

Work from the repo root and pass `--source .` to every `chezmoi` call. Stop unless the tree
is clean, HEAD equals `origin/main`, and `chezmoi --source . status --exclude=scripts` is empty.
Never read or manage `/Library/Managed Preferences` or fleet software.

## Scan

Compare against `chezmoi --source . managed --include=files,symlinks`:

- Dotfiles in `~`, everything in `~/.config`, and hand-edited settings in
  `~/Library/Application Support` for iTerm2, Cursor, Code, and Claude.
- `brew leaves`, `brew list --cask`, `uv tool list`, and `npm ls -g --depth=0` against the Brewfile.

Skip caches, logs, histories, session state, and generated files.

## Secrets

This repo is public. Keep out tokens, keys, private hostnames and URLs, account ids, role names,
other people's names, and paths under `/Users/<name>/`. gitleaks catches known secret shapes
only, so read every line, comments included, before adding it.

- Never open or manage `~/.ssh` keys, `~/.config/gh/hosts.yml`, `~/.docker/config.json`,
  `~/.claude.json`, `~/.codex/auth.json`, or `~/.config/chezmoi`.
- For a hand-edited credential file, write only the variable names to an `.example` file and list
  the real path in `.chezmoiignore`. Do not run `chezmoi add` on it: that copies the values.
- Machine-specific values go in `[data.work]` in `~/.config/chezmoi/chezmoi.toml`,
  `~/.zshrc.local`, `~/.gitconfig.local`, or `~/.zsh_secrets`. Give the user the lines to paste.

## Add

Ask the user about unclear items with AskUserQuestion. Create a branch before the first edit,
then run `chezmoi --source . re-add` and `chezmoi --source . add` for each new file. Use a `.tmpl` when
any part varies by machine, and a plain file when an app rewrites it, because `re-add` skips
templates. State set by a command goes in `.chezmoiscripts/`.

Read every hunk of `chezmoi --source . --no-pager diff --exclude=scripts` before applying. Stop if
one deletes a file, replaces a directory with a symlink, or overwrites a live edit.

Run `just lint` and `just apply`, confirm the status is empty again, then commit and open the PR.
To undo an apply, run `git switch main && just apply`.

## Report

List what was added, what was left out and why, and stale backups (`*.bak*`, `.zcompdump*`) with
path and size. Delete only the exact backup paths the user approves.
