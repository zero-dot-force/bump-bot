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
# printed. It's matched as a literal string.
set -euo pipefail

dir=${1:?usage: scrub-key.sh DIR}
: "${ENMAAS_KEY:?ENMAAS_KEY is not set}"
[ -d "$dir" ] || exit 0

find "$dir" -type f -exec perl -pi -e 's/\Q$ENV{ENMAAS_KEY}\E/***/g' {} +

left=$(find "$dir" -type f -exec perl -ne 'if (index($_, $ENV{ENMAAS_KEY}) >= 0) { print "$ARGV\n"; close ARGV }' {} +)
if [ -n "$left" ]; then
  echo "the eval key is still in: $left" >&2
  exit 1
fi
