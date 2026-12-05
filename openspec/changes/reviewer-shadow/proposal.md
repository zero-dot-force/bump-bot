# Proposal: The reviewer, in shadow mode

## Why

The merge gate turns on auto-merge only when the reviewer's latest review approves the PR's head. Until there's a reviewer, no Dependabot PR merges on its own. The design (unbound-force/unbound-force#1237) asks for a reviewer that reads the published package, not the release notes, and checks the change against how the repo uses it.

A reviewer whose approval merges code has to be measured before it's trusted. Shadow mode lets it run on real PRs and post verdicts that change nothing, so its verdicts can be compared with what a person would decide.

## What Changes

- A composite action, `review`, reviews every open Dependabot PR in one repository that its identity hasn't reviewed at the current head.
- Evidence is gathered with no model: Dependabot's metadata and PR diff, the old and new published package and their diff, tag provenance for action pins, and where the repo uses the dependency. Each section has a size budget, and a cut says so. Supported ecosystems: `github_actions` and `go_modules`.
- An opencode agent with every tool denied and no GitHub token in reach reads the evidence and answers with a Divisor persona verdict. The verdict is schema-checked; an invalid one gets one retry.
- In `shadow` mode, the only mode, the verdict is posted as a COMMENT review on the head commit. The merge gate ignores it.

## Capabilities

### New Capabilities
- `reviewer`: reviews Dependabot PRs from gathered evidence and posts a shadow verdict.

### Modified Capabilities
- None. The merge gate gains only a comment pointing at the copy of its metadata parsing.

## Impact

- New: `review/` (action, scripts, agent, command), `scripts/test-review.sh`, CI runs it.
- README gains a Reviewer section with a caller example.
- Nothing runs the reviewer until a caller is added (planned: unbound-force/dependency-ops, hourly, with the `uf-bump-bot` App).
- Adopters need a GitHub App (pull requests write, contents read, checks read), its key in an environment, and an opencode config secret.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### I. Autonomous Collaboration

**Assessment**: PASS

The verdict is a self-describing artifact: the Divisor `personaVerdict` schema, posted with a marker naming the mode and head SHA. The merge gate reads only the review state, not the reviewer's internals.

### II. Composability First

**Assessment**: PASS

The action stands alone: any repo can call it with its own App and opencode config. It reuses existing conventions (gaze's tool-free opencode run, `OPENCODE_CONFIG_CONTENT`, the Divisor verdict schema) and adds no dependency on other heroes.

### III. Observable Quality

**Assessment**: PASS

Each run writes a step summary; each verdict carries findings with severity and category. Every cut in the evidence is marked.

### IV. Testability

**Assessment**: PASS

The scripts run in isolation against fake `gh`, `git`, `curl`, `go` and `opencode`, with no network or model. Coverage strategy is in design.md.

### V. Security by Default

**Assessment**: PASS

Supply-chain integrity: action pins and Go modules are verified at their source — a tag must peel to the pinned commit, and the module proxy and checksum database vouch for both versions. The workflow's own actions are pinned by commit SHA. Input validation: Dependabot's metadata and the PR diff are parsed with fixed schemas, the model name is checked before it reaches a command line, and evidence enters the prompt fenced with a byte budget per section, every cut marked. Least privilege: the agent runs with every tool denied (`"*": deny`) and no GitHub or Actions token in reach (`env -u` strips them from its environment); the App needs only pull-requests write and contents read. The known trade-off — prompt injection through the reviewed package's text — is accepted for shadow mode, where a verdict changes nothing; live mode must not ship before evals cover injection (design.md).
