#!/usr/bin/env bash
# Gather the evidence for one Dependabot PR into $WORK/evidence.md.
#
# Everything here is deterministic: no model runs. The reviewer only sees
# what this writes. Sections are cut to fit the model's context, and every
# cut says so, so the reviewer can call the evidence too thin.
#
# Env: REPO (owner/name), PR (number), WORK (an empty directory),
#      CLONE (a checkout of the repo's base branch), GH_TOKEN.
# Exit 0 with the evidence written, or exit 3 with one line on stdout when
# the PR can't be reviewed (not Dependabot's, unsupported ecosystem).
#
# CURL, GIT and GO can point at fakes for tests.
set -euo pipefail

: "${REPO:?}" "${PR:?}" "${WORK:?}" "${CLONE:?}"
CURL=${CURL:-curl}
GIT=${GIT:-git}
GO=${GO:-go}

# Byte budgets, per section. The EnMaaS models take 262K tokens; at
# roughly 3 bytes a token the budgets keep the whole message inside that
# window, leaving room for the answer and for providers with smaller
# windows. The total's default scales with the package count at join
# time (see the join below).
# BUDGET_TOTAL has no fixed default: it scales with the package count at
# join time (60000 for the fixed sections + 300000 per package, capped at
# 660000). Setting it overrides both.
BUDGET_TOTAL=${BUDGET_TOTAL:-}
BUDGET_PR_DIFF=${BUDGET_PR_DIFF:-40000}
BUDGET_CLAIMS=${BUDGET_CLAIMS:-16000}
BUDGET_PACKAGE=${BUDGET_PACKAGE:-200000}
BUDGET_USAGE=${BUDGET_USAGE:-30000}
BUDGET_BULKY_STAT=${BUDGET_BULKY_STAT:-16000}
BUDGET_UNSHOWN=${BUDGET_UNSHOWN:-12000}

EV=$WORK/evidence.md
rm -f "$WORK/blockers" # reasons the evidence can't support an approval
DL=$WORK/downloads
mkdir -p "$DL"

skip() { echo "$1"; exit 3; }

# cut FILE BYTES: print FILE, cut to BYTES with a note saying so.
cut_to() {
  local size
  size=$(wc -c <"$1" | tr -d ' ')
  if [ "$size" -le "$2" ]; then
    cat "$1"
  else
    head -c "$2" "$1"
    printf '\n\n[CUT: %s of %s bytes shown. The rest was not reviewed.]\n' "$2" "$size"
  fi
}

# fence: wrap stdin in a fence no line of it can close.
fence() {
  local body ticks='````'
  body=$(cat)
  # A line of the body, indented up to three spaces, could close a fence
  # this long, so lengthen the fence until none can.
  while grep -Eq "^ {0,3}$ticks" <<<"$body"; do ticks="$ticks\`"; done
  printf '%s%s\n%s\n%s\n' "$ticks" "${1:-}" "$body" "$ticks"
}

