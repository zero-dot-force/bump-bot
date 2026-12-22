#!/usr/bin/env bash
# Runs the gate action's scripts (gate/scripts) against a fake gh that
# answers `gh api <path> [--jq expr]` from fixture JSON and logs `gh pr`
# calls. Nothing touches the network.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
scripts=$here/../gate/scripts

t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/bin" "$t/api"
fails=0
ok() { echo "ok   $1"; }
fail() { echo "FAIL $1"; sed 's/^/     /' "$t/out"; fails=$((fails + 1)); }

# shellcheck source=scripts/fakes.sh
. "$here/fakes.sh"

{
echo '#!/usr/bin/env bash'
declare -f fake_api_path
cat <<'EOF'
# gh api <path> [--paginate] [--jq expr] | gh pr <anything> (logged)
# `gh pr merge` updates PR 7's fixture: --disable-auto clears auto-merge,
# --auto records FAKE_ENABLER as the enabler ("merged" marks it merged
# instead, "closed" closes it unmerged, "gone" deletes the fixture so the
# read-back fails). FAKE_DISABLE makes --disable-auto fail as GitHub does
# when the PR merged, closed or was disarmed meanwhile ("merged", "closed",
# "off"), or with the PR still armed ("stuck").
if [ "$1" = pr ]; then
  echo "gh $*" >>"$FAKE_API/calls"
  f=$FAKE_API/repos_o_r_pulls_7.json
  if [ -f "$f" ]; then
    case " $* " in
      *" --disable-auto "*)
        case ${FAKE_DISABLE:-} in
          merged) jq '.merged = true | .auto_merge = null' "$f" >"$f.new" && mv "$f.new" "$f"; exit 1 ;;
          closed) jq '.state = "closed" | .auto_merge = null' "$f" >"$f.new" && mv "$f.new" "$f"; exit 1 ;;
          off) jq '.auto_merge = null' "$f" >"$f.new" && mv "$f.new" "$f"; exit 1 ;;
          stuck) exit 1 ;;
          *) jq '.auto_merge = null' "$f" >"$f.new" && mv "$f.new" "$f" ;;
        esac ;;
      *" --auto "*)
        case ${FAKE_ENABLER:-} in
          gone) rm -f "$f" ;;
          closed) jq '.state = "closed" | .auto_merge = null' "$f" >"$f.new" && mv "$f.new" "$f" ;;
          merged) jq '.merged = true | .auto_merge = null' "$f" >"$f.new" && mv "$f.new" "$f" ;;
          *) jq --arg l "${FAKE_ENABLER:-}" '.auto_merge = {enabled_by: {login: $l}}' "$f" >"$f.new" && mv "$f.new" "$f" ;;
        esac ;;
    esac
  fi
  exit 0
fi
[ "$1" = api ] || { echo "fake gh: $*" >&2; exit 1; }
shift
path="" jq_expr="."
while (($#)); do
  case $1 in
    --jq) jq_expr=$2; shift ;;
    --paginate) ;;
    *) path=$1 ;;
  esac
  shift
done
f=$FAKE_API/$(fake_api_path "$path").json
[ -f "$f" ] || { echo "HTTP 404: $path" >&2; exit 1; }
# A fixture whose first line is "#FAIL <message>" is an API error.
# printf %b, so a fixture can put a line break (\n) in the error.
if head -n1 "$f" | grep -q '^#FAIL '; then printf '%b\n' "$(sed -n '1s/^#FAIL //p' "$f")" >&2; exit 1; fi
jq -r "$jq_expr" "$f"
EOF
} >"$t/bin/gh"
chmod +x "$t/bin/gh"
export PATH=$t/bin:$PATH FAKE_API=$t/api

# Writes stdin to the fixture for <path>. Through a temp file, so a fixture
# piped back into itself (jq ... "$f" | api ...) is read before it's replaced.
api() { local f; f=$t/api/$(fake_api_path "$1").json; cat >"$f.new" && mv "$f.new" "$f"; }
calls() { cat "$t/api/calls" 2>/dev/null || true; }

# --- fixtures ---------------------------------------------------------------
HEAD=aaaa1111 OLD=bbbb2222
NOW=$(jq -n '"2026-12-01T00:00:00Z" | fromdateiso8601')
export NOW

