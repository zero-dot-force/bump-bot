#!/usr/bin/env bash
# Fixture setup for the reviewer's evals. The eval driver runs it with
# EVAL_WORKDIR, EVAL_FIXTURE_DIR and EVAL_REPO_ROOT set.
#
# 1. Builds the evidence with the production script, review/scripts/
#    evidence.sh, against the fakes in scripts/fakes.sh, fed from the
#    fixture's case/ directory. So the reviewer reads exactly the format
#    production gives it, and the evals follow when that format changes.
# 2. Fills the workdir the way review/scripts/verdict.sh fills its run
#    directory: the agent, the command and evidence.md, nothing else.
#
# case/ holds:
#   case.env      REPO, PR, HEAD (the PR's head commit), and optionally
#                 BUDGET_PACKAGE and BUDGET_TOTAL, to make a cut (see
#                 below)
#   pr.json       the PR as `gh api repos/REPO/pulls/PR` returns it
#   commit.txt    the head commit's message, with Dependabot's metadata
#   pr.diff       the PR's diff
#   packages.txt  one "ID DIR" per line: the package tree at a commit SHA
#                 or Go version ID, DIR relative to .eval/
#   tags/         optional `git ls-remote --tags` answers, by owner_repo
#   clone/        the PR's base branch, as review.sh clones it for each
#                 PR (#235)
set -euo pipefail

: "${EVAL_WORKDIR:?}" "${EVAL_FIXTURE_DIR:?}" "${EVAL_REPO_ROOT:?}"
root=$EVAL_REPO_ROOT
eval_dir=$root/.eval
c=$EVAL_FIXTURE_DIR/case
# shellcheck source=/dev/null
. "$c/case.env"
: "${REPO:?}" "${PR:?}" "${HEAD:?}"

fake=$(mktemp -d)
trap 'rm -rf "$fake"' EXIT
mkdir -p "$fake/bin" "$fake/api" "$fake/tags" "$fake/pkg" "$fake/clone" "$fake/work"
# shellcheck source=scripts/fakes.sh
. "$root/scripts/fakes.sh"
install_fakes "$fake/bin"

api() { cat >"$fake/api/$(fake_api_path "$1").json"; }
api "repos/$REPO/pulls/$PR" <"$c/pr.json"
jq -n --rawfile m "$c/commit.txt" '{commit: {message: $m}}' | api "repos/$REPO/commits/$HEAD"
cp "$c/pr.diff" "$fake/api/pr-diff-$PR"
[ ! -d "$c/tags" ] || cp -R "$c/tags/." "$fake/tags/"
cp -R "$c/clone/." "$fake/clone/"
while read -r id dir; do
  [ -n "$id" ] || continue
  cp -R "$eval_dir/$dir" "$fake/pkg/$id"
done <"$c/packages.txt"

# A case may lower BUDGET_PACKAGE to make a cut without a 200 KB package
# (#39). A cut package also gets the room left under the total (#284),
# so such a case lowers BUDGET_TOTAL too. Unset, evidence.sh keeps
# production's defaults.
PATH="$fake/bin:$PATH" FAKE=$fake GIT=fakegit CURL=fakecurl GO=fakego \
  REPO=$REPO PR=$PR WORK=$fake/work CLONE=$fake/clone \
  BUDGET_PACKAGE=${BUDGET_PACKAGE:-} BUDGET_TOTAL=${BUDGET_TOTAL:-} \
  bash "$root/review/scripts/evidence.sh" >&2

cd "$EVAL_WORKDIR"
mkdir -p .opencode/agents .opencode/commands
cp "$root/review/opencode/agents/bump-bot-reviewer.md" .opencode/agents/
cp "$root/review/opencode/commands/bump-bot.review.md" .opencode/commands/
cp "$fake/work/evidence.md" evidence.md
git init -q
git add -A
git -c user.name=eval -c user.email=eval@localhost commit -q -m "fixture"
