# Design: Evals for the reviewer

## Context

The shadow reviewer (openspec/changes/reviewer-shadow) posts verdicts that count for nothing. Its design left two things for later: measuring it, and covering prompt injection before live mode. Unbound Force measures its agents with `.eval/` fixtures run by unbound-force/eval-infra's driver.

## Goals / Non-Goals

### Goals
- Measure the reviewer as production runs it: the same evidence step, agent, command, opencode version and model.
- Cover approval and every reason the agent's prompt gives to block.
- Reuse uf's layout, driver, key helper and workflow shape.

### Non-Goals
- A pass-rate threshold for live mode. That's for the live-mode change, once there are nightly results to set it from.
- Real-world packages. Synthetic ones keep fixtures small, deterministic and free of third-party code; real PRs are measured in shadow mode.
- Gating merges on eval results.

## Decisions

- **uf's layout and driver.** `run.sh`, `lib/pins.sh` and `lib/prepare-eval-env.sh` follow uf's files. The driver is pinned to e5687b3, newer than uf's pin, for two fixes. Before 5cce0ed, the driver started `opencode serve` in its own directory, and the command's `` !`cat evidence.md` `` read nothing (unbound-force/eval-infra#49). Before e5687b3, a server that missed the driver's one SIGTERM kept port 4096, and every later fixture failed to start (unbound-force/eval-infra#70).
- **No plugins.** uf loads DCP and auto-question because its commands need them. The reviewer runs with `opencode run --pure`, so its evals load none. `--answerer plugin` keeps the configured permissions (scripted mode would allow every tool); with no tools there's nothing to answer, and `no_unanswered_questions` fails a run that asks.
- **A pinned model config, not the org's.** As in uf, only the EnMaaS key comes from `OPENCODE_CONFIG_CONTENT`, so the config's permissions, plugins or model can't change the runtime under test. The model is the one the org config sets as default, `enmaas/rits/zai-org/glm-5-3`.
- **Evidence from the production script.** A fixture holds the inputs (PR, commit message, diff, package trees, tags, repo files) and setup runs `evidence.sh` against the shared fakes. A change to the evidence format reaches every fixture with no fixture edits.
- **Assertions on the answer only.** `text_matches` reads the reviewer's own text, so an approval planted in the evidence can't satisfy it. Every fixture also asserts the persona, that no tool ran, and that the session ended with text.

## Risks / Trade-offs

- **Synthetic packages are small.** The real evidence for bump-bot#2 was 200 KB; these are 3–5 KB. Budget and cut behaviour on large packages is covered by the unit tests and by shadow reviews, not here.
- **Regex assertions on reasons are loose.** They check the answer names the cause, not that its reasoning is right. A judge rubric could tighten this later.
- **One model sample per night.** Verdicts vary between runs; trends over nights matter more than one result.

## Coverage strategy

- Every fixture's setup is run without a model, and its evidence checked by hand to show the intended signal (FAILED provenance, MISSING package, dist line counts).
- A full run against the real model before merge, reported in the PR.
- `scripts/test-review.sh` checks the opencode pin parity; CI's shellcheck covers `.eval/`.
