#!/usr/bin/env bash
# Builds the images of the API and the web client from the source code in the local folders, as it is now:
# whatever branch is checked out, uncommitted changes included. Nothing is fetched from GitHub.
# Each image is tagged "latest" and, when the folder is a git checkout, with its commit
# (plus "-dirty" when it has uncommitted changes).
# Usage: scripts/build-images.sh [sale-project-api] [sale-project-web]   (both when no argument is given)
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

build() {
  local name="$1"
  local dir="$root/$name"
  if [[ ! -f "$dir/Dockerfile" ]]; then
    echo "No Dockerfile in $dir (unknown image, or the folder is empty: run git submodule update --init)" >&2
    exit 1
  fi
  local tags=(--tag "$name:latest")
  local label="latest"
  if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local commit
    commit="$(git -C "$dir" rev-parse --short HEAD)"
    if [[ -n "$(git -C "$dir" status --porcelain)" ]]; then
      commit="$commit-dirty"
    fi
    tags+=(--tag "$name:$commit")
    label="$commit"
  fi
  echo "Building $name:$label from $dir"
  docker build "${tags[@]}" "$dir"
}

if [[ $# -eq 0 ]]; then
  set -- sale-project-api sale-project-web
fi
for name in "$@"; do
  build "$name"
done
