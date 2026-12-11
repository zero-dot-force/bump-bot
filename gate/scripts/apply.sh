#!/usr/bin/env bash
# Turns auto-merge on or off for one PR. It only turns off auto-merge that
# SELF (the gate's own login) turned on; anyone else's is theirs.
# Env: URL, HEAD_SHA, AUTO_BY, WANT, WHY, REPO_OK, REVIEW_OK, METHOD, SELF,
# GH_TOKEN.
set -euo pipefail
# shellcheck disable=SC2153 # WANT and WHY come from the environment
want=$WANT why=$WHY
if [ "$want" = on ] && [ "$REPO_OK" != success ]; then want=off why="the repo settings check failed"; fi
if [ "$want" = on ] && [ "$REVIEW_OK" != success ]; then want=off why="dependency review failed"; fi
if [ "$want" = on ]; then
  if [ -n "$AUTO_BY" ]; then
    echo "auto-merge is already on (by $AUTO_BY)"
  else
    gh pr merge --auto "--$METHOD" --match-head-commit "$HEAD_SHA" "$URL"
    echo "auto-merge on for $HEAD_SHA"
  fi
elif [ -n "$AUTO_BY" ] && [ "$AUTO_BY" = "$SELF" ]; then
  gh pr merge --disable-auto "$URL"
  echo "auto-merge off: $why"
else
  # Auto-merge someone else turned on is theirs to turn off.
  echo "left as is${AUTO_BY:+ (auto-merge on by $AUTO_BY)}: $why"
fi

