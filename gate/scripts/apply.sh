#!/usr/bin/env bash
# Turns auto-merge on or off for one PR. The gate's claims on auto-merge
# follow its own login, SELF: it turns off auto-merge SELF turned on, and
# treats auto-merge turned on by a login in ADOPT (its predecessors, e.g. a
# retired in-repo gate) as its own, taking it over while every condition
# holds. Anyone else's auto-merge is theirs. After enabling, it reads the
# enabler back and fails closed if it isn't SELF. A PR that merges or
# closes during the run is a success either way: nothing is left armed.
# Env: REPO, PR, URL, HEAD_SHA, AUTO_BY, WANT, WHY, REPO_OK, REVIEW_OK,
# METHOD, SELF, ADOPT (space-separated logins, may be empty), GH_TOKEN.
set -euo pipefail
# shellcheck disable=SC2153 # WANT and WHY come from the environment
want=$WANT why=$WHY
if [ "$want" = on ] && [ "$REPO_OK" != success ]; then want=off why="the repo settings check failed"; fi
if [ "$want" = on ] && [ "$REVIEW_OK" != success ]; then want=off why="dependency review failed"; fi

# Whose auto-merge is on: none, self, adopted (a predecessor's) or other.
owner=none
if [ -n "$AUTO_BY" ]; then
  owner=other
  if [ "$AUTO_BY" = "$SELF" ]; then
    owner=self
  else
    read -ra adopted <<<"${ADOPT:-}" # an array, so "[bot]" never globs
    for login in "${adopted[@]}"; do
      if [ "$login" = "$AUTO_BY" ]; then owner=adopted; fi
    done
  fi
fi

# GitHub's text is logged as data (MG-FR-007), like facts.sh does.
oneline() { printf '%s' "$1" | tr '\000-\037\177' ' '; }

# Turns auto-merge off. If GitHub refuses because the PR merged, closed or
# was disarmed meanwhile, that's success; finished=true says the PR merged
# or closed. Fails only if the PR is still armed or can't be read.
finished=false
disable() {
  gh pr merge --disable-auto "$URL" && return 0
  local got merged state armed
  got=$(gh api "repos/$REPO/pulls/$PR" --jq '"\(.merged) \(.state) \(.auto_merge != null)"') || {
    echo "::error::couldn't turn auto-merge off for $URL or read it back; turn it off by hand"
    return 1
  }
  read -r merged state armed <<<"$got"
  if [ "$merged" = true ]; then
    echo "merged during the run: nothing to turn off"; finished=true
  elif [ "$state" = closed ]; then
    echo "closed during the run: nothing to turn off"; finished=true
  elif [ "$armed" = false ]; then
    echo "auto-merge was already off"
  else
    echo "::error::couldn't turn auto-merge off for $URL; turn it off by hand"
    return 1
  fi
}

enable() {
  gh pr merge --auto "--$METHOD" --match-head-commit "$HEAD_SHA" "$URL"
  # Read the enabler back: if it isn't SELF (a wrong gate-login, say), the
  # breaker and the cooldown re-checks couldn't turn this auto-merge off
  # later, so turn it off now and fail. gh merges at once instead of
  # enabling when nothing is left to wait for; that merge is SELF's too. A
  # PR closed meanwhile has no auto-merge left to turn off.
  local got merged state by
  got=$(gh api "repos/$REPO/pulls/$PR" --jq '"\(.merged) \(.state) \(.auto_merge.enabled_by.login // "")"') || got="unreadable unreadable "
  read -r merged state by <<<"$got"
  if [ "$merged" = true ]; then
    echo "merged at once: nothing was left to wait for"
  elif [ "$state" = closed ]; then
    echo "closed during the run: no auto-merge left to turn off"
  elif [ "$by" = "$SELF" ]; then
    echo "auto-merge on for $HEAD_SHA"
  else
    [ "$merged" != unreadable ] || echo "::error::couldn't read $URL back after enabling auto-merge"
    local outcome="turned it off"
    if ! disable; then
      outcome="it is still on, so turn it off by hand"
    elif [ "$finished" = true ]; then
      outcome="the PR has since merged or closed"
    fi
    echo "::error::auto-merge read back as enabled by '$(oneline "${by:-nobody}")', not the gate login '$SELF'; $outcome. Is gate-login right?"
    exit 1
  fi
}

if [ "$want" = on ]; then
  case $owner in
    none) enable ;;
    self) echo "auto-merge is already on (by $SELF)" ;;
    adopted)
      echo "taking over auto-merge from $AUTO_BY"
      disable
      [ "$finished" = true ] || enable
      ;;
    other) echo "auto-merge is already on (by $AUTO_BY); leaving it" ;;
  esac
elif [ "$owner" = self ] || [ "$owner" = adopted ]; then
  disable
  [ "$finished" = true ] || echo "auto-merge off${AUTO_BY:+ (was on by $AUTO_BY)}: $why"
else
  # Auto-merge someone else turned on is theirs to turn off.
  echo "left as is${AUTO_BY:+ (auto-merge on by $AUTO_BY)}: $why"
fi