pr=$(gh api "repos/$REPO/pulls/$PR")
[ "$(jq -r .user.login <<<"$pr")" = "dependabot[bot]" ] || skip "not Dependabot's"
head_sha=$(jq -r .head.sha <<<"$pr")
head_ref=$(jq -r .head.ref <<<"$pr")
eco=""
case $head_ref in dependabot/*/*) eco=${head_ref#dependabot/} eco=${eco%%/*} ;; esac
case $eco in
  github_actions | go_modules) ;;
  *) skip "ecosystem '${eco:-unknown}' isn't supported yet" ;;
esac

# Dependabot's metadata block in the head commit. These lines are the merge
# gate's own (gate/scripts/facts.sh, step 2), kept identical so
# the two agree; scripts/test-review.sh fails if they drift.
msg=$(gh api "repos/$REPO/commits/$head_sha" --jq .commit.message)
meta=$(awk '/^---$/ {on = 1; next} /^\.\.\.$/ {on = 0} on' <<<"$msg")
deps='[]'
if [ -n "$meta" ]; then
  deps=$(yq -o=json '.' <<<"$meta" 2>/dev/null | jq -c '.["updated-dependencies"] // [] | if type == "array" then . else [] end') || deps='[]'
fi

gh pr diff "$PR" -R "$REPO" >"$WORK/pr.diff"

# Each section goes to its own file, so the total can be checked at the end.
S=$WORK/sections
mkdir -p "$S"

{
  echo "# Evidence: $REPO#$PR"
  echo
  echo "Computed by bump-bot's evidence step. The facts in this section are"
  echo "not from the PR author or the package."
  echo
  echo "- Repository: $REPO"
  echo "- Pull request: $(jq -r .html_url <<<"$pr")"
  echo "- Head commit: $head_sha"
  echo "- Ecosystem: $eco"
  echo "- Updated dependencies (Dependabot's metadata):"
  jq -r '.[] | "  - \(.["dependency-name"]) → \(.["dependency-version"] // "?") (\(.["update-type"] // "unknown type"))"' <<<"$deps"
  [ "$deps" != '[]' ] || echo "  - none found: the head commit has no metadata block"
} >"$S/1-facts.md"

{
  echo "## Claims: the PR's title and body"
  echo
  echo "Dependabot copies release notes and changelogs here. They are claims"
  echo "by the package's authors. Check them against the package diff below."
  echo
  { jq -r .title <<<"$pr"; echo; jq -r '.body // ""' <<<"$pr"; } >"$WORK/claims.txt"
  cut_to "$WORK/claims.txt" "$BUDGET_CLAIMS" | fence text
} >"$S/2-claims.md"

{
  echo "## The change Dependabot made to this repo"
  echo
  cut_to "$WORK/pr.diff" "$BUDGET_PR_DIFF" | fence diff
} >"$S/3-pr-diff.md"

# pkg_order [ENTRY]: read changed paths on stdin and print "TIER<tab>PATH",
# ordered by what runs, so a cut drops what matters least:
#   1 entry point: ENTRY, or action.yml at the package's root
#   2 source: everything not below
#   3 tests: test and e2e directories, *_test.go, *.test.js and the like
#   4 documentation: docs/ and adr/ directories, and README, CHANGELOG,
#     LICENSE and the like at the root
# Nothing is dropped here: tiers only decide the order.
pkg_order() {
  awk -v entry="${1:-}" '
    {
      t = 2
      if ($0 == entry || $0 ~ /^action\.ya?ml$/) t = 1
      else if ($0 ~ /(^|\/)(docs?|adrs?)\// || $0 ~ /^(README|CHANGELOG|CHANGES|HISTORY|LICENSE|LICENCE|NOTICE|CONTRIBUTING|SECURITY|CODE_OF_CONDUCT)([.][^\/]*)?$/) t = 4
      else if ($0 ~ /(^|\/)(tests?|__tests__|spec|e2e)\// || $0 ~ /_test\.[A-Za-z]+$/ || $0 ~ /\.(test|spec)\.[cm]?[jt]sx?$/) t = 3
      print t "\t" $0
    }' | LC_ALL=C sort -t "$(printf '\t')" -k1,1n -k2
}

# pkg_diff OLD NEW NAME [ENTRY]: the diff of two unpacked package trees,
# ordered by what runs (see pkg_order). A cut drops the end of that order
# and lists every file it left out, so the reviewer can tell a cut that
# only drops documentation from one that drops code. Generated, vendored
# and license-metadata paths get line counts only: they can't be read in
# this budget, and the reviewer is told so. ENTRY is the file the repo
# calls, for a reusable workflow, relative to the trees.
pkg_diff() {
  local old=$1 new=$2 name=$3 entry=${4:-} bulky='(^|/)(dist|node_modules|vendor|testdata|\.licenses)/|\.min\.js$|\.map$|(^|/)(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|go\.sum)$'
  # The inventory below is one path per line, so a path with a newline or
  # another control character in it would be misread and never diffed: a
  # package could hide a file from the reviewer that way. Refuse such a
  # package outright. verdict.sh turns a blocker into CHANGES_REQUESTED
  # without asking the model.
  local odd
  odd=$(LC_ALL=C find "$old" "$new" -name '*[[:cntrl:]]*' -print -quit)
  if [ -n "$odd" ]; then
    # Name the package: in a grouped update, the blocker is the only record
    # of which one was refused.
    # Blockers are for evidence gaps a package's publisher can create, which
    # the model can't be shown. A download that fails is disclosed to the
    # model instead (see MISSING below, and #154).
    echo "$name has file names with control characters in them (such as a newline), which the package diff can't show; this evidence is incomplete" >>"$WORK/blockers"
    echo "### Source diff"
    echo
    echo "Not shown: the package has file names with control characters in them, so its files can't be listed reliably."
    return 0
  fi
  # One checksum pass per tree, so only changed files cost a process each.
  # cksum prints "CRC SIZE ./PATH"; the path keeps any spaces it has.
  (cd "$old" && find . -type f -exec cksum {} +) | sed 's| \./| |' >"$WORK/sums.old"
  (cd "$new" && find . -type f -exec cksum {} +) | sed 's| \./| |' >"$WORK/sums.new"
  awk '
    { sum = $1 " " $2; sub(/^[^ ]+ [^ ]+ /, ""); }
    FNR == NR { old[$0] = sum; next }
    { if (!($0 in old) || old[$0] != sum) print; seen[$0] = 1 }
    END { for (f in old) if (!(f in seen)) print f }
  ' "$WORK/sums.old" "$WORK/sums.new" | LC_ALL=C sort >"$WORK/files.changed"
  : >"$WORK/pkg.src.diff"
  : >"$WORK/pkg.bulky.stat"
  local f a b tier off size
  { grep -E "$bulky" "$WORK/files.changed" || true; } >"$WORK/files.bulky"
  { grep -vE "$bulky" "$WORK/files.changed" || true; } | pkg_order "$entry" >"$WORK/files.src"
  while IFS= read -r f; do
    a=$( [ -f "$old/$f" ] && wc -l <"$old/$f" | tr -d ' ' || echo 0)
    b=$( [ -f "$new/$f" ] && wc -l <"$new/$f" | tr -d ' ' || echo 0)
    echo "$f: $a → $b lines" >>"$WORK/pkg.bulky.stat"
  done <"$WORK/files.bulky"
  # Note where each file's diff starts, so a cut can name what it dropped.
  # File names hold no control characters (refused above), so a tab
  # separates the fields safely.
  : >"$WORK/pkg.src.index"
  while IFS=$'\t' read -r tier f; do
    off=$(wc -c <"$WORK/pkg.src.diff" | tr -d ' ')
    printf '%s\t%s\t%s\n' "$off" "$tier" "$f" >>"$WORK/pkg.src.index"
    diff -uN --label "a/$f" --label "b/$f" "$old/$f" "$new/$f" 2>/dev/null >>"$WORK/pkg.src.diff" || true
  done <"$WORK/files.src"
  echo "### Source diff"
  echo
  if [ -s "$WORK/pkg.src.diff" ]; then
    echo "Ordered by what runs: the entry point (the action's action.yml, or the reusable workflow the repo calls), then source, then tests, then documentation."
    echo
    cut_to "$WORK/pkg.src.diff" "$BUDGET_PACKAGE" | fence diff
    size=$(wc -c <"$WORK/pkg.src.diff" | tr -d ' ')
    if [ "$size" -gt "$BUDGET_PACKAGE" ]; then
      echo
      echo "### Left out by the cut"
      echo
      awk -F'\t' -v b="$BUDGET_PACKAGE" '
        $1 < b { part = $3; next }
        { n[$2]++; total++ }
        END {
          if (part != "") print "The diff of " part " stops partway."
          if (total) {
            split("entry point,source,tests,documentation", label, ",")
            s = ""
            for (t = 1; t <= 4; t++) if (n[t]) s = s (s == "" ? "" : ", ") n[t] " " label[t]
            print "These " total " changed files were not shown at all (" s "):"
          }
        }' "$WORK/pkg.src.index"
      awk -F'\t' -v b="$BUDGET_PACKAGE" '
        BEGIN { split("entry point,source,tests,documentation", label, ",") }
        $1 >= b { print label[$2] ": " $3 }' "$WORK/pkg.src.index" >"$WORK/pkg.unshown"
      if [ -s "$WORK/pkg.unshown" ]; then
        echo
        cut_to "$WORK/pkg.unshown" "$BUDGET_UNSHOWN" | fence text
      fi
    fi
  else
    echo "No source files changed."
  fi
  echo
  echo "### Generated, vendored, test-data and license-metadata files (line counts only, not reviewed)"
  echo
  if [ -s "$WORK/pkg.bulky.stat" ]; then cut_to "$WORK/pkg.bulky.stat" "$BUDGET_BULKY_STAT" | fence text; else echo "None changed."; fi
}

usage_section() {
  echo "## How this repo uses it"
  echo
  echo "Lines in the repo's base branch that mention \`$1\`:"
  echo
  (cd "$CLONE" && grep -rnIF --exclude-dir=.git -- "$1" . 2>/dev/null || true) >"$WORK/usage.txt"
  if [ -s "$WORK/usage.txt" ]; then cut_to "$WORK/usage.txt" "$BUDGET_USAGE" | fence text; else echo "None found."; fi
}

n=0
if [ "$eco" = github_actions ]; then
  # Pair each action's old and new pin from the PR diff:
  #   uses: owner/repo[/path]@<sha> # <tag>
  re='^([-+])[[:space:]]*(-[[:space:]]*)?uses:[[:space:]]*([^@[:space:]]+)@([0-9a-f]{40})([[:space:]]*#[[:space:]]*([^[:space:]]+))?'
  : >"$WORK/pins"
  while IFS= read -r line; do
    if [[ $line =~ $re ]]; then
      echo "${BASH_REMATCH[1]} ${BASH_REMATCH[3]} ${BASH_REMATCH[4]} ${BASH_REMATCH[6]:-}" >>"$WORK/pins"
    fi
  done <"$WORK/pr.diff"
  awk '{print $2}' "$WORK/pins" | sort -u >"$WORK/actions"
  while IFS= read -r action <&3; do
    old=$(awk -v a="$action" '$1 == "-" && $2 == a {print $3; exit}' "$WORK/pins")
    new=$(awk -v a="$action" '$1 == "+" && $2 == a {print $3; exit}' "$WORK/pins")
    tag=$(awk -v a="$action" '$1 == "+" && $2 == a {print $4; exit}' "$WORK/pins")
    [ -n "$old" ] && [ -n "$new" ] && [ "$old" != "$new" ] || continue
    n=$((n + 1))
    owner_repo=$(cut -d/ -f1-2 <<<"$action")
    sub=$(cut -d/ -f3- <<<"$action")
    # A reusable workflow is pinned by its file, owner/repo/.github/
    # workflows/NAME.yml@sha. It can run anything in its own repository
    # (actions, scripts, a checkout of itself), so the whole repository is
    # what changed: diff that, and name the file. The match is on the path
    # alone, since uses: lines are read without their job or step; an
    # action stored in a directory with that shape would also get the
    # whole-repository diff, which only shows more.
    workflow=
    if [[ $sub =~ ^\.github/workflows/[^/]+\.ya?ml$ ]]; then
      workflow=$sub
      sub=
    fi
    {
      echo "## Package $n: $action"
      echo
      echo "- Old pin: $old"
      if [ -n "$tag" ]; then
        echo "- New pin: $new (the tag comment Dependabot wrote names $tag)"
      else
        echo "- New pin: $new"
      fi
      if [ -z "$tag" ]; then
        echo "- Provenance: NOT CHECKED. The new pin has no tag comment."
      else
        # The tag's commit, peeled from an annotated tag when there is one.
        refs=$("$GIT" ls-remote --tags "https://github.com/$owner_repo" "refs/tags/$tag" "refs/tags/$tag^{}" 2>/dev/null || true)
        tag_sha=$(awk '$2 ~ /\^\{\}$/ {print $1}' <<<"$refs")
        [ -n "$tag_sha" ] || tag_sha=$(awk 'NR == 1 {print $1}' <<<"$refs")
        if [ -z "$tag_sha" ]; then
          echo "- Provenance: FAILED. $owner_repo has no tag $tag."
        elif [ "$tag_sha" = "$new" ]; then
          echo "- Provenance: passed. Tag $tag of $owner_repo is commit $new."
        else
          echo "- Provenance: FAILED. Tag $tag of $owner_repo is commit $tag_sha, not the pinned $new."
        fi
      fi
      [ -z "$sub" ] || echo "- The action lives in the subdirectory $sub/ of the repository."
      [ -z "$workflow" ] || echo "- This is a reusable workflow: the repo calls $workflow. It can run anything in $owner_repo, so the diff below covers the whole repository, starting with that file."
      echo
      ok=true
      for side in old new; do
        sha=$old
        [ $side = old ] || sha=$new
        mkdir -p "$DL/$n.$side"
        if ! "$CURL" -fsSL "https://codeload.github.com/$owner_repo/tar.gz/$sha" | tar -xz -C "$DL/$n.$side" --strip-components 1; then
          ok=false
        fi
      done
      if $ok; then
        pkg_diff "$DL/$n.old${sub:+/$sub}" "$DL/$n.new${sub:+/$sub}" "$owner_repo@$new" "$workflow"
      else
        echo "MISSING: the package couldn't be downloaded, so it was not reviewed."
      fi
      echo
      usage_section "$owner_repo"
    } >"$S/4-pkg-$(printf %03d "$n").md"
  done 3<"$WORK/actions"
fi

if [ "$eco" = go_modules ]; then
  # Old and new versions from go.mod's diff, e.g. "-	example.com/m v1.2.3".
  re='^([-+])[[:space:]]*(require[[:space:]]+)?([A-Za-z0-9._~/-]+\.[A-Za-z0-9._~/-]+)[[:space:]]+(v[0-9][^[:space:]]*)'
  : >"$WORK/mods"
  in_gomod=false
  while IFS= read -r line; do
    case $line in "diff --git "*) in_gomod=false; [[ $line == *" b/go.mod" || $line == *"/go.mod" ]] && in_gomod=true ;; esac
    $in_gomod || continue
    case $line in "---"* | "+++"*) continue ;; esac
    if [[ $line =~ $re ]]; then
      echo "${BASH_REMATCH[1]} ${BASH_REMATCH[3]} ${BASH_REMATCH[4]}" >>"$WORK/mods"
    fi
  done <"$WORK/pr.diff"
  awk '{print $2}' "$WORK/mods" | sort -u >"$WORK/modlist"
  while IFS= read -r mod <&3; do
    old=$(awk -v m="$mod" '$1 == "-" && $2 == m {print $3; exit}' "$WORK/mods")
    new=$(awk -v m="$mod" '$1 == "+" && $2 == m {print $3; exit}' "$WORK/mods")
    [ -n "$old" ] && [ -n "$new" ] && [ "$old" != "$new" ] || continue
    n=$((n + 1))
    {
      echo "## Package $n: $mod"
      echo
      echo "- Old version: $old"
      echo "- New version: $new"
      echo "- Provenance: the Go module proxy and checksum database vouch for both versions; \`go mod download\` fails on a mismatch."
      echo
      old_dir=$(GOFLAGS=-mod=mod GOTOOLCHAIN=local "$GO" mod download -json "$mod@$old" 2>/dev/null | jq -r '.Dir // empty' || true)
      new_dir=$(GOFLAGS=-mod=mod GOTOOLCHAIN=local "$GO" mod download -json "$mod@$new" 2>/dev/null | jq -r '.Dir // empty' || true)
      if [ -n "$old_dir" ] && [ -n "$new_dir" ]; then
        pkg_diff "$old_dir" "$new_dir" "$mod@$new"
      else
        echo "MISSING: the module couldn't be downloaded, so it was not reviewed."
      fi
      echo
      usage_section "$mod"
    } >"$S/4-pkg-$(printf %03d "$n").md"
  done 3<"$WORK/modlist"
fi

if [ "$n" = 0 ]; then
  echo "## Packages" >"$S/4-pkg-000.md"
  echo >>"$S/4-pkg-000.md"
  echo "MISSING: no changed $eco dependency could be read from the PR diff, so no package was reviewed." >>"$S/4-pkg-000.md"
fi

# Join the sections, then hold the total to the budget. The facts and the
# PR diff come first, so a cut only ever drops package detail.
for f in "$S"/*.md; do cat "$f"; echo; done >"$WORK/evidence.full.md"
# The default total scales with the package count so grouped updates do
# not lose their later packages to one tail cut: 60000 covers the fixed
# sections (facts, claims, PR diff) and each package gets 300000, its
# per-package budgets plus headers. One package keeps today's 360000.
# The scaled default is capped at 660000, near 220K tokens at three
# bytes a token, so it stays inside the 262K-token window with room for
# the answer; bigger groups take an honest, marked cut rather than a
# provider failure. BUDGET_TOTAL overrides both for other models.
if [ -n "${BUDGET_TOTAL:-}" ]; then
  total=$BUDGET_TOTAL
else
  packages=$n
  if [ "$packages" -le 0 ]; then packages=1; fi
  total=$((60000 + packages * 300000))
  if [ "$total" -gt 660000 ]; then total=660000; fi
fi
cut_to "$WORK/evidence.full.md" "$total" >"$EV"
echo "$head_sha" >"$WORK/head_sha"
