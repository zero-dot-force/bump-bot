# Design: The reviewer, in shadow mode

## Context

The merge gate (`merge-gate.yml`) is built and runs on bump-bot itself, waiting on a reviewer's approval. The reviewer is the only part of the system that judges a package; everything around it is deterministic. Its inputs are untrusted: release notes, PR bodies and package contents are written by whoever published the package.

## Goals / Non-Goals

### Goals
- Review GitHub Actions and Go module updates from the published package, with provenance checks.
- Keep the model away from tools and credentials, so a hostile package can at worst sway the verdict, which shadow mode doesn't act on.
- Reuse what the org already runs: gaze's tool-free opencode run (`internal/aireport/adapter_opencode.go`), `OPENCODE_CONFIG_CONTENT`, the Divisor verdict schema, an internal consumer's rules for checking opencode output.

### Non-Goals
- Live mode (APPROVE / REQUEST_CHANGES). It comes after shadow verdicts are measured, in its own change.
- Other ecosystems (npm, pip, Docker). They're skipped with a reason.
- A caller. unbound-force/dependency-ops gets one in its own PR.
- Eval fixtures. They follow in uf's `.eval` format, in their own change.

## Decisions

- **Composite action of shell scripts**, like the merge gate and council-review-action. Each script is one step (select, evidence, verdict, post) and testable alone.
- **Evidence before the model.** Gathering is deterministic and budgeted (360 KB total), so a model's context limit (262K on EnMaaS) and its judgment are the only variables. The facts and the PR diff come first, so a cut drops package detail, never the facts.
- **The evidence enters through the command template** (`` !`cat evidence.md` ``). Probes on opencode 1.19.0 showed `@file` isn't expanded under `opencode run --command` (the model got nothing and exit was 0), and that `` !`...` `` text inside the evidence isn't executed.
- **No tools, no tokens.** The agent's permission is `"*": deny`, the run dir holds nothing else, and `env -u` strips GitHub and Actions tokens. opencode-auto-question isn't needed: no tool means no question tool.
- **Exit 0 isn't trusted** (from that internal consumer's rules): an error event, any tool use or no text fails the run.
- **Same metadata parsing as the gate**, kept identical by a test, so the gate and the reviewer never disagree about what an update is.
- **Shadow posts COMMENT reviews.** The gate counts only approvals, so a shadow review can't merge or block anything.

## Risks / Trade-offs

- **Prompt injection can sway a verdict.** Mitigated by fencing, an instruction to treat evidence as data, and the findings categories; accepted in shadow mode because nothing acts on the verdict. Live mode must not ship before evals cover injection.
- **Budgets can hide a change.** Every cut is marked, and the prompt requires CHANGES_REQUESTED when evidence is too thin to judge.
- **Bulky files get line counts only.** A malicious change in `dist/` isn't read; the source diff is. Accepted for now; the red team's fixtures will test it.

## Coverage strategy

- `scripts/test-review.sh` runs every script against fakes (`gh`, `git`, `curl`, `go`, `opencode`): selection, evidence (provenance pass/fail/peeled/missing, budgets, fences, unsupported ecosystems, Go modules, file changes, ordering, parity with the gate), verdict checking (accept, retry, every refusal reason, tool use, error, empty, model-name validation) and posting. CI runs it with shellcheck and actionlint.
- New tests were checked by breaking the code they cover and seeing them fail.
- A real run on bump-bot's merged Dependabot PR (zero-dot-force/bump-bot#2) with the org's model, posting nothing.
- Model quality is measured by the eval fixtures, not by these tests.