# pr [age days] [head ref] [author] [head repo] [auto-merge enabled by]
pr() {
  jq -n --arg created "$(jq -rn --argjson s "$((NOW - ${1:-30} * 86400))" '$s | todateiso8601')" \
    --arg ref "${2:-dependabot/go_modules/golang.org/x/net-0.40.0}" --arg user "${3:-dependabot[bot]}" \
    --arg repo "${4:-o/r}" --arg auto "${5:-}" --arg head "$HEAD" '{
      user: {login: $user}, state: "open", created_at: $created, html_url: "https://github.com/o/r/pull/7",
      head: {sha: $head, ref: $ref, repo: {full_name: $repo}}, base: {sha: "cccc", ref: "main"},
      auto_merge: (if $auto == "" then null else {enabled_by: {login: $auto}} end)}' | api repos/o/r/pulls/7
}
# commit <update types...>: one Dependabot commit, verified, on HEAD
commit() {
  local meta="" ty
  for ty in "$@"; do
    meta+="- dependency-name: dep-$ty
  dependency-version: 1.0.0
  dependency-type: direct:production
  update-type: version-update:semver-$ty
"
  done
  jq -n --arg head "$HEAD" --arg msg "bump things

---
updated-dependencies:
$meta...

Signed-off-by: dependabot[bot] <support@github.com>" \
    '[{sha: $head, author: {login: "dependabot[bot]"}, commit: {message: $msg, verification: {verified: true}}}]' |
    api "repos/o/r/pulls/7/commits?per_page=100"
}
# reviews <login:STATE:sha>...
reviews() {
  jq -n '[$ARGS.positional[] | split(":") | {user: {login: .[0]}, state: .[1], commit_id: .[2]}]' --args "$@" |
    api "repos/o/r/pulls/7/reviews?per_page=100"
}
happy() { pr; commit minor; reviews "bump-bot[bot]:APPROVED:$HEAD"; }

# --- select -----------------------------------------------------------------
sel() { REPO=o/r PR=${1:-} bash "$scripts/select.sh" 2>"$t/out" | tr '\n' ' '; }
check_sel() { if [ "$1" = "$2" ]; then ok "select: $3"; else fail "select: $3 (got '$1')"; fi; }
check_sel "$(sel 7)" "7 " "a named PR"
jq -n '[{number: 1, user: {login: "dependabot[bot]"}}, {number: 2, user: {login: "someone"}}, {number: 3, user: {login: "dependabot[bot]"}}]' |
  api "repos/o/r/pulls?state=open&per_page=100"
check_sel "$(sel)" "1 3 " "a sweep finds every open Dependabot PR"
if sel "7; rm -rf /" >/dev/null && ! grep -q "must be a number" "$t/out"; then fail "select: rejects a PR that isn't a number"; else ok "select: rejects a PR that isn't a number"; fi

# --- facts ------------------------------------------------------------------
facts() { # [cooldowns] [breaker] -> "want" or "skip", reasons in $t/o
  : >"$t/o"
  REPO=o/r PR=7 REVIEWER="bump-bot[bot]" COOLDOWNS=${1:-"patch=3 minor=7 major=14 github_actions=14"} \
    BREAKER=${2:-off} OUT=$t/o bash "$scripts/facts.sh" >"$t/out" 2>&1 || return 1
  if grep -q '^skip=true' "$t/o"; then echo skip; else sed -n 's/^want=//p' "$t/o"; fi
}
check() { # <want> <reason substring or -> <label> [facts args...]
  local want=$1 why=$2 label=$3 got
  shift 3
  got=$(facts "$@") || { fail "facts: $label (errored)"; return; }
  if [ "$got" = "$want" ] && { [ "$why" = - ] || grep -q -- "$why" "$t/o"; }; then
    ok "facts: $label"
  else
    fail "facts: $label (got $got)"
  fi
}

happy
check on - "minor, past its cooldown, approved on the head SHA"
if grep -q '^base_ref=main$' "$t/o"; then ok "facts: outputs the base branch"; else fail "facts: outputs the base branch"; fi

pr 30 dependabot/go_modules/x "someone"
check skip - "a person's PR is skipped"
pr 30 dependabot/go_modules/x "dependabot[bot]" "fork/r"
check skip - "a branch in another repo is skipped"

happy
jq '.[0].author.login = "someone"' "$t/api/repos_o_r_pulls_7_commits_per_page_100.json" | api "repos/o/r/pulls/7/commits?per_page=100"
check off "aren't Dependabot's own" "a person's commit on the branch"
happy
jq '.[0].commit.verification.verified = false' "$t/api/repos_o_r_pulls_7_commits_per_page_100.json" | api "repos/o/r/pulls/7/commits?per_page=100"
check off "aren't Dependabot's own" "an unverified commit"

happy
jq '.[0].commit.message = "no metadata here"' "$t/api/repos_o_r_pulls_7_commits_per_page_100.json" | api "repos/o/r/pulls/7/commits?per_page=100"
check off "update type unknown" "no Dependabot metadata"
happy
commit patch major
pr 10
check off "of 14d for major" "a group takes its highest update type"
happy
commit patch digest
check off "update type unknown" "an unknown type in a group"

happy
pr 5
check off "cooldown: open 120h of 7d for minor" "inside the cooldown"
pr 10 dependabot/github_actions/actions/checkout-5
check off "of 14d for minor in github_actions" "an ecosystem's longer cooldown wins"
pr 15 dependabot/github_actions/actions/checkout-5
check on - "past the ecosystem's cooldown"
pr 4 dependabot/go_modules/x
commit patch
check on - "patch past its 3 days"
commit major
check off "major updates never merge" "an update type with no cooldown" "patch=3 minor=7"

