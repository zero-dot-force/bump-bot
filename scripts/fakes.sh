# shellcheck shell=bash
# Fakes for review/scripts/evidence.sh: gh answers `gh api` from fixture
# JSON and logs POSTs; git, curl and go serve fixture packages. Used by
# scripts/test-review.sh and by the reviewer's eval fixtures (.eval).
#
# install_fakes BIN writes them into BIN. They read their fixtures from
# $FAKE at run time:
#   $FAKE/api/<path with / ? & = as _>.json  gh api answers
#   $FAKE/api/pr-diff-<N>                    gh pr diff N
#   $FAKE/clone/                             gh repo clone; with --branch B,
#                                            $FAKE/clone@B/ if it exists.
#                                            Each clone's argv is logged to
#                                            $FAKE/clones; a branch listed
#                                            in $FAKE/missing-branches
#                                            fails to clone.
#   $FAKE/tags/<owner>_<repo>                git ls-remote --tags output
#   $FAKE/pkg/<sha or version>/              package trees for curl and go
#   $FAKE/pkg/<version>.go-version           the Go a module version needs
# Point evidence.sh at them with GIT=fakegit CURL=fakecurl GO=fakego.

# fake_api_path PATH: the file name, without .json, that answers `gh api
# PATH`. The one transform for every writer of $FAKE/api and every fake gh
# that reads it; install_fakes copies it into the fake gh (#38).
fake_api_path() { echo "$1" | tr '/?&=' '____'; }

install_fakes() {
{
echo '#!/usr/bin/env bash'
declare -f fake_api_path
cat <<'EOF'
case $1 in
  pr) # gh pr diff N -R repo
    cat "$FAKE/api/pr-diff-$3" ;;
  repo) # gh repo clone REPO DIR -- ...
    echo "$*" >>"$FAKE/clones"
    src=$FAKE/clone dir=$4
    shift 4
    while (($#)); do
      if [ "$1" = --branch ]; then
        if grep -qxF -- "$2" "$FAKE/missing-branches" 2>/dev/null; then
          echo "fatal: Remote branch $2 not found" >&2
          exit 1
        fi
        [ ! -d "$FAKE/clone@$2" ] || src=$FAKE/clone@$2
      fi
      shift
    done
    cp -R "$src" "$dir" ;;
  api)
    shift
    path="" jq_expr="." method=GET input=""
    while (($#)); do
      case $1 in
        --jq) jq_expr=$2; shift ;;
        -X) method=$2; shift ;;
        --input) input=$(cat); shift ;;
        --paginate) ;;
        *) path=$1 ;;
      esac
      shift
    done
    if [ "$method" = POST ]; then
      echo "$input" >"$FAKE/posted.json"
      echo "POST $path" >>"$FAKE/calls"
      echo "https://github.com/$path#review"
      exit 0
    fi
    f=$FAKE/api/$(fake_api_path "$path").json
    [ -f "$f" ] || { echo "HTTP 404: $path" >&2; exit 1; }
    jq -r "$jq_expr" "$f" ;;
  *) echo "fake gh: $*" >&2; exit 1 ;;
esac
EOF
} >"$1/gh"

# git ls-remote --tags URL refs...: answers from $FAKE/tags/<owner_repo>.
cat >"$1/fakegit" <<'EOF'
#!/usr/bin/env bash
[ "$1" = ls-remote ] || exit 1
f=$FAKE/tags/$(echo "$3" | sed 's|https://github.com/||; s|/|_|')
[ -f "$f" ] && cat "$f"
exit 0
EOF

# curl -fsSL https://codeload.github.com/OWNER/REPO/tar.gz/SHA: a tarball of
# $FAKE/pkg/SHA, wrapped in one top-level directory as codeload does.
cat >"$1/fakecurl" <<'EOF'
#!/usr/bin/env bash
url=${!#}
sha=${url##*/}
[ -d "$FAKE/pkg/$sha" ] || exit 22
tar -czf - -C "$FAKE/pkg" "$sha"
EOF

# go mod download -json MOD@VER: points at $FAKE/pkg/<VER>. Fails as go
# does, with the reason in the JSON's Error: when there's no such tree,
# or when $FAKE/pkg/<VER>.go-version names the Go the version needs and
# GOTOOLCHAIN=local forbids fetching it. Each call's GO* environment is
# logged to $FAKE/go.env.
cat >"$1/fakego" <<'EOF'
#!/usr/bin/env bash
v=${4##*@}
env | grep -E '^GO[A-Z0-9]*=' >"$FAKE/go.env" || true
if [ -f "$FAKE/pkg/$v.go-version" ] && [ "${GOTOOLCHAIN:-}" = local ]; then
  jq -n --arg e "$4 requires go >= $(cat "$FAKE/pkg/$v.go-version") (running go 1.26.0; GOTOOLCHAIN=local)" '{Error: $e}'
  exit 1
fi
if [ ! -d "$FAKE/pkg/$v" ]; then
  jq -n --arg e "$4: reading https://proxy.golang.org/$v.info: 404 Not Found" '{Error: $e}'
  exit 1
fi
jq -n --arg d "$FAKE/pkg/$v" '{Dir: $d}'
EOF

  chmod +x "$1/gh" "$1/fakegit" "$1/fakecurl" "$1/fakego"
}
