#!/usr/bin/env bash
# Build the isolated opencode config the evals run under and print the
# directory to use as XDG_CONFIG_HOME. After unbound-force/unbound-force's
# .eval/lib/prepare-eval-env.sh, without its plugins: the reviewer runs
# with `opencode run --pure` in production, so it gets no plugins here
# either. The eval driver is fetched by the commit in pins.sh and cached.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=.eval/lib/pins.sh
. "$here/lib/pins.sh"

model_id="${EVAL_MODEL:-enmaas/rits/zai-org/glm-5-3}"
cache="${EVAL_CACHE:-$HOME/.cache/bump-bot-eval}"
real_config="${XDG_CONFIG_HOME:-$HOME/.config}"

driver="$cache/eval-infra-$EVAL_DRIVER_SHA"
if [ ! -f "$driver/.eval-ready" ]; then
  rm -rf "$driver"
  git init -q "$driver"
  git -C "$driver" fetch -q --depth 1 "$EVAL_DRIVER_URL" "$EVAL_DRIVER_SHA"
  git -C "$driver" checkout -q FETCH_HEAD
  (cd "$driver/driver" && bun install --frozen-lockfile --silent) >&2
  touch "$driver/.eval-ready"
fi

xdg="$cache/xdg"
rm -rf "$xdg"
mkdir -p "$xdg/opencode"

# Only opencode's config is replaced. Everything else in the host config
# directory stays reachable, or mise shims would lose their tool pins.
for entry in "$real_config"/*; do
  [ -e "$entry" ] || [ -L "$entry" ] || continue
  name="$(basename "$entry")"
  [ "$name" = opencode ] || ln -s "$entry" "$xdg/$name"
done

sed -e "s|__MODEL__|$model_id|g" "$here/opencode/opencode.json.tmpl" >"$xdg/opencode/opencode.json"

echo "$xdg"