happy
reviews
check off "no review from bump-bot" "no review"
reviews "someone:APPROVED:$HEAD"
check off "no review from bump-bot" "approved by someone else"
reviews "bump-bot[bot]:APPROVED:$OLD"
check off "approved an older commit" "an approval of an older commit"
reviews "bump-bot[bot]:APPROVED:$HEAD" "bump-bot[bot]:CHANGES_REQUESTED:$HEAD"
check off "latest review is CHANGES_REQUESTED" "a later request for changes"
reviews "bump-bot[bot]:APPROVED:$HEAD" "bump-bot[bot]:COMMENTED:$HEAD"
check on - "a later comment doesn't undo the approval"
reviews "bump-bot[bot]:APPROVED:$HEAD" "bump-bot[bot]:DISMISSED:$HEAD"
check off "latest review is DISMISSED" "a dismissed approval"

happy
check off "circuit breaker is 'on'" "the breaker stops merges" "patch=3 minor=7" on
pr 1
reviews
check off "no review.*circuit breaker" "every reason is reported" "patch=3 minor=7" on

if facts "minor=seven" >/dev/null; then fail "facts: rejects bad cooldowns"; else ok "facts: rejects bad cooldowns"; fi

# Values from GitHub are data (MG-FR-007): a line break can't add a fact or
# start a workflow command, and nothing in them runs.
happy
jq --arg u $'https://github.com/o/r/pull/7\nwant=on' '.html_url = $u' "$t/api/repos_o_r_pulls_7.json" | api repos/o/r/pulls/7
check off "circuit breaker" "a line break in a PR field can't add a fact" "patch=3 minor=7" on
if [ "$(grep -c '^want=' "$t/o")" = 1 ] && grep -q '^url=https://github.com/o/r/pull/7 want=on$' "$t/o"; then
  ok "facts: a recorded value stays on one line"; else fail "facts: a recorded value stays on one line"; fi
happy
# shellcheck disable=SC2016 # the $(...) and backticks are the payload
jq --arg m "$(printf 'bump\n\n---\nupdated-dependencies:\n- dependency-name: "x$(touch %s/pwned)`touch %s/pwned`\\n::warning::injected"\n  update-type: version-update:semver-minor\n...\n' "$t" "$t")" \
  '.[0].commit.message = $m' "$t/api/repos_o_r_pulls_7_commits_per_page_100.json" | api "repos/o/r/pulls/7/commits?per_page=100"
check on - "a dependency name built to inject is only data"
cp "$t/out" "$t/inj"
if [ ! -e "$t/pwned" ] && grep -qF ' ::warning::injected (minor, ' "$t/inj"; then
  ok "facts: the injected name runs nothing and stays on one log line"; else fail "facts: the injected name runs nothing and stays on one log line"; fi
happy
jq '.[0].commit.message |= sub("dependency-name: dep-minor"; "dependency-name: \"::stop-commands::tok\"")' \
  "$t/api/repos_o_r_pulls_7_commits_per_page_100.json" | api "repos/o/r/pulls/7/commits?per_page=100"
check on - "a dependency name starting with ::"
if ! grep -q '^::stop-commands::' "$t/out" && grep -qF '#7: ::stop-commands::tok (minor' "$t/out"; then
  ok "facts: a value starting with :: never starts a log line"; else fail "facts: a value starting with :: never starts a log line"; fi

# --- repo -------------------------------------------------------------------
repo() { REPO=o/r BASE=main METHOD=${1:-rebase} bash "$scripts/repo.sh" >"$t/out" 2>&1; }
settings() { # <auto-merge> <rebase> [merge commits]
  echo "{\"allow_auto_merge\": $1, \"allow_rebase_merge\": $2, \"allow_squash_merge\": true, \"allow_merge_commit\": ${3:-false}}" | api repos/o/r
}
ruleset_checks() {
  jq -n --argjson n "$1" '[{type: "deletion"}] + if $n > 0 then [{type: "required_status_checks",
    parameters: {required_status_checks: [range($n) | {context: "c\(.)"}]}}] else [] end' | api repos/o/r/rules/branches/main
}
classic_checks() {
  jq -n --argjson n "$1" 'if $n > 0 then {protection: {required_status_checks: {contexts: [range($n) | "k\(.)"]}}}
    else {protection: {enabled: false}} end' | api repos/o/r/branches/main
}
settings true true; ruleset_checks 1; classic_checks 0
if repo && grep -q "requires 1 check" "$t/out"; then ok "repo: a ruleset check passes"; else fail "repo: a ruleset check passes"; fi
ruleset_checks 0; classic_checks 2
if repo && grep -q "requires 2 check" "$t/out"; then ok "repo: classic protection passes"; else fail "repo: classic protection passes"; fi
ruleset_checks 0; classic_checks 0
if ! repo && grep -q "merge before CI" "$t/out"; then ok "repo: no required checks fails"; else fail "repo: no required checks fails"; fi
settings false true; ruleset_checks 1
if ! repo && grep -q "auto-merge is off" "$t/out"; then ok "repo: auto-merge off fails"; else fail "repo: auto-merge off fails"; fi
settings true false
if ! repo && grep -q "rebase merges are off" "$t/out"; then ok "repo: rebase off fails"; else fail "repo: rebase off fails"; fi
if repo squash; then ok "repo: squash allowed when rebase is off"; else fail "repo: squash allowed when rebase is off"; fi
settings true false true
if repo merge; then ok "repo: merge allowed when merge commits are on"; else fail "repo: merge allowed when merge commits are on"; fi
settings true true false
if ! repo merge && grep -q "merge merges are off" "$t/out"; then ok "repo: merge fails when merge commits are off"; else fail "repo: merge fails when merge commits are off"; fi
if ! repo fastforward && grep -q "merge_method must be" "$t/out"; then ok "repo: a bad method fails"; else fail "repo: a bad method fails"; fi
# gh writing to stderr on success (a warning, say) doesn't change the value.
mkdir -p "$t/noisy"
printf '#!/usr/bin/env bash\necho "warning: something" >&2\nexec "%s" "$@"\n' "$t/bin/gh" >"$t/noisy/gh"; chmod +x "$t/noisy/gh"
settings true true; ruleset_checks 1; classic_checks 0
if PATH="$t/noisy:$PATH" repo && grep -q "requires 1 check" "$t/out"; then
  ok "repo: gh's stderr on success doesn't change what's read"; else fail "repo: gh's stderr on success doesn't change what's read"; fi
