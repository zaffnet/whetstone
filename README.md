# whetstone

macOS dotfiles, coding agent skills and reviewers, and a Python project template.

| Path | Contents |
| --- | --- |
| `home/` | Dotfiles and setup scripts, applied with [chezmoi](https://chezmoi.io) |
| `AGENTS.md` | Instructions shared by Claude Code, Codex, and Cursor |
| `skills/`, `agents/` | Agent skills and reviewer subagents |
| `hooks/`, `bin/` | Type-check hook and command-line scripts |
| `template/project/` | [Copier](https://copier.readthedocs.io) template for Python projects |

## Set up a Mac

Applying overwrites existing dotfiles, installs Homebrew and the `Brewfile`, and changes macOS
settings. Review `home/` first.

```bash
git clone https://github.com/zaffnet/whetstone.git
cd whetstone
brew install chezmoi just uv
just bootstrap
```

Shell files read private values from `~/.zsh_secrets`, `~/.zshrc.local`, and `~/.gitconfig.local`,
which are never committed. `home/dot_zsh_secrets.example` lists the API keys.

Preview later changes with `just diff` and apply them with `just apply`. `just sync` copies edits
made to the live files back into the repo.

## Create a Python project

```bash
uvx copier copy gh:zaffnet/whetstone my-project
```

Run `uvx copier update` in the project to take a newer template release.

## Install only the skills and reviewers

```bash
claude plugin marketplace add zaffnet/whetstone
claude plugin install whetstone@whetstone
```

## Develop

`just install` sets up the pre-commit hooks, and `just lint` runs them on every file.
