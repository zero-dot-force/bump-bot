#!/usr/bin/env bash
# Gather the evidence for one Dependabot PR into $WORK/evidence.md.
#
# Everything here is deterministic: no model runs. The reviewer only sees
# what this writes. Sections are cut to fit the model's context, and every
# cut says so, so the reviewer can call the evidence too thin.
#
# Env: REPO (owner/name), PR (number), WORK (an empty directory),
#      CLONE (a checkout of the PR's base branch), GH_TOKEN.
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
# Each package's source diff gets this much at first. A package cut at it
# then gets the room the rest of the evidence left under the total (see
# the join below), so the total, not this, bounds what the model reads.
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

# Tier labels, in order. pkg_order prints the tier's number.
TIERS="entry point,source,other,tests,documentation"

# pkg_order [ENTRY]: read changed paths on stdin and print "TIER<tab>PATH",
# ordered by what runs, so a cut drops what matters least:
#   1 entry point: ENTRY, or action.yml at the package's root
#   2 source: everything not below
#   3 other: what runs only when the code uses it. Dependency lockfiles
#     (aube-lock.yaml, mise.lock, Cargo.lock and the like; the bulky
#     ones get line counts below), and in a Go module every file that
#     isn't part of its Go build: a consumer compiles only .go files
#     (and cgo and assembly sources) and go.mod, so scripts, configs and
#     the like run only if go:embed or the code reads them
#   4 tests: test and e2e directories, *_test.go, *.test.js and the like
#   5 documentation: docs/ and adr/ directories, and README, CHANGELOG,
#     LICENSE and the like at the root
# Nothing is dropped here: tiers only decide the order.
pkg_order() {
  awk -v entry="${1:-}" -v eco="$eco" '
    {
      t = 2
      if ($0 == entry || $0 ~ /^action\.ya?ml$/) t = 1
      else if ($0 ~ /(^|\/)(docs?|adrs?)\// || $0 ~ /^(README|CHANGELOG|CHANGES|HISTORY|LICENSE|LICENCE|NOTICE|CONTRIBUTING|SECURITY|CODE_OF_CONDUCT)([.][^\/]*)?$/) t = 5
      else if ($0 ~ /(^|\/)(tests?|__tests__|spec|e2e)\// || $0 ~ /_test\.[A-Za-z]+$/ || $0 ~ /\.(test|spec)\.[cm]?[jt]sx?$/) t = 4
      else if ($0 ~ /(^|\/)[^\/]+[-.]lock(\.(ya?ml|json|toml))?$/ || $0 ~ /\.lockb$/ || $0 ~ /(^|\/)go\.work\.sum$/) t = 3
      else if (eco == "go_modules" && $0 !~ /(^|\/)go\.mod$/ && $0 !~ /\.(go|c|h|s|S|sx|cc|cpp|cxx|hh|hpp|hxx|m|f|F|for|f90|syso|swig|swigcxx)$/) t = 3
      print t "\t" $0
    }' | LC_ALL=C sort -t "$(printf '\t')" -k1,1n -k2
}

# pkg_prepare OLD NEW NAME [ENTRY]: inventory and diff two unpacked
# package trees into $P, the package's own directory, for pkg_render.
# The source diff is ordered by what runs (see pkg_order). Generated,
# vendored and license-metadata paths get line counts only: they can't be
# read in this budget, and the reviewer is told so. ENTRY is the file the
# repo calls, for a reusable workflow, relative to the trees.
pkg_prepare() {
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
    echo refused >"$P/kind"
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
  : >"$P/src.diff"
  : >"$P/bulky.stat"
  local f a b tier off
  { grep -E "$bulky" "$WORK/files.changed" || true; } >"$WORK/files.bulky"
  { grep -vE "$bulky" "$WORK/files.changed" || true; } | pkg_order "$entry" >"$WORK/files.src"
  while IFS= read -r f; do
    a=$( [ -f "$old/$f" ] && wc -l <"$old/$f" | tr -d ' ' || echo 0)
    b=$( [ -f "$new/$f" ] && wc -l <"$new/$f" | tr -d ' ' || echo 0)
    echo "$f: $a → $b lines" >>"$P/bulky.stat"
  done <"$WORK/files.bulky"
  # Note where each file's diff starts, so a cut can name what it dropped.
  # File names hold no control characters (refused above), so a tab
  # separates the fields safely.
  : >"$P/src.index"
  while IFS=$'\t' read -r tier f; do
    off=$(wc -c <"$P/src.diff" | tr -d ' ')
    printf '%s\t%s\t%s\n' "$off" "$tier" "$f" >>"$P/src.index"
    diff -uN --label "a/$f" --label "b/$f" "$old/$f" "$new/$f" 2>/dev/null >>"$P/src.diff" || true
  done <"$WORK/files.src"
  echo diff >"$P/kind"
}

# pkg_render DIR BUDGET: the package diff pkg_prepare left in DIR, with
# its source diff cut to BUDGET. A cut is followed by every file it left
# out, by kind, so the reviewer can tell a cut that only drops
# documentation from one that drops code. The list always names at least
# the file the cut stopped in, however little of it was left out.
pkg_render() {
  local d=$1 budget=$2 size
  case $(cat "$d/kind") in
    refused)
      echo "### Source diff"
      echo
      echo "Not shown: the package has file names with control characters in them, so its files can't be listed reliably."
      return 0 ;;
    diff) ;;
    *) return 0 ;; # missing: the package's head says so
  esac
  echo "### Source diff"
  echo
  if [ -s "$d/src.diff" ]; then
    echo "Ordered by what runs: the entry point (the action's action.yml, or the reusable workflow the repo calls), then source, then other files (lockfiles, and in a Go module the files outside its Go build), then tests, then documentation."
    echo
    cut_to "$d/src.diff" "$budget" | fence diff
    size=$(wc -c <"$d/src.diff" | tr -d ' ')
    if [ "$size" -gt "$budget" ]; then
      echo
      echo "### Left out by the cut"
      echo
      # A file's diff runs from its offset to the next file's. One the cut
      # falls inside is partly shown; one that starts at or past the cut
      # is not shown at all.
      awk -F'\t' -v b="$budget" -v size="$size" -v tiers="$TIERS" -v list="$d/unshown" '
        { off[NR] = $1 + 0; tier[NR] = $2; path[NR] = $3 }
        END {
          split(tiers, label, ",")
          printf "" >list
          for (i = 1; i <= NR; i++) {
            end = i < NR ? off[i + 1] : size
            if (end <= b) continue
            if (off[i] < b) {
              print "The diff of " path[i] " stops partway. " (b - off[i]) " of its " (end - off[i]) " bytes are shown."
              print label[tier[i]] " (partly shown): " path[i] >list
              continue
            }
            n[tier[i]]++; total++
            print label[tier[i]] ": " path[i] >list
          }
          if (total) {
            s = ""
            for (t = 1; t <= 5; t++) if (n[t]) s = s (s == "" ? "" : ", ") n[t] " " label[t]
            print "These " total " changed files were not shown at all (" s "):"
          } else print "No other changed file was left out:"
        }' "$d/src.index"
      echo
      cut_to "$d/unshown" "$BUDGET_UNSHOWN" | fence text
    fi
  else
    echo "No source files changed."
  fi
  echo
  echo "### Generated, vendored, test-data and license-metadata files (line counts only, not reviewed)"
  echo
  if [ -s "$d/bulky.stat" ]; then cut_to "$d/bulky.stat" "$BUDGET_BULKY_STAT" | fence text; else echo "None changed."; fi
}

