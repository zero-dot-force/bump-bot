#!/usr/bin/env bash
# Run the reviewer on $WORK/evidence.md and write a checked verdict to
# $WORK/verdict.json.
#
# The run happens in a fresh directory that holds only the agent, the
# command and the evidence, so the target repo's own opencode setup never
# loads. The agent denies every tool. opencode gets OPENCODE_CONFIG_CONTENT
# and nothing else that grants access: GitHub tokens are removed from its
# environment.
#
# It also writes $WORK/producer, which post.sh puts in the review's marker
# so each verdict can be traced to what produced it (#14): prompt=none for
# a refusal, which asks no model; otherwise prompt=<a hash of the agent
# and command that ran>, and model=<MODEL> when one is set.
#
# Exit code 0 isn't trusted. A run fails when its event stream has an
# error, any tool ran, or there's no answer. An answer that isn't a valid
# verdict gets one retry in the same session, told why it was refused.
#
# Env: WORK, OPENCODE_CONFIG_CONTENT; optional MODEL, TIMEOUT (seconds),
#      OPENCODE (binary, for tests).
set -euo pipefail

: "${WORK:?}" "${OPENCODE_CONFIG_CONTENT:?OPENCODE_CONFIG_CONTENT is not set}"
OPENCODE=${OPENCODE:-opencode}
TIMEOUT=${TIMEOUT:-600}
here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

if [ -n "${MODEL:-}" ] && ! [[ $MODEL =~ ^[A-Za-z0-9._/:-]+$ ]]; then
  echo "::error::model contains invalid characters" >&2
  exit 1
fi

# Evidence that can't support an approval (evidence.sh's blockers) gets
# CHANGES_REQUESTED without asking the model: nothing the model reads could
# make up for what's missing.
if [ -s "$WORK/blockers" ]; then
  jq -R -s -c '{persona: "bump-bot-reviewer", verdict: "CHANGES_REQUESTED",
    summary: "The evidence for this PR is incomplete, so it can'"'"'t be approved. A maintainer needs to review it.",
    findings: [split("\n")[] | select(length > 0) | {severity: "HIGH", category: "insufficient-evidence", description: .}]}' \
    "$WORK/blockers" >"$WORK/verdict.json"
  echo "prompt=none" >"$WORK/producer"
  echo "not asking the model: $(head -n 1 "$WORK/blockers")"
  exit 0
fi

run_dir=$WORK/run
rm -rf "$run_dir"
mkdir -p "$run_dir/.opencode/agents" "$run_dir/.opencode/commands"
cp "$here/opencode/agents/bump-bot-reviewer.md" "$run_dir/.opencode/agents/"
cp "$here/opencode/commands/bump-bot.review.md" "$run_dir/.opencode/commands/"
cp "$WORK/evidence.md" "$run_dir/evidence.md"
prompt=$({ cat "$run_dir/.opencode/agents/bump-bot-reviewer.md"; printf '\0'
  cat "$run_dir/.opencode/commands/bump-bot.review.md"; } | git hash-object --stdin | cut -c1-12)
echo "prompt=$prompt${MODEL:+ model=$MODEL}" >"$WORK/producer"

# opencode, with no GitHub or Actions credentials in reach. Stdin is
# closed: opencode run waits on an open one.
oc() {
  env -u GH_TOKEN -u GITHUB_TOKEN -u ACTIONS_RUNTIME_TOKEN \
    -u ACTIONS_ID_TOKEN_REQUEST_TOKEN -u ACTIONS_ID_TOKEN_REQUEST_URL \
    timeout "$TIMEOUT" "$OPENCODE" run --pure --dir "$run_dir" --format json \
    ${MODEL:+--model "$MODEL"} "$@" </dev/null
}