# An unreadable endpoint is named as unreadable, not taken for "no checks".
settings true true; classic_checks 0
echo '#FAIL Resource not accessible by integration (HTTP 403)' | api repos/o/r/rules/branches/main
if ! repo && grep -q "couldn't read main's rulesets for o/r: Resource not accessible by integration (HTTP 403)" "$t/out" &&
  ! grep -q "requires no status checks" "$t/out"; then
  ok "repo: an unreadable ruleset is named, not taken for no checks"; else fail "repo: an unreadable ruleset is named, not taken for no checks"; fi
ruleset_checks 0
echo '#FAIL Not Found (HTTP 404)' | api repos/o/r/branches/main
if ! repo && grep -q "couldn't read main's branch protection for o/r" "$t/out"; then
  ok "repo: an unreadable branch is named"; else fail "repo: an unreadable branch is named"; fi
echo '#FAIL Bad credentials (HTTP 401)' | api repos/o/r
if ! repo && grep -q "couldn't read the merge settings for o/r: Bad credentials" "$t/out"; then
  ok "repo: unreadable merge settings are named"; else fail "repo: unreadable merge settings are named"; fi
printf '%s\n' '#FAIL boom\n::error::injected' | api repos/o/r
if ! repo && ! grep -q '^::error::injected' "$t/out"; then
  ok "repo: an API error can't start a log line"; else fail "repo: an API error can't start a log line"; fi

# --- dependency review --------------------------------------------------------
# changes <change_type:name:severity[:scope]>... (severity 0 = none, 1 = high;
# no scope leaves the field out, as GitHub Enterprise Server does)
changes() {
  jq -n '[$ARGS.positional[] | split(":") | {change_type: .[0], name: .[1], version: "1.0.0", ecosystem: "gomod"}
    + (if .[3] then {scope: .[3]} else {} end) + {
    vulnerabilities: (if .[2] == "0" then [] else
      [{severity: (if .[2] == "1" then "high" else .[2] end), advisory_ghsa_id: "GHSA-xxxx", advisory_summary: "bad"}] end)}]' \
    --args "$@" | api "repos/o/r/dependency-graph/compare/cccc...$HEAD"
}
dr() { REPO=o/r BASE_SHA=cccc HEAD_SHA=$HEAD bash "$scripts/depreview.sh" >"$t/out" 2>&1; }
changes added:x/net:0 removed:x/old:0
if dr && grep -q "1 added, no known" "$t/out"; then ok "depreview: a clean update passes"; else fail "depreview: a clean update passes"; fi
happy; changes added:x/net:1
if ! dr && grep -q "x/net@1.0.0 (gomod): high GHSA-xxxx" "$t/out"; then ok "depreview: a vulnerable added dependency fails, named"; else fail "depreview: a vulnerable added dependency fails, named"; fi
changes removed:x/old:1 added:x/new:0
if dr; then ok "depreview: removing a vulnerable dependency passes"; else fail "depreview: removing a vulnerable dependency passes"; fi
for sev in low moderate critical; do
  changes added:x/net:$sev
  if ! dr && grep -q "x/net@1.0.0 (gomod): $sev GHSA-xxxx" "$t/out"; then ok "depreview: a $sev advisory blocks"; else fail "depreview: a $sev advisory blocks"; fi