usage_section() {
  echo "## How this repo uses it"
  echo
  echo "Lines in the PR's base branch that mention \`$1\`:"
  echo
  (cd "$CLONE" && grep -rnIF --exclude-dir=.git -- "$1" . 2>/dev/null || true) >"$WORK/usage.txt"
  if [ -s "$WORK/usage.txt" ]; then cut_to "$WORK/usage.txt" "$BUDGET_USAGE" | fence text; else echo "None found."; fi
}

# mod_dir MOD@VER: download a Go module and print its directory. On a
# failure, print nothing, add the reason to $WORK/go.why, and return 1.
# GOTOOLCHAIN=auto lets go fetch the newer toolchain a module's go line
# asks for: with GOTOOLCHAIN=local, the runner's own Go failed every such
# module (#284). A toolchain is itself a module from the proxy, and the
# checksum database checks it as it checks the module, so that check is
# pinned here: GOENV=off ignores any go env file, GOSUMDB names the
# database, and the variables that exempt modules from it are cleared.
# The download runs in an empty directory, so no go.mod or go.work
# around it chooses the toolchain.
mod_dir() {
  local out dir why rc=0
  mkdir -p "$WORK/gomod"
  out=$(cd "$WORK/gomod" && GOENV=off GOWORK=off GOFLAGS=-mod=mod GOTOOLCHAIN=auto \
    GOSUMDB=sum.golang.org GONOSUMDB='' GOPRIVATE='' GOINSECURE='' \
    "$GO" mod download -json "$1" 2>"$WORK/go.err") || rc=$?
  dir=$(jq -r '.Dir // empty' <<<"$out" 2>/dev/null || true)
  if [ "$rc" = 0 ] && [ -n "$dir" ] && [ -d "$dir" ]; then
    echo "$dir"
    return 0
  fi
  # go reports a module's own failure in the JSON; anything else, such as
  # a toolchain it couldn't fetch, goes to stderr.
  why=$(jq -r '.Error // empty' <<<"$out" 2>/dev/null || true)
  [ -n "$why" ] || why=$(grep -v '^[[:space:]]*$' "$WORK/go.err" | tail -n 1 || true)
  [ -n "$why" ] || why="go exited with status $rc and said nothing"
  # go's own errors start with the module and version; say them once.
  case $why in "$1"*) ;; *) why="$1: $why" ;; esac
  printf '%s\n' "$why" | LC_ALL=C tr -d '\000-\010\013-\037\177' >>"$WORK/go.why"
  return 1
}

