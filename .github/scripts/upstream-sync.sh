#!/usr/bin/env bash
# Opens or refreshes a pull request that merges the upstream repository's default branch into this
# fork's main. Run by .github/workflows/upstream-sync.yml; see docs/development.md#syncing-with-upstream.
#
# - Nothing new upstream (its branch is already in main): exit without touching anything.
# - Clean merge: the upstream-sync branch is main plus one merge commit, so CI tests exactly what
#   would land. When the job uses the built-in token, its push opens no CI runs of its own, so this
#   script starts CI and Agent CLI lifecycle on the branch (macOS off; the nightly run covers macOS).
# - Conflicts: the upstream-sync branch is upstream's branch as-is, and the pull request says that
#   the conflicts need resolving by hand.
#
# Needs: UPSTREAM_REPO (owner/name), UPSTREAM_BRANCH, BASE_BRANCH, GITHUB_REPOSITORY, GH_TOKEN,
# DISPATCH_CI ("true" to start CI runs), and a checkout of BASE_BRANCH with full history.
set -euo pipefail

SYNC_BRANCH=upstream-sync
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

git fetch --quiet origin "$BASE_BRANCH"
git fetch --quiet "https://github.com/$UPSTREAM_REPO.git" "$UPSTREAM_BRANCH"
upstream_sha="$(git rev-parse FETCH_HEAD)"
short="${upstream_sha:0:7}"

if git merge-base --is-ancestor "$upstream_sha" "origin/$BASE_BRANCH"; then
  echo "Nothing to accept: $UPSTREAM_REPO@$short is already in $BASE_BRANCH."
  exit 0
fi

ahead="$(git rev-list --count "origin/$BASE_BRANCH..$upstream_sha")"
log="$(git log --no-merges --format='- %h %s' "origin/$BASE_BRANCH..$upstream_sha" | head -50)"
workflow_files="$(git diff --name-only "origin/$BASE_BRANCH...$upstream_sha" -- .github/workflows | head -20)"

git checkout --quiet -B "$SYNC_BRANCH" "origin/$BASE_BRANCH"
if git merge --no-ff --quiet -m "chore: merge upstream $UPSTREAM_REPO $UPSTREAM_BRANCH ($short)" \
    -m "Automated weekly sync. Brings in $ahead upstream commit(s)." "$upstream_sha"; then
  clean=true
else
  git merge --abort
  git checkout --quiet -B "$SYNC_BRANCH" "$upstream_sha"
  clean=false
fi

if ! git push --quiet --force origin "HEAD:refs/heads/$SYNC_BRANCH"; then
  if [[ -n "$workflow_files" ]]; then
    echo "::error title=Upstream changes workflow files::The built-in token cannot push changes to .github/workflows. Add a repository secret UPSTREAM_SYNC_TOKEN (a fine-grained token with Contents, Pull requests and Workflows write on this repository) and re-run. Files: $(tr '\n' ' ' <<< "$workflow_files")"
  fi
  exit 1
fi

if [[ "$clean" == true ]]; then
  status="Merges cleanly. CI runs on the merge commit, which is exactly what lands."
else
  status="**Conflicts with \`$BASE_BRANCH\`.** This branch is upstream as-is. Resolve the conflicts (in the GitHub UI, or locally: \`git merge upstream/$UPSTREAM_BRANCH\` on a branch from \`$BASE_BRANCH\`), and check that the fork's CI changes survive."
fi
body="$(cat <<EOF
Weekly sync with [$UPSTREAM_REPO](https://github.com/$UPSTREAM_REPO): $ahead new commit(s) up to \`$short\`.

$status

**Land with "Create a merge commit"**, not squash or rebase, so upstream's history is kept and the next sync starts from here.

Before merging, check the changes against the AGENTS.md hard rules (stdlib only, Windows, server security, locked atomic \`ROADMAP.md\` writes, settings in the user state directory).

<details><summary>Upstream commits</summary>

$log
</details>
EOF
)"

pr="$(gh api -X GET "repos/$GITHUB_REPOSITORY/pulls" -f head="${GITHUB_REPOSITORY%%/*}:$SYNC_BRANCH" -f state=open --jq '.[0].number // empty')"
if [[ -n "$pr" ]]; then
  gh api -X PATCH "repos/$GITHUB_REPOSITORY/pulls/$pr" -f body="$body" --silent
  echo "Updated pull request #$pr."
else
  pr="$(gh api "repos/$GITHUB_REPOSITORY/pulls" -f title="chore: sync with upstream $UPSTREAM_REPO" \
    -f head="$SYNC_BRANCH" -f base="$BASE_BRANCH" -f body="$body" --jq .number)"
  echo "Opened pull request #$pr."
fi

if [[ "$clean" == true && "$DISPATCH_CI" == true ]]; then
  for wf in ci.yml agents.yml; do
    gh api -X POST "repos/$GITHUB_REPOSITORY/actions/workflows/$wf/dispatches" \
      -f ref="$SYNC_BRANCH" -f "inputs[macos]=off"
  done
  echo "Started CI and Agent CLI lifecycle on $SYNC_BRANCH."
fi