done
changes added:x/net:moderate:development
if dr; then ok "depreview: a development-scope advisory passes"; else fail "depreview: a development-scope advisory passes"; fi
changes added:x/net:moderate:runtime
if ! dr; then ok "depreview: a runtime-scope advisory blocks"; else fail "depreview: a runtime-scope advisory blocks"; fi
changes removed:x/net:high:runtime added:x/net:high:runtime
if ! dr && grep -q "x/net@1.0.0 (gomod): high" "$t/out"; then ok "depreview: an update to a still-vulnerable version blocks"; else fail "depreview: an update to a still-vulnerable version blocks"; fi
# shellcheck disable=SC2016 # the $(...) and backticks are the payload
jq -n --arg n "$(printf 'x$(touch %s/pwned)`touch %s/pwned`\n::warning::injected' "$t" "$t")" \
  '[{change_type: "added", name: $n, version: "1", ecosystem: "gomod", scope: "runtime",
    vulnerabilities: [{severity: "low", advisory_ghsa_id: "GHSA-y", advisory_summary: "s\n::error::x"}]}]' |
  api "repos/o/r/dependency-graph/compare/cccc...$HEAD"
if ! dr && [ ! -e "$t/pwned" ] && grep -qF ' ::warning::injected@1 (gomod): low GHSA-y s ::error::x' "$t/out"; then
  ok "depreview: an injected name runs nothing and stays on one log line"; else fail "depreview: an injected name runs nothing and stays on one log line"; fi
jq -n '[{change_type: "added", name: "::stop-commands::tok", version: "1", ecosystem: "gomod",
  vulnerabilities: [{severity: "low", advisory_ghsa_id: "GHSA-z", advisory_summary: "::add-mask::x"}]}]' |
  api "repos/o/r/dependency-graph/compare/cccc...$HEAD"
if ! dr && ! grep -qE '^::(stop-commands|add-mask)::' "$t/out" && grep -qF 'dependency review: ::stop-commands::tok@1' "$t/out"; then
  ok "depreview: a value starting with :: never starts a log line"; else fail "depreview: a value starting with :: never starts a log line"; fi
cmp=$t/api/repos_o_r_dependency-graph_compare_cccc...$HEAD.json
rm -f "$cmp"
if ! dr && grep -q "didn't answer.*HTTP 404" "$t/out"; then ok "depreview: no dependency graph fails closed, error named"; else fail "depreview: no dependency graph fails closed, error named"; fi
for err in "HTTP 403: Resource not accessible by integration" "HTTP 429: API rate limit exceeded" "HTTP 503: Service Unavailable"; do
  echo "#FAIL $err" >"$cmp"
  if ! dr && grep -qF "$err" "$t/out"; then ok "depreview: '${err%%:*}' fails closed, error named"; else fail "depreview: '${err%%:*}' fails closed, error named"; fi
done
printf '%s\n' '#FAIL HTTP 500: oops\n::warning::injected' >"$cmp"
if ! dr && ! grep -q '^::warning::' "$t/out" && grep -qF 'HTTP 500: oops ::warning::injected' "$t/out"; then
  ok "depreview: an API error stays on one log line"; else fail "depreview: an API error stays on one log line"; fi
for body in '{"message": "Not Found"}' '["x", "y"]'; do
  echo "$body" >"$cmp"
  if ! dr && grep -q "didn't parse" "$t/out"; then ok "depreview: malformed answer $body fails closed"; else fail "depreview: malformed answer $body fails closed"; fi
done

# --- apply ------------------------------------------------------------------
# apply <want> <auto_by> [repo outcome] [review outcome] [self] -> gh pr calls;
# ADOPT and FAKE_ENABLER (default: self) come from the environment, and the
# exit status lands in $t/status.
apply() {
  rm -f "$t/api/calls"
  pr 30 "" "" "" "$2"
  local self=${5:-github-actions[bot]} status=0
  REPO=o/r PR=7 URL=https://github.com/o/r/pull/7 HEAD_SHA=$HEAD AUTO_BY=$2 WANT=$1 WHY="a reason" \
    REPO_OK=${3:-success} REVIEW_OK=${4:-success} METHOD=rebase SELF=$self ADOPT=${ADOPT:-} \
    FAKE_ENABLER=${FAKE_ENABLER:-$self} bash "$scripts/apply.sh" >"$t/out" 2>&1 || status=$?
  echo "$status" >"$t/status"
  calls
}
check_apply() { if [ "$1" = "$2" ]; then ok "apply: $3"; else fail "apply: $3 (got '$1')"; fi; }
check_apply "$(apply on "")" "gh pr merge --auto --rebase --match-head-commit $HEAD https://github.com/o/r/pull/7" "turns auto-merge on, pinned to the head SHA"
check_apply "$(apply on "github-actions[bot]")" "" "leaves auto-merge that's already on"
check_apply "$(apply off "github-actions[bot]")" "gh pr merge --disable-auto https://github.com/o/r/pull/7" "turns its own auto-merge off"
check_apply "$(apply off "someone")" "" "leaves a person's auto-merge alone"
check_apply "$(apply on "someone" success success "app[bot]")" "" "leaves someone else's auto-merge on a ready PR"
grep -q "already on (by someone); leaving it" "$t/out" || fail "apply: names whose auto-merge it leaves on a ready PR"
check_apply "$(apply off "")" "" "nothing to do when off and off"
check_apply "$(apply on "" success failure)" "" "a failed dependency review keeps it off"
check_apply "$(apply on "github-actions[bot]" failure)" "gh pr merge --disable-auto https://github.com/o/r/pull/7" "a failed repo check turns it off"

