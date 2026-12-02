# bump-bot

Agents that review and merge Dependabot updates on their own, and contain a bad version when one gets through.

bump-bot is a [Zero Dot Force](https://github.com/zero-dot-force) tool. The design is in [unbound-force/unbound-force#1237](https://github.com/unbound-force/unbound-force/issues/1237):

- **Reviewer** reads the published package, not the release notes, and checks the change against how the repo uses it.
- **Fixer** opens upgrade PRs for majors and fix PRs when an update breaks something.
- **Merge gate** is a deterministic reusable workflow, no LLM in it. It's the only thing that turns on auto-merge.
- **Watcher, responder and postmortem** find a bad version after it merges, revert and contain it, and turn the miss into a fixture.
- **Red team** keeps adding adversarial fixtures and runs game days.

The merge gate is built. The agents aren't yet.

## Merge gate

[`merge-gate.yml`](.github/workflows/merge-gate.yml) turns auto-merge on for a Dependabot PR when all of these hold, and off again when one stops holding:

1. Dependabot opened the PR from a branch in the repo, and every commit on it is Dependabot's own, verified.
2. Dependabot's metadata gives a known update type (the highest one, for a group).
3. The PR has been open longer than its tier's cooldown.
4. The reviewer's latest review is an approval of the current head SHA.
5. The circuit breaker is off.
6. The repo allows auto-merge and the merge method, and the base branch requires at least one status check.
7. `actions/dependency-review-action` finds no known vulnerabilities.

Auto-merge is turned on pinned to the head SHA, so a later push can't merge on an old approval. It uses only `GITHUB_TOKEN`.

### Use it

```yaml
name: bump-bot merge gate

on:
  pull_request_review:
    types: [submitted, dismissed]
  pull_request:
    types: [synchronize, reopened]
  schedule:
    - cron: "23 * * * *" # a cooldown ends without an event
  workflow_dispatch:

permissions: {}

jobs:
  gate:
    uses: zero-dot-force/bump-bot/.github/workflows/merge-gate.yml@<sha> # main
    permissions:
      contents: write
      pull-requests: write
    with:
      reviewer: ${{ vars.BUMP_BOT_REVIEWER }} # your reviewer App, e.g. my-app[bot]
      breaker: ${{ vars.BUMP_BOT_BREAKER || 'off' }}
```

| Input | Default | |
|---|---|---|
| `reviewer` | (required) | The login whose approval counts: the bot login of the reviewer App you install. The name `bump-bot` on GitHub Apps belongs to someone else, so don't use `bump-bot[bot]`. |
| `cooldowns` | `patch=3 minor=7 major=14 github_actions=14` | Days a PR stays open before it can merge, by update type and by Dependabot ecosystem (from the branch name). The longer one wins. An update type with no entry never merges. |
| `breaker` | `off` | Anything but `off` stops merges and turns off auto-merge the gate turned on. |
| `merge_method` | `rebase` | `rebase`, `squash` or `merge`. |
| `dependency_review` | `true` | Needs the dependency graph. |

bump-bot runs its own gate with [`bump-bot.yml`](.github/workflows/bump-bot.yml), pinned by SHA like any caller. It's skipped until the `BUMP_BOT_REVIEWER` repo variable is set.

The cooldown counts from when Dependabot opened the PR. Dependabot's own `cooldown` setting delays the PR itself, so a release's total age before it merges is the two added together.

### The circuit breaker

The breaker is an Actions variable, `BUMP_BOT_BREAKER`, set on the org or the repo. Unset or `off`, merges go ahead. Anything else (the responder sets it to the incident's URL) stops them everywhere the variable reaches, and the next gate run turns off any auto-merge it had turned on.

## Development

Tools are pinned in `mise.toml`.

```bash
actionlint
shellcheck scripts/*.sh
scripts/test-merge-gate.sh
```

The tests run the workflow's own steps, read out with `yq`, against a fake `gh`.

## License

[Apache 2.0](LICENSE)
