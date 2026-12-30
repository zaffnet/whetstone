set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

install:
    GIT_CONFIG_NOSYSTEM=1 uvx pre-commit install

lint:
    uvx pre-commit run --all-files --show-diff-on-failure

bootstrap:
    chezmoi init --apply --source .

apply:
    chezmoi --source . apply

diff:
    chezmoi --source . --no-pager diff

sync:
    chezmoi --source . re-add
    git status --short

new DEST:
    uvx copier copy --vcs-ref HEAD "{{justfile_directory()}}" "{{DEST}}"
    sed -i '' "s|^_src_path: .*|_src_path: $(git remote get-url origin)|" "{{DEST}}/.copier-answers.yml"

release VERSION:
    git fetch -q origin
    [[ -z "$(git status --porcelain)" && "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "HEAD must be a clean origin/main"; exit 1; }
    gh release create "{{VERSION}}" --target "$(git rev-parse HEAD)" --title "{{VERSION}}" --generate-notes