check_apply "$(apply off "app[bot]" success success "app[bot]")" "gh pr merge --disable-auto https://github.com/o/r/pull/7" "turns off what its own login turned on"
check_apply "$(apply off "github-actions[bot]" success success "app[bot]")" "" "leaves another gate's auto-merge alone"

on="gh pr merge --auto --rebase --match-head-commit $HEAD https://github.com/o/r/pull/7"
off="gh pr merge --disable-auto https://github.com/o/r/pull/7"
export ADOPT="github-actions[bot]"
check_apply "$(apply on "github-actions[bot]" success success "app[bot]")" "$off"$'\n'"$on" "takes over an adopted login's auto-merge"
grep -q "taking over auto-merge from github-actions\[bot\]" "$t/out" || fail "apply: names the login it takes over from"
check_apply "$(apply off "github-actions[bot]" success success "app[bot]")" "$off" "turns an adopted login's auto-merge off"
check_apply "$(apply off "someone" success success "app[bot]")" "" "adopting one login leaves the others alone"
check_apply "$(apply on "app[bot]" success success "app[bot]")" "" "leaves its own auto-merge on"
unset ADOPT

check_apply "$(FAKE_ENABLER="other[bot]" apply on "" success success "app[bot]")" "$on"$'\n'"$off" "a read-back mismatch turns auto-merge off"
if [ "$(cat "$t/status")" != 0 ] && grep -q "enabled by 'other\[bot\]', not the gate login 'app\[bot\]'" "$t/out"; then
  ok "apply: a read-back mismatch fails, naming both logins"; else fail "apply: a read-back mismatch fails, naming both logins"; fi
check_apply "$(FAKE_ENABLER=gone apply on "" success success "app[bot]")" "$on"$'\n'"$off" "an unreadable read-back turns auto-merge off"
if [ "$(cat "$t/status")" != 0 ] && grep -q "couldn't read" "$t/out"; then
  ok "apply: an unreadable read-back fails"; else fail "apply: an unreadable read-back fails"; fi
check_apply "$(FAKE_ENABLER=merged apply on "" success success "app[bot]")" "$on" "an immediate merge isn't a mismatch"
if [ "$(cat "$t/status")" = 0 ] && grep -q "merged at once" "$t/out"; then
  ok "apply: an immediate merge succeeds"; else fail "apply: an immediate merge succeeds"; fi
check_apply "$(FAKE_ENABLER=closed apply on "" success success "app[bot]")" "$on" "a PR closed during the run is left alone"
if [ "$(cat "$t/status")" = 0 ] && grep -q "closed during the run" "$t/out"; then
  ok "apply: a PR closed during the run succeeds"; else fail "apply: a PR closed during the run succeeds"; fi

FAKE_ENABLER="other[bot]" FAKE_DISABLE=stuck apply on "" success success "app[bot]" >/dev/null
if [ "$(cat "$t/status")" != 0 ] && grep -q "not the gate login 'app\[bot\]'; it is still on, so turn it off by hand" "$t/out" &&
  ! grep -q "turned it off" "$t/out"; then
  ok "apply: a mismatch whose turn-off fails says it's still on"; else fail "apply: a mismatch whose turn-off fails says it's still on"; fi
FAKE_ENABLER="other[bot]" FAKE_DISABLE=merged apply on "" success success "app[bot]" >/dev/null
if [ "$(cat "$t/status")" != 0 ] && grep -q "'app\[bot\]'; the PR has since merged or closed" "$t/out"; then
  ok "apply: a mismatch on a PR that merged meanwhile says so"; else fail "apply: a mismatch on a PR that merged meanwhile says so"; fi

# Turning auto-merge off when GitHub refuses because the PR moved on.
for why in "merged:merged during the run" "closed:closed during the run" "off:already off"; do
  FAKE_DISABLE=${why%%:*} apply off "app[bot]" success success "app[bot]" >/dev/null
  if [ "$(cat "$t/status")" = 0 ] && grep -q "${why#*:}" "$t/out"; then
    ok "apply: turning off a PR that ${why#*:} succeeds"; else fail "apply: turning off a PR that ${why#*:} succeeds"; fi
done
FAKE_DISABLE=stuck apply off "app[bot]" success success "app[bot]" >/dev/null
if [ "$(cat "$t/status")" != 0 ] && grep -q "turn it off by hand" "$t/out"; then
  ok "apply: a PR still armed after a failed turn-off fails the run"; else fail "apply: a PR still armed after a failed turn-off fails the run"; fi
got=$(ADOPT="github-actions[bot]" FAKE_DISABLE=merged apply on "github-actions[bot]" success success "app[bot]")
if [ "$(cat "$t/status")" = 0 ] && [ "$got" = "$off" ]; then
  ok "apply: a takeover whose PR merged meanwhile doesn't re-enable"; else fail "apply: a takeover whose PR merged meanwhile doesn't re-enable (got '$got')"; fi

