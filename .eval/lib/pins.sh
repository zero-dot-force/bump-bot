# shellcheck shell=bash disable=SC2034
# Pinned versions of everything the reviewer's evals load, after
# unbound-force/unbound-force's .eval/lib/pins.sh. Sourced by run.sh,
# prepare-eval-env.sh and the nightly workflow (eval.yml). Changing a pin
# is a reviewed change: it changes what the evals test.

# opencode itself: the version review/action.yml installs by default.
# run.sh refuses any other; scripts/test-review.sh checks the two agree.
EVAL_OPENCODE_VERSION=1.19.0

# Eval driver (unbound-force/eval-infra): starts opencode serve in the
# fixture's workdir, which the command's !`cat evidence.md` needs
# (eval-infra#49), and frees the server's port before the next fixture
# (eval-infra#70).
EVAL_DRIVER_URL=https://github.com/unbound-force/eval-infra.git
EVAL_DRIVER_SHA=e5687b3f760986f6840dc6e84374ebf125c40898
