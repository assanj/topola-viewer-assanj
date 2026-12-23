#!/usr/bin/env bash
# Sync the fork with PeWu/topola-viewer without losing GrandaFamilio changes.
#
# Branch model:
#   master        - clean mirror of PeWu/topola-viewer:master (only fast-forward syncs)
#   grandafamilio - integration/deploy branch: master + feature + fork UI/docs/tooling
#   feat/...      - clean feature branches for upstream pull requests
#
# Requires remotes:
#   origin - https://github.com/PeWu/topola-viewer.git
#   myfork - https://github.com/assanj/topola-viewer-assanj.git
# (Override with UPSTREAM_REMOTE / FORK_REMOTE env vars.)
set -euo pipefail

cd "$(dirname "$0")/.."

UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-origin}"
FORK_REMOTE="${FORK_REMOTE:-myfork}"

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Working tree is not clean. Commit or stash changes first." >&2
  exit 1
fi

echo "1/5 Fetching $UPSTREAM_REMOTE/master..."
git fetch "$UPSTREAM_REMOTE" master

echo "2/5 Updating local master mirror (fast-forward only)..."
git switch master
git merge --ff-only "$UPSTREAM_REMOTE/master"

echo "3/5 Pushing master mirror to $FORK_REMOTE..."
git push "$FORK_REMOTE" master

echo "4/5 Merging master into grandafamilio..."
git switch grandafamilio
if ! git merge --no-edit master; then
  echo
  echo "Merge conflicts in grandafamilio. Resolve them, commit, then:" >&2
  echo "  git push $FORK_REMOTE grandafamilio" >&2
  exit 1
fi

echo "5/5 Pushing grandafamilio (triggers the GitHub Pages deploy)..."
git push "$FORK_REMOTE" grandafamilio

echo "Done. Upstream changes are merged; fork changes are preserved."
