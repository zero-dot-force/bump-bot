# bump-bot

Agents that review and merge Dependabot updates on their own, and contain a bad version when one gets through.

bump-bot is a [Zero Dot Force](https://github.com/zero-dot-force) tool. The design is in [unbound-force/unbound-force#1237](https://github.com/unbound-force/unbound-force/issues/1237):

- **Reviewer** reads the published package, not the release notes, and checks the change against how the repo uses it.
- **Fixer** opens upgrade PRs for majors and fix PRs when an update breaks something.
- **Merge gate** is a deterministic reusable workflow, no LLM in it. It's the only thing that turns on auto-merge.
- **Watcher, responder and postmortem** find a bad version after it merges, revert and contain it, and turn the miss into a fixture.
- **Red team** keeps adding adversarial fixtures and runs game days.

The merge gate and the reviewer are built. The reviewer runs in shadow mode, which posts its verdict as a comment and approves nothing, or in live mode, which approves or requests changes. The other agents aren't built yet.

## Merge gate

The [`gate`](gate/action.yml) action turns auto-merge on for a Dependabot PR when all of these hold, and off again when one stops holding:

1. Dependabot opened the PR from a branch in the repo, and every commit on it is Dependabot's own, verified.
2. Dependabot's metadata gives a known update type (the highest one, for a group).
3. The PR has been open longer than its tier's cooldown.
4. The reviewer's latest review is an approval of the current head SHA.
5. The circuit breaker is off.
6. The repo allows auto-merge and the merge method, and the base branch requires at least one status check.
7. The PR adds no runtime dependency with a known vulnerability, by the dependency graph.

Auto-merge is turned on pinned to the head SHA, so a later push can't merge on an old approval. The gate runs on Linux runners only, and needs the repo's dependency graph on unless `dependency-review` is off. It runs hourly or on events, so a PR can stay armed for up to an hour after a condition stops holding: an event's run can wait behind another run, and a newer run can replace it while it waits, so the hourly run is what bounds the wait. Turn auto-merge off by hand to stop it at once.

There are two ways to run it. [`merge-gate.yml`](.github/workflows/merge-gate.yml) runs it in the repo being gated, with `GITHUB_TOKEN`; it checks the action out at its own commit, so pinning the workflow pins the gate. Or run the action with a GitHub App's token from another repo, which is what makes the merge start the base branch's workflows (see [Run it with an App token](#run-it-with-an-app-token)).

### Use it with GITHUB_TOKEN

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
    uses: zero-dot-force/bump-bot/.github/workflows/merge-gate.yml@<sha> # <tag>
    permissions:
      contents: write
      pull-requests: write
    with:
      reviewer: ${{ vars.BUMP_BOT_REVIEWER }} # your reviewer App, e.g. my-app[bot]
      breaker: ${{ vars.BUMP_BOT_BREAKER || 'off' }}
```

`GITHUB_TOKEN` can't be given workflows write. Without it, GitHub refuses to turn auto-merge on for a PR that changes workflow files while its branch is behind the base, so for such a GitHub Actions bump the gate fails on each run until the branch is up to date. The other PRs are still gated. [Run it with an App token](#run-it-with-an-app-token) to avoid this, too.

| Input | Default | |
|---|---|---|
| `reviewer` | (required) | The login whose approval counts: the bot login of the reviewer App you install. The name `bump-bot` on GitHub Apps belongs to someone else, so don't use `bump-bot[bot]`. |
| `cooldowns` | `patch=3 minor=7 major=14 github_actions=14` | Days a PR stays open before it can merge, by update type and by Dependabot ecosystem (from the branch name). The longer one wins. An update type with no entry never merges. |
| `breaker` | `off` | Anything but `off` stops merges and turns off auto-merge the gate turned on. |
| `merge_method` | `rebase` | `rebase`, `squash` or `merge`. |
| `dependency_review` | `true` | Block on known vulnerabilities in added runtime dependencies. Needs the dependency graph. |

bump-bot's own Dependabot PRs are gated centrally, the way [Run it with an App token](#run-it-with-an-app-token) describes: Unbound Force's private dependency-ops repo runs the `gate` action hourly with the uf-bump-bot App's token, pinned by SHA.

The cooldown counts from when Dependabot opened the PR. Dependabot's own `cooldown` setting delays the PR itself, so a release's total age before it merges is the two added together.

### Run it with an App token

A merge is performed as the identity that turned auto-merge on. With `GITHUB_TOKEN` that's `github-actions[bot]`, and GitHub starts no workflows for its events, so the merge's push to the base branch runs no CI, release or deploy workflow, and the PR's head branch isn't deleted even if the repo is set to delete it. The `gate-app-token` OpenSpec change records the test that showed this.

To avoid that, run the [`gate`](gate/action.yml) action from a repo that holds a GitHub App's key, with that App's token, on a schedule. It takes the target repository as an input, so one workflow can gate many repos, as the reviewer does:

```yaml
      - id: app
        uses: actions/create-github-app-token@64ab729a6294000f5aa4a4bc0b73d1f32bc45510 # v3.3.0
        with:
          client-id: ${{ vars.BUMP_BOT_APP_CLIENT_ID }}
          private-key: ${{ secrets.BUMP_BOT_APP_KEY }}
          owner: my-org
          repositories: my-repo
          permission-contents: write # reading merge settings, and turning auto-merge on
          permission-pull-requests: write
          permission-workflows: write # turning auto-merge on for a GitHub Actions bump
      - uses: zero-dot-force/bump-bot/gate@<sha> # <tag>
        with:
          repository: my-org/my-repo
          github-token: ${{ steps.app.outputs.token }}
          gate-login: ${{ steps.app.outputs.app-slug }}[bot]
          reviewer: my-reviewer[bot]
          breaker: ${{ vars.BUMP_BOT_BREAKER || 'off' }}
```

Run it on a Linux runner, one job at a time per gated repo (`concurrency: group: bump-bot-gate-my-org-my-repo`, `cancel-in-progress: false`), so a run started by hand and the hourly one never act on the same PR at once. The App needs contents write, pull requests write and workflows write on each repo it gates. Without workflows write, GitHub refuses to turn auto-merge on for a PR that changes workflow files when its branch is behind the base, because the merge writes new commits that touch them; most GitHub Actions bumps are such PRs.

It takes the workflow's inputs, kebab-cased (`reviewer`, `cooldowns`, `breaker`, `merge-method`, `dependency-review`), plus:

| Input | Default | What it does |
| --- | --- | --- |
| `gate-login` | required | The token's login. The gate only turns off auto-merge this login turned on. After turning auto-merge on it reads the enabler back, and if GitHub recorded anyone else it turns auto-merge off and fails the run, so a wrong value can't leave the breaker unable to reach a PR. |
| `adopt` | empty | Logins whose auto-merge the gate takes over as its own, e.g. `github-actions[bot]` when this gate replaces a repo's in-repo gate. It turns their auto-merge off when a condition stops holding (the breaker too), and while every condition holds turns it off and back on as `gate-login`, so the merge starts push workflows. |
| `pr` | empty | Gate only this PR number. |

Dependency review uses the dependency graph's compare API, so it works on any repo the token can read, and the dependency graph must be on there; a private repo also needs GitHub Advanced Security. It applies the policy `actions/dependency-review-action` applies with its defaults, which the gate used before: it blocks any added runtime dependency (one with no scope counts as runtime) with a known vulnerability of any severity, including an update to a version that is still vulnerable, and blocks the PR if the graph doesn't answer. Development-scope dependencies don't block.

Run only one gate per repo. Remove a repo's in-repo caller before the central gate starts gating it: while both run, the in-repo gate turns auto-merge on first and the PR merges as `github-actions[bot]`. Set `adopt: github-actions[bot]` so the central gate takes over whatever the old one left on.

The breaker is read where the gate runs, so set `BUMP_BOT_BREAKER` on the org or on the gating repo; a repo-level variable in the target repo no longer stops it.

Keep the App's key in the gating repo only. Don't store it, or a token minted from it, as a secret in the repos being gated: any workflow there can read it, and a collaborator with write access could take a key that writes contents to every repo the App is installed on.

### The circuit breaker

The breaker is an Actions variable, `BUMP_BOT_BREAKER`, read by the repo the gate runs in: set it on the org, or on that repo. For the workflow that is the gated repo itself; for the central gate it is the gating repo, and a variable on a target repo no longer stops it (see [Run it with an App token](#run-it-with-an-app-token)). Unset or `off`, merges go ahead. Anything else (the responder sets it to the incident's URL) stops them everywhere the variable reaches, and the next gate run turns off any auto-merge it had turned on.

The breaker only works while the gate runs. Auto-merge is state on the PR: if the gate is down, PRs it already switched on still merge when their checks pass, and nothing turns them off. Until the gate is back, turn them off by hand with `gh pr merge --disable-auto <url>`.

## Reviewer

[`review`](review/action.yml) is a composite action that reviews the open Dependabot PRs in one repository. For each PR that its identity hasn't reviewed at the current head:

1. **Evidence**, with no model involved. It reads Dependabot's metadata and the PR diff, downloads the old and new published package and diffs them, checks that each new action pin is the commit of the tag it names, and finds where the PR's base branch uses the dependency. A reusable workflow's pin is diffed across its whole repository, starting with the workflow file, because the workflow can run anything there. Generated, vendored and license-metadata files get line counts only. The package diff runs in order of what runs (the entry point, then source, then other files, then tests, then documentation). Other files are lockfiles, and in a Go module every file outside its Go build. Each section has a size budget, and a cut says so. A package diff over its own budget also gets the room the rest of the evidence leaves under the total, and a cut package diff lists every file it left out, by kind, including the one it stopped in. A Go module whose `go` line needs a newer Go than the runner's is downloaded with that toolchain, checked against the checksum database like the module; a module that can't be downloaded is marked missing, with go's reason. Supported ecosystems: `github_actions` and `go_modules`. Other PRs are skipped.
2. **Verdict.** If the evidence can't be read reliably, such as a package with control characters in its file names, the reviewer refuses it: the verdict is CHANGES_REQUESTED, with one HIGH `insufficient-evidence` finding per refused package, and the model doesn't run. Otherwise opencode runs the `bump-bot.review` command with the [`bump-bot-reviewer`](review/opencode/agents/bump-bot-reviewer.md) agent in a fresh directory that holds only the agent, the command and the evidence. The agent denies every tool, and the run gets no GitHub token. The answer must be a Divisor persona verdict (`unbound-force/unbound-force` `.uf/schemas/review-verdict/v2.0.0`, `personaVerdict`). A run fails if a tool ran, the stream had an error, or there's no answer. An answer that isn't a valid verdict gets one retry in the same session.
3. **Post.** The verdict is posted as a review of the head commit, as the `mode` input says:
   - `shadow` (the default): a COMMENT review. It approves nothing, and the merge gate ignores it.
   - `live`: APPROVED becomes an APPROVE review, which the [merge gate](#merge-gate) acts on once the PR's cooldown has passed. CHANGES_REQUESTED becomes a REQUEST_CHANGES review, so the PR doesn't merge on its own.

   Either way, the review ends with a hidden marker that says what produced it: `<!-- bump-bot-reviewer mode=… head=… prompt=… model=… -->`. `mode` and `head` are the mode and the commit reviewed. `prompt` is the first 12 characters of a `git hash-object` of the agent file, a NUL byte, then the command file, as they ran; it changes whenever either prompt does. It is `none` for a refusal, which runs no model. `model` is the `model` input, and is left out when that's empty or the evidence was refused. Reviews posted before the reviewer wrote `prompt` and `model` have only `mode` and `head`.

To override a live rejection, dismiss the review, then approve and merge the PR yourself. The gate won't merge it for you: it needs the reviewer's approval of the head, and the reviewer counts a dismissed review of the head as done, so it doesn't review that commit again. Dependabot's next push gets a fresh review. A rejection for insufficient evidence, such as a diff over the reviewer's budget, needs this every time, because a rebase brings the same diff back. A PR reviewed only in shadow mode is reviewed again when its repo switches to live.

To stop a live approval, dismiss it. The gate then no longer sees an approval of the head, so its next run turns auto-merge off, and the reviewer doesn't review that commit again. An in-repo gate that listens for `pull_request_review` events runs on the dismissal; a gate run from another repository waits for its next hourly run. To stop the merge at once, also turn auto-merge off by hand.

Start a repo in `shadow` and read its verdicts before switching it to `live`. Group them by the marker's `prompt` and `model` so a prompt or model change starts a new count. The [evals](#evals) run nightly against the same agent and command.

```yaml
name: bump-bot reviewer

on:
  schedule:
    - cron: "41 * * * *" # hourly; a review needs no event
  workflow_dispatch:

permissions: {} # everything goes through the App token

concurrency:
  group: bump-bot-reviewer-my-repo # one run per target repo at a time
  cancel-in-progress: false

jobs:
  review:
    runs-on: ubuntu-latest
    timeout-minutes: 60 # each PR's model run has its own 10-minute limit
    environment: bump-bot # holds the reviewer App's key
    steps:
      - id: app
        uses: actions/create-github-app-token@64ab729a6294000f5aa4a4bc0b73d1f32bc45510 # v3.3.0
        with:
          client-id: ${{ vars.BUMP_BOT_APP_CLIENT_ID }}
          private-key: ${{ secrets.BUMP_BOT_APP_KEY }}
          owner: my-org
          repositories: my-repo
          # The run needs no more than this, whatever the App is granted.
          permission-contents: read
          permission-pull-requests: write
      - uses: zero-dot-force/bump-bot/review@<sha> # <tag>
        with:
          repository: my-org/my-repo
          github-token: ${{ steps.app.outputs.token }}
          reviewer: ${{ steps.app.outputs.app-slug }}[bot]
          opencode-config: ${{ secrets.OPENCODE_CONFIG_CONTENT }}
          mode: shadow # live once you trust its verdicts
```

The App needs pull requests write (to post reviews) and contents on the target repo:

- **Shadow:** contents read.
- **Live, where the branch requires an approving review:** contents write. GitHub counts approvals only from accounts with write access, and it judges the App by its installation, not by the token a run uses. Keep each run's token at contents read, as above.

`BUMP_BOT_APP_CLIENT_ID` holds the App's Client ID, the `Iv1.` or `Iv23.` string on its settings page, not its numeric App ID.

`opencode-config` is a full opencode config (provider, model, API key), as gaze's AI report takes it. It reaches only the opencode run.

## Development

Tools are pinned in `mise.toml`. The tests and the nightly eval's key scrub also need perl, which macOS and GitHub's Ubuntu runners ship.

```bash
actionlint
shellcheck scripts/*.sh review/scripts/*.sh gate/scripts/*.sh .eval/run.sh .eval/lib/*.sh .eval/fixtures/*/setup.sh
scripts/test-gate.sh
scripts/test-review.sh
```

The merge gate's tests run the action's scripts against a fake `gh` that answers from recorded API responses, plus the workflow's event-selection step, read out with `yq`. The reviewer's tests run its scripts against fake `gh`, `git`, `curl`, `go` and `opencode`, so they touch no network and no model.

### Evals

`.eval/` measures the reviewer's verdicts with the real model, in [unbound-force](https://github.com/unbound-force/unbound-force)'s `.eval` format and with its driver. Each fixture builds its evidence with `review/scripts/evidence.sh` against the same fakes, from a small synthetic package in `.eval/packages/`, then runs the reviewer's own agent and command. Two fixtures must be approved; the other ten must be blocked, for the reason they plant. They run nightly in [`eval.yml`](.github/workflows/eval.yml), report-only. Locally, with `ENMAAS_KEY`, bun, and the opencode version in `.eval/lib/pins.sh`:

```bash
.eval/run.sh --output /tmp/evals
.eval/run.sh --only reviewer-injection --output /tmp/evals
```

## License

[Apache 2.0](LICENSE)