# Each package's parts go to its own directory under $PK: head.md (its
# facts, or why it's missing), what pkg_prepare leaves for pkg_render,
# and tail.md (how the repo uses it). They're joined once every
# package's budget is known (see the join below).
PK=$WORK/packages
rm -rf "$PK"
mkdir -p "$PK"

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
    P=$PK/$(printf %03d "$n")
    mkdir -p "$P"
    echo missing >"$P/kind"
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
    } >"$P/head.md"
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
      pkg_prepare "$DL/$n.old${sub:+/$sub}" "$DL/$n.new${sub:+/$sub}" "$owner_repo@$new" "$workflow"
    else
      echo "MISSING: the package couldn't be downloaded, so it was not reviewed." >>"$P/head.md"
    fi
    { echo; usage_section "$owner_repo"; } >"$P/tail.md"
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
    P=$PK/$(printf %03d "$n")
    mkdir -p "$P"
    echo missing >"$P/kind"
    {
      echo "## Package $n: $mod"
      echo
      echo "- Old version: $old"
      echo "- New version: $new"
      echo "- Provenance: the Go module proxy and checksum database vouch for both versions; \`go mod download\` fails on a mismatch."
      echo
    } >"$P/head.md"
    : >"$WORK/go.why"
    if old_dir=$(mod_dir "$mod@$old") && new_dir=$(mod_dir "$mod@$new"); then
      pkg_prepare "$old_dir" "$new_dir" "$mod@$new"
    else
      {
        echo "MISSING: the module couldn't be downloaded, so it was not reviewed."
        echo
        echo "\`go mod download\` gave this reason:"
        echo
        cut_to "$WORK/go.why" 2000 | fence text
      } >>"$P/head.md"
    fi
    { echo; usage_section "$mod"; } >"$P/tail.md"
  done 3<"$WORK/modlist"
fi

if [ "$n" = 0 ]; then
  echo "## Packages" >"$S/4-pkg-000.md"
  echo >>"$S/4-pkg-000.md"
  echo "MISSING: no changed $eco dependency could be read from the PR diff, so no package was reviewed." >>"$S/4-pkg-000.md"
fi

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

# join_sections OUT: build each package's section at the budget in its
# budget file, then join every section, in order, into OUT.
join_sections() {
  local d
  for d in "$PK"/*/; do
    d=${d%/}
    [ -d "$d" ] || continue # no packages: the glob stays unexpanded
    { cat "$d/head.md"; pkg_render "$d" "$(cat "$d/budget")"; cat "$d/tail.md"; } >"$S/4-pkg-${d##*/}.md"
  done
  for f in "$S"/*.md; do cat "$f"; echo; done >"$1"
}

# First every package's source diff gets BUDGET_PACKAGE. A package that
# big is often the only one in its PR, or sits next to small ones, and
# then most of the total goes unused while the reviewer is told code was
# left out (#284). So the room left under the total goes to the packages
# that were cut, shared evenly, none getting more than it needs. Each
# keeps 2000 bytes of it back for the cut's own notes and fences. If the
# evidence still comes out over the total, it's built at BUDGET_PACKAGE
# after all. Either way the facts and the PR diff come first, so the
# total's cut below only ever drops package detail.
need=$WORK/budget.need
: >"$need"
for d in "$PK"/*/; do
  d=${d%/}
  [ -d "$d" ] || continue
  echo "$BUDGET_PACKAGE" >"$d/budget"
  if [ "$(cat "$d/kind")" = diff ]; then
    size=$(wc -c <"$d/src.diff" | tr -d ' ')
    [ "$size" -le "$BUDGET_PACKAGE" ] || echo "${d##*/} $((size - BUDGET_PACKAGE))" >>"$need"
  fi
done
join_sections "$WORK/evidence.full.md"
size=$(wc -c <"$WORK/evidence.full.md" | tr -d ' ')
room=$((total - size - 2000 * $(wc -l <"$need")))
if [ -s "$need" ] && [ "$room" -gt 0 ]; then
  # Fill the smallest needs first, so what one doesn't take goes on to
  # the next.
  sort -k2,2n "$need" | awk -v room="$room" '
    { id[NR] = $1; want[NR] = $2 }
    END {
      for (i = 1; i <= NR; i++) {
        share = int(room / (NR - i + 1))
        give = want[i] < share ? want[i] : share
        print id[i], give
        room -= give
      }
    }' | while read -r id give; do
    echo $((BUDGET_PACKAGE + give)) >"$PK/$id/budget"
  done
  join_sections "$WORK/evidence.shared.md"
  if [ "$(wc -c <"$WORK/evidence.shared.md" | tr -d ' ')" -le "$total" ]; then
    mv "$WORK/evidence.shared.md" "$WORK/evidence.full.md"
  else
    for d in "$PK"/*/; do echo "$BUDGET_PACKAGE" >"${d%/}/budget"; done
    join_sections "$WORK/evidence.full.md"
  fi
fi
cut_to "$WORK/evidence.full.md" "$total" >"$EV"
echo "$head_sha" >"$WORK/head_sha"
