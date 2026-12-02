#!/usr/bin/env bash
# Builds the images of the API and the web client from the main branch of their GitHub repositories,
# so the local folders (and whatever branch they are on) are never used nor changed.
# Each image is tagged with the commit it was built from and "latest".
# The repositories are private: the token of the GitHub CLI (or GIT_AUTH_TOKEN, when set) is passed to Docker
# as a build secret, used only to clone, and never stored in the image.
# Usage: scripts/build-images.sh [sale-project-api] [sale-project-web]   (both when no argument is given)
set -euo pipefail

owner="RuddyQuispe"

branch_of() {
  case "$1" in
    sale-project-api) echo "master" ;;
    sale-project-web) echo "main" ;;
    *)
      echo "Unknown image: $1 (use sale-project-api or sale-project-web)" >&2
      exit 1
      ;;
  esac
}

build() {
  local name="$1"
  local branch
  branch="$(branch_of "$name")"
  # The exact commit is resolved first, so the tag always matches the code that was built
  local sha
  sha="$(gh api "repos/$owner/$name/commits/$branch" --jq .sha)"
  local tag="${sha:0:7}"
  echo "Building $name:$tag from $branch"
  docker buildx build --load \
    --secret id=GIT_AUTH_TOKEN,env=GIT_AUTH_TOKEN \
    --tag "$name:$tag" --tag "$name:latest" \
    "https://github.com/$owner/$name.git#$sha"
}

if [[ $# -eq 0 ]]; then
  set -- sale-project-api sale-project-web
fi
for name in "$@"; do
  branch_of "$name" >/dev/null
done

GIT_AUTH_TOKEN="${GIT_AUTH_TOKEN:-$(gh auth token)}"
# gh reads GH_TOKEN, not GIT_AUTH_TOKEN: the same token resolves the commit and clones it
GH_TOKEN="$GIT_AUTH_TOKEN"
export GIT_AUTH_TOKEN GH_TOKEN

for name in "$@"; do
  build "$name"
done
