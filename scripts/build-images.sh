#!/usr/bin/env bash
# Builds the images of the API and the web client from their submodules.
# Each image is tagged with the submodule commit (plus "-dirty" when it has uncommitted changes) and "latest".
# Usage: scripts/build-images.sh [sale-project-api] [sale-project-web]   (both when no argument is given)
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

build() {
  local name="$1"
  local dir="$root/$name"
  if [[ ! -f "$dir/Dockerfile" ]]; then
    echo "No Dockerfile in $dir (run: git submodule update --init)" >&2
    exit 1
  fi
  local tag
  tag="$(git -C "$dir" rev-parse --short HEAD)"
  if [[ -n "$(git -C "$dir" status --porcelain)" ]]; then
    tag="$tag-dirty"
  fi
  echo "Building $name:$tag"
  docker build --tag "$name:$tag" --tag "$name:latest" "$dir"
}

if [[ $# -eq 0 ]]; then
  set -- sale-project-api sale-project-web
fi
for name in "$@"; do
  build "$name"
done
