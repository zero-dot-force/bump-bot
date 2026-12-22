#!/usr/bin/env bash
# Gathers the gate's facts for one PR and decides whether auto-merge should
# be on. Writes key=value lines to $OUT: skip, and unless skipped head_sha,
# base_sha, base_ref, url, auto_by, want (on/off) and why.
# Env: REPO, PR, REVIEWER, COOLDOWNS, BREAKER, GH_TOKEN; NOW (epoch) in tests.
set -euo pipefail
# What GitHub returns is data (MG-FR-007): oneline turns control
# characters, line breaks included, into spaces, so a value can neither
# add a key=value line to $OUT nor start a workflow command in the log.
oneline() { printf '%s' "$1" | tr '\000-\037\177' ' '; }
out() { echo "$1=$(oneline "$2")" >>"$OUT"; }
skip() { out skip true; echo "#$PR: $1; not touching it"; exit 0; }
[ -n "$REVIEWER" ] || { echo "::error::reviewer is empty"; exit 1; }
for kv in $COOLDOWNS; do
  [[ $kv =~ ^[a-z_]+=[0-9]+$ ]] || { echo "::error::cooldowns: '$kv' isn't key=days"; exit 1; }
done
days_for() { for kv in $COOLDOWNS; do [ "${kv%%=*}" != "$1" ] || { echo "${kv#*=}"; return; }; done; }

pr=$(gh api "repos/$REPO/pulls/$PR")
[ "$(jq -r .user.login <<<"$pr")" = "dependabot[bot]" ] || skip "not Dependabot's"
[ "$(jq -r .head.repo.full_name <<<"$pr")" = "$REPO" ] || skip "its branch isn't in $REPO"
[ "$(jq -r .state <<<"$pr")" = open ] || skip "not open"
out skip false
head_sha=$(jq -r .head.sha <<<"$pr")
head_ref=$(jq -r .head.ref <<<"$pr")
out head_sha "$head_sha"
out base_sha "$(jq -r .base.sha <<<"$pr")"
out base_ref "$(jq -r .base.ref <<<"$pr")"
out url "$(jq -r .html_url <<<"$pr")"
out auto_by "$(jq -r '.auto_merge.enabled_by.login // ""' <<<"$pr")"
created=$(jq -r '.created_at | fromdateiso8601' <<<"$pr")

no=() # every reason auto-merge must be off

# 1. Every commit is Dependabot's own, verified.
commits=$(gh api "repos/$REPO/pulls/$PR/commits?per_page=100" --paginate \
  --jq '.[] | {sha, login: (.author.login // ""), verified: .commit.verification.verified, message: .commit.message}' | jq -s .)
others=$(jq '[.[] | select(.login != "dependabot[bot]" or .verified != true)] | length' <<<"$commits")
[ "$others" = 0 ] || no+=("$others commit(s) aren't Dependabot's own verified commits")

# 2. The update type, from the metadata block in the head commit.
# review/scripts/evidence.sh reads it with these same lines; keep
# them identical (scripts/test-review.sh checks).
msg=$(jq -r --arg s "$head_sha" '.[] | select(.sha == $s) | .message' <<<"$commits")
meta=$(awk '/^---$/ {on = 1; next} /^\.\.\.$/ {on = 0} on' <<<"$msg")
deps='[]'
if [ -n "$meta" ]; then
  deps=$(yq -o=json '.' <<<"$meta" 2>/dev/null | jq -c '.["updated-dependencies"] // [] | if type == "array" then . else [] end') || deps='[]'
fi
type=$(jq -r '
  map(.["update-type"] // "" | sub("^version-update:semver-"; ""))
  | if length == 0 or any(.[]; IN("patch", "minor", "major") | not) then "unknown"
    else map({patch: 1, minor: 2, major: 3}[.]) | max | ["", "patch", "minor", "major"][.] end' <<<"$deps")
names=$(jq -r 'map(.["dependency-name"]) | join(", ")' <<<"$deps")
eco=""
case $head_ref in dependabot/*/*) eco=${head_ref#dependabot/} eco=${eco%%/*} ;; esac

# 3. The cooldown for its tier.
if [ "$type" = unknown ]; then
  no+=("update type unknown")
else
  days=$(days_for "$type")
  if [ -z "$days" ]; then
    no+=("$type updates never merge (no cooldown for $type)")
  else
    e=$(days_for "$eco")
    if [ -n "$e" ] && [ "$e" -gt "$days" ]; then days=$e; fi
    age=$((${NOW:-$(date +%s)} - created))
    [ "$age" -ge $((days * 86400)) ] ||
      no+=("cooldown: open $((age / 3600))h of ${days}d for $type${eco:+ in $eco}")
  fi
fi

# 4. The reviewer's latest review approves the head SHA.
# review/scripts/select.sh counts a head as reviewed in live mode in these
# same states; keep them identical (scripts/test-review.sh checks).
reviews=$(gh api "repos/$REPO/pulls/$PR/reviews?per_page=100" --paginate --jq '.[]' | jq -s .)
last=$(jq -c --arg r "$REVIEWER" \
  '[.[] | select(.user.login == $r and (.state | IN("APPROVED", "CHANGES_REQUESTED", "DISMISSED")))] | last // empty' <<<"$reviews")
if [ -z "$last" ]; then
  no+=("no review from $REVIEWER")
elif [ "$(jq -r .state <<<"$last")" != APPROVED ]; then
  no+=("$REVIEWER's latest review is $(jq -r .state <<<"$last")")
elif [ "$(jq -r .commit_id <<<"$last")" != "$head_sha" ]; then
  no+=("$REVIEWER approved an older commit")
fi

# 5. The circuit breaker.
[ "$BREAKER" = off ] || no+=("circuit breaker is '$BREAKER'")

echo "#$PR: $(oneline "${names:-?}") ($type${eco:+, $(oneline "$eco")})"
if [ "${#no[@]}" -eq 0 ]; then
  out want on
  echo "every gate condition holds"
else
  out want off
  why=$(printf '%s; ' "${no[@]}")
  out why "${why%; }"
  echo "not yet: $(oneline "${why%; }")"
fi