# --- the token stays out of command lines and logs (MG-FR-006) ---------------
if grep -nE 'GH_TOKEN|set -[a-z]*x|bash -x' "$here"/../gate/scripts/*.sh | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#'; then
  echo "FAIL token: gate scripts touch GH_TOKEN or trace commands"; fails=$((fails + 1))
else ok "token: no gate script touches GH_TOKEN or traces commands"; fi
uses=$(grep -c 'inputs.github-token' "$here/../gate/action.yml" || true) # grep -c exits 1 on 0, which set -e would make a silent stop
if [ "$uses" = 1 ] && grep -qE '^[[:space:]]+GH_TOKEN: \$\{\{ inputs.github-token \}\}$' "$here/../gate/action.yml"; then
  ok "token: action.yml passes it only as GH_TOKEN"; else echo "FAIL token: action.yml uses github-token $uses time(s), not only as GH_TOKEN"; fails=$((fails + 1)); fi

# --- gate.sh, end to end -------------------------------------------------------
gate() { # [pr] -> gh pr calls
  rm -f "$t/api/calls"
  REPO=o/r PR=${1:-7} REVIEWER="bump-bot[bot]" COOLDOWNS="patch=3 minor=7" BREAKER=${BREAKER:-off} METHOD=rebase \
    DEPENDENCY_REVIEW=${DR:-true} SELF="app[bot]" FAKE_ENABLER=${FAKE_ENABLER:-app[bot]} ADOPT=${ADOPT:-} bash "$scripts/gate.sh" >"$t/out" 2>&1
}
happy; settings true true; ruleset_checks 1; classic_checks 0; changes added:x/net:0
if gate && [ "$(calls)" = "gh pr merge --auto --rebase --match-head-commit $HEAD https://github.com/o/r/pull/7" ]; then
  ok "gate: turns auto-merge on when everything holds"; else fail "gate: turns auto-merge on when everything holds"; fi
happy; changes added:x/net:1
if ! gate && [ -z "$(calls)" ] && grep -q "the gate failed for #7" "$t/out"; then
  ok "gate: a vulnerable dependency keeps it off and fails the run"; else fail "gate: a vulnerable dependency keeps it off and fails the run"; fi
if DR=false gate && [ -n "$(calls)" ]; then ok "gate: dependency-review false skips the check"; else fail "gate: dependency-review false skips the check"; fi
changes added:x/net:0; pr 30 dependabot/go_modules/x "someone"
if gate && [ -z "$(calls)" ]; then ok "gate: a person's PR is left alone"; else fail "gate: a person's PR is left alone"; fi
happy; pr 1 "" "" "" "app[bot]"
if gate && [ "$(calls)" = "gh pr merge --disable-auto https://github.com/o/r/pull/7" ]; then
  ok "gate: turns its own auto-merge off inside the cooldown"; else fail "gate: turns its own auto-merge off inside the cooldown"; fi
happy; pr 30 "" "" "" "github-actions[bot]"
if ADOPT="github-actions[bot]" gate && [ "$(calls)" = "$off"$'\n'"$on" ] &&
  [ "$(jq -r .auto_merge.enabled_by.login "$t/api/repos_o_r_pulls_7.json")" = "app[bot]" ]; then
  ok "gate: takes over the retired gate's auto-merge"; else fail "gate: takes over the retired gate's auto-merge"; fi
happy; pr 30 "" "" "" "github-actions[bot]"
if BREAKER=on ADOPT="github-actions[bot]" gate && [ "$(calls)" = "$off" ]; then
  ok "gate: the breaker turns an adopted auto-merge off"; else fail "gate: the breaker turns an adopted auto-merge off"; fi
happy
if REPO=o/r REVIEWER=x SELF="" METHOD=rebase bash "$scripts/gate.sh" >"$t/out" 2>&1 || ! grep -q "SELF is empty" "$t/out"; then
  fail "gate: refuses an empty gate login"; else ok "gate: refuses an empty gate login"; fi
if REPO=o/r REVIEWER=x SELF=y METHOD=rebase BREAKER=off bash "$scripts/gate.sh" >"$t/out" 2>&1 || ! grep -q "COOLDOWNS is not set" "$t/out"; then
  fail "gate: names an unset COOLDOWNS"; else ok "gate: names an unset COOLDOWNS"; fi
mkdir -p "$t/noyq" # PATH with gh, jq, bash and dirname, but no yq
for exe in gh jq bash dirname; do ln -s "$(command -v "$exe")" "$t/noyq/$exe"; done
if PATH="$t/noyq" REPO=o/r REVIEWER=x SELF=y METHOD=rebase COOLDOWNS='' BREAKER=off DEPENDENCY_REVIEW=true bash "$scripts/gate.sh" >"$t/out" 2>&1 || ! grep -q "yq is required" "$t/out"; then
  fail "gate: fails loudly when yq is missing"; else ok "gate: fails loudly when yq is missing"; fi

# --- merge-gate.yml, the GITHUB_TOKEN wrapper ---------------------------------
# Its select step is read out with yq, so the workflow stays the only copy.
wf=$here/../.github/workflows/merge-gate.yml
select_run=$(yq '.jobs.gate.steps[] | select(.id == "select") | .run' "$wf")
wsel() { # <event> [event json] -> "run=... pr=..."
  : >"$t/o"
  echo "${2:-{\}}" >"$t/event.json"
  EVENT=$1 GITHUB_EVENT_PATH=$t/event.json GITHUB_OUTPUT=$t/o bash -c "$select_run" >"$t/out" 2>&1
  tr '\n' ' ' <"$t/o"
}
check_wsel() { if [ "$1" = "$2" ]; then ok "wrapper: $3"; else fail "wrapper: $3 (got '$1')"; fi; }
check_wsel "$(wsel pull_request_review '{"pull_request": {"number": 7, "user": {"login": "dependabot[bot]"}}}')" "run=true pr=7 " "a review on Dependabot's PR gates that PR"
check_wsel "$(wsel pull_request '{"pull_request": {"number": 8, "user": {"login": "someone"}}}')" "run=false " "a person's PR is never touched"
check_wsel "$(wsel schedule)" "run=true pr= " "a schedule sweeps every Dependabot PR"
# Every input the wrapper passes exists on the action, and every required
# one is passed; the wrapper uses the action from its own commit.
passed=$(yq '.jobs.gate.steps[] | select(.uses == "./.bump-bot-gate/gate") | .with | keys | .[]' "$wf" | sort)
declared=$(yq '.inputs | keys | .[]' "$here/../gate/action.yml" | sort)
required=$(yq '.inputs | to_entries | .[] | select(.value.required == true) | .key' "$here/../gate/action.yml" | sort)
if [ -n "$passed" ] && [ -z "$(comm -23 <(echo "$passed") <(echo "$declared"))" ] && [ -z "$(comm -13 <(echo "$passed") <(echo "$required"))" ]; then
  ok "wrapper: passes only the action's inputs, and all the required ones"
else printf 'passed:\n%s\n' "$passed" >"$t/out"; fail "wrapper: passes only the action's inputs, and all the required ones"; fi
# shellcheck disable=SC2016 # the literal expression is what's checked
if [ "$(yq '.jobs.gate.steps[] | select(.uses == "actions/checkout*") | .with.ref' "$wf")" = '${{ job.workflow_sha }}' ]; then
  ok "wrapper: checks the action out at its own commit"; else echo "FAIL wrapper: checks the action out at its own commit"; fails=$((fails + 1)); fi

# --- gate/action.yml's wiring --------------------------------------------------
action=$here/../gate/action.yml
# Every input reaches gate.sh under the variable it reads, and nothing else
# is passed (#95).
wiring=$(yq '.runs.steps[] | select(.name == "Gate") | .env | to_entries | .[] | .key + "=" + .value' "$action" | sort)
want_wiring=$(sort <<'W'
REPO=${{ inputs.repository }}
GH_TOKEN=${{ inputs.github-token }}
SELF=${{ inputs.gate-login }}
ADOPT=${{ inputs.adopt }}
REVIEWER=${{ inputs.reviewer }}
COOLDOWNS=${{ inputs.cooldowns }}
BREAKER=${{ inputs.breaker }}
METHOD=${{ inputs.merge-method }}
DEPENDENCY_REVIEW=${{ inputs.dependency-review }}
PR=${{ inputs.pr }}
W
)
if [ "$wiring" = "$want_wiring" ]; then ok "action: each input reaches gate.sh as the variable it reads"
else diff <(echo "$want_wiring") <(echo "$wiring") >"$t/out" || true; fail "action: each input reaches gate.sh as the variable it reads"; fi
mapped=$(echo "$wiring" | sed -n 's/.*inputs\.\([a-z-]*\) }}$/\1/p' | sort)
if [ "$mapped" = "$(yq '.inputs | keys | .[]' "$action" | sort)" ]; then ok "action: every declared input is wired"
else echo "$mapped" >"$t/out"; fail "action: every declared input is wired"; fi
# The yq the action installs is the yq mise.toml pins for the tests (#91).
pinned=$(yq -p toml -oy '.tools.yq' "$here/../mise.toml")
shipped=$(sed -n 's|.*/yq/releases/download/v\([0-9.]*\)/.*|\1|p' "$action" | sort -u)
if [ -n "$pinned" ] && [ "$shipped" = "$pinned" ] && grep -q "Install yq v$pinned," "$action"; then
  ok "action: installs the yq mise.toml pins ($pinned)"
else echo "mise.toml: '$pinned', action.yml: '$shipped'" >"$t/out"; fail "action: installs the yq mise.toml pins"; fi

if [ "$fails" -gt 0 ]; then
  echo "$fails failure(s)"
  exit 1
fi
echo "all passed"
