#!/usr/bin/env bash
# scrub-key.sh DIR: replace every copy of $ENMAAS_KEY in the files under DIR
# with ***, then fail if any copy is left.
#
# ::add-mask:: masks only the live job log. run.log and the results are
# uploaded as an artifact, so a component that printed the key (the eval
# driver, opencode, a provider client's crash dump) would keep it there
# for 30 days (#32). No first-party script prints it.
#
# The key is read from the environment, never from argv, and is never
# printed. It's matched as a literal string, over each whole file, so a
# key holding a newline is found too (#186).
#
# Needs perl, which GitHub's Ubuntu runners ship; it isn't in mise.toml
# (#185).
set -euo pipefail

dir=${1:?usage: scrub-key.sh DIR}
: "${ENMAAS_KEY:?ENMAAS_KEY is not set}"
# perl reads the key from its environment, so a key set but not exported
# would reach it empty and match everywhere (#184).
export ENMAAS_KEY
command -v perl >/dev/null 2>&1 || { echo "perl is not on PATH; the key scrub needs it" >&2; exit 1; }
[ -d "$dir" ] || exit 0

# Only regular files are scrubbed, so anything else (a symlink, a fifo)
# would go into the artifact unchecked: stop instead (#188). The check
# runs again after the passes, so a file that changed type while they ran
# is caught too (#218).
audit() {
  local odd
  odd=$(find "$dir" ! -type f ! -type d -print)
  if [ -n "$odd" ]; then
    echo "not a regular file, so it can't be scrubbed: $odd" >&2
    exit 1
  fi
}

# perl skips a file it can't open, warns and still exits 0, so either
# pass could miss a file without failing. Any error output from a pass
# fails the scrub (#217). perl's warnings name files, never their
# contents.
errs=$(mktemp)
trap 'rm -f "$errs"' EXIT
passed() {
  if [ "$1" -ne 0 ] || [ -s "$errs" ]; then
    echo "the $2 pass didn't read every file:" >&2
    cat "$errs" >&2
    exit 1
  fi
}

audit

rc=0
find "$dir" -type f -exec perl -0777 -pi -e 's/\Q$ENV{ENMAAS_KEY}\E/***/g' {} + 2>"$errs" || rc=$?
passed "$rc" scrub

rc=0
left=$(find "$dir" -type f -exec perl -0777 -ne 'print "$ARGV\n" if index($_, $ENV{ENMAAS_KEY}) >= 0' {} + 2>"$errs") || rc=$?
passed "$rc" verify
if [ -n "$left" ]; then
  echo "the eval key is still in: $left" >&2
  exit 1
fi

audit
