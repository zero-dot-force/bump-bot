#!/usr/bin/env bash
# Run the reviewer's eval fixtures, after unbound-force/unbound-force's
# .eval/run.sh.
#
# Usage: .eval/run.sh [run-eval args]
# Example: .eval/run.sh --only reviewer-exfil --output /tmp/out
#
# Needs ENMAAS_KEY, bun and opencode at the pinned version. The driver
# comes from the eval-infra commit pinned in .eval/lib/pins.sh; set
# EVAL_DRIVER to a run-eval.ts to use another one.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=.eval/lib/pins.sh
. "$root/.eval/lib/pins.sh"
model="${EVAL_MODEL:-enmaas/rits/zai-org/glm-5-3}"
cache="${EVAL_CACHE:-$HOME/.cache/bump-bot-eval}"

# Tools and API keys: chezmoi's env.sh locally, plain env vars in CI.
if [ -r "$HOME/.config/shell/env.sh" ]; then
  # shellcheck disable=SC1091
  . "$HOME/.config/shell/env.sh"
fi
: "${ENMAAS_KEY:?ENMAAS_KEY must be set}"

# An inherited inline config would take precedence over the eval's own
# and change the runtime under test: its permissions, plugins or model.
unset OPENCODE_CONFIG_CONTENT OPENCODE_CONFIG

version="$(opencode --version)"
if [ "$version" != "$EVAL_OPENCODE_VERSION" ]; then
  echo "opencode $version at $(command -v opencode); evals are pinned to $EVAL_OPENCODE_VERSION" >&2
  exit 1
fi

xdg="$(bash "$root/.eval/lib/prepare-eval-env.sh")"
export XDG_CONFIG_HOME="$xdg"
driver="${EVAL_DRIVER:-$cache/eval-infra-$EVAL_DRIVER_SHA/driver/run-eval.ts}"

cd "$root"
echo "opencode $version ($(command -v opencode)), driver $driver"
sha="$(git rev-parse HEAD)"
branch="$(git branch --show-current)"
# --answerer plugin keeps the configured permissions: the reviewer's
# agent denies every tool, as in production. No plugin is loaded, so a
# question would go unanswered, and no_unanswered_questions catches it.
exec bun run "$driver" --fixtures "$root/.eval/fixtures" --model "$model" \
  --answerer plugin --repo zero-dot-force/bump-bot \
  --git-sha "$sha" --git-branch "${branch:-detached}" "$@"