# check EVENTS: print the verdict JSON, or print why there isn't one and
# fail. Exit 2 means the run itself failed; exit 1 means the answer was
# refused and a retry may fix it.
check() {
  local events=$1 text json
  if jq -e -s 'any(.[]; .type == "error")' "$events" >/dev/null 2>&1; then
    echo "the run reported an error: $(jq -r -s '[.[] | select(.type == "error") | .error.data.message // .error.name // "unknown"] | first' "$events")"
    return 2
  fi
  if jq -e -s 'any(.[]; .type == "tool_use")' "$events" >/dev/null 2>&1; then
    echo "a tool ran, and the reviewer has none"
    return 2
  fi
  text=$(jq -r -s '[.[] | select(.type == "text") | .part.text] | join("")' "$events" 2>/dev/null || true)
  if [ -z "$text" ]; then
    echo "the run gave no answer"
    return 2
  fi
  # The last fenced json block, or the whole answer if it's bare JSON.
  json=$(awk '/^```json[[:space:]]*$/ {on = 1; buf = ""; next} /^```[[:space:]]*$/ && on {on = 0; last = buf; next} on {buf = buf $0 "\n"} END {printf "%s", last}' <<<"$text")
  [ -n "$json" ] || json=$text
  if ! jq -e . >/dev/null 2>&1 <<<"$json"; then
    echo "the answer isn't a fenced json block"
    return 1
  fi
  # The Divisor's personaVerdict (unbound-force/unbound-force
  # .uf/schemas/review-verdict/v2.0.0), with the persona fixed.
  local why
  why=$(jq -r '
    def str($min; $max): type == "string" and length >= $min and length <= $max;
    if type != "object" then "the verdict isn'"'"'t an object"
    elif (keys - ["persona", "verdict", "findings", "summary"]) != [] then "unknown keys: \(keys - ["persona", "verdict", "findings", "summary"] | join(", "))"
    elif .persona != "bump-bot-reviewer" then "persona must be bump-bot-reviewer"
    elif (.verdict | IN("APPROVED", "CHANGES_REQUESTED") | not) then "verdict must be APPROVED or CHANGES_REQUESTED"
    elif (.summary | str(0; 16384) | not) then "summary must be a string of at most 16384 characters"
    elif (.findings | type) != "array" or (.findings | length) > 512 then "findings must be an array of at most 512 items"
    else
      [.findings[] |
        if type != "object" then "a finding isn'"'"'t an object"
        elif (keys - ["severity", "category", "description", "file", "line"]) != [] then "a finding has unknown keys"
        elif (.severity | IN("CRITICAL", "HIGH", "MEDIUM", "LOW") | not) then "a finding'"'"'s severity must be CRITICAL, HIGH, MEDIUM or LOW"
        elif (.category | str(1; 128) | not) then "a finding needs a category of 1 to 128 characters"
        elif (.description | str(1; 16384) | not) then "a finding needs a description of 1 to 16384 characters"
        elif has("file") and (.file | str(1; 1024) | not) then "a finding'"'"'s file must be 1 to 1024 characters"
        elif has("line") and ((.line | type) != "number" or .line < 1 or .line != (.line | floor)) then "a finding'"'"'s line must be a whole number from 1"
        else empty end] as $bad
      | if ($bad | length) > 0 then $bad[0]
        elif .verdict == "APPROVED" and any(.findings[]; .severity | IN("CRITICAL", "HIGH")) then "a CRITICAL or HIGH finding can'"'"'t be APPROVED"
        else "" end
    end' <<<"$json" 2>/dev/null) || why="the verdict couldn't be read"
  if [ -n "$why" ]; then
    echo "$why"
    return 1
  fi
  jq -c . <<<"$json"
}

events=$WORK/events.1.jsonl
status=0
oc --command bump-bot.review "" >"$events" 2>"$WORK/opencode.1.err" || status=$?
if [ "$status" = 124 ]; then
  echo "::warning::opencode timed out after ${TIMEOUT}s" >&2
fi

rc=0
out=$(check "$events") || rc=$?
if [ "$rc" = 1 ]; then
  session=$(jq -r -s '[.[] | .sessionID // empty] | first // empty' "$events")
  if [ -n "$session" ]; then
    events=$WORK/events.2.jsonl
    oc --agent bump-bot-reviewer --session "$session" \
      "Your previous answer was refused: $out. Reply with only the json block the instructions describe." \
      >"$events" 2>"$WORK/opencode.2.err" || true
    rc=0
    out=$(check "$events") || rc=$?
  fi
fi

if [ "$rc" != 0 ]; then
  echo "::error::no verdict: $out" >&2
  tail -n 20 "$WORK"/opencode.*.err >&2 2>/dev/null || true
  exit 1
fi
printf '%s\n' "$out" >"$WORK/verdict.json"
