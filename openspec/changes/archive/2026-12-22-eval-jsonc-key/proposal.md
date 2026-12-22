# Proposal: Evals read the JSONC org secret (retroactive hotfix record)

## Why

The nightly eval has been broken since its first run (48540138832): it died with
`OPENCODE_CONFIG_CONTENT is not an opencode JSON config`. The zero-dot-force org
secret is written the way opencode accepts it — JSONC, with comments and
trailing commas. `jq`, which the key helper used to extract the EnMaaS key,
only reads strict JSON. The nightly never produced a report.

The repair shipped on this branch as a hotfix: it mirrors the fix
unbound-force/unbound-force had already made to its own copy of the helper
(at `e967182`) after bump-bot copied it (`reviewer-evals/proposal.md`). The
review of PR #41 flagged that the branch carries no `openspec/changes/`
record for a secret-handling CI change, and offered this retroactive record
as the resolution. This change is that record: it documents work already on
the branch, changes no source code of its own, and sinks the decisions the
hotfix made — which today live only in the PR description and commit message —
into the repo's decision record.

## What Changes

PR #41 (branch `opsx/eval-jsonc-key`) already carries the repair this change
records:

- `.eval/lib/key-from-opencode-config.sh`: byte-identical mirror of
  `unbound-force/unbound-force@e967182` — converts the org secret from JSONC
  to JSON via `Bun.JSONC` before any `jq` read; parse errors go to
  `/dev/null` because bun quotes the offending text, which could hold the key.
- `mise.toml`: pins `bun = "1.4.4"`, alongside the manifest's existing
  exact pins (actionlint, shellcheck, yq).
- `.github/workflows/eval.yml`: sources bun from mise (the SHA-pinned
  `jdx/mise-action`), removing the `oven-sh/setup-bun@0c5077e` step from the
  job that holds the org secret.
- `scripts/test-review.sh`: two regression checks — the helper reads a JSONC
  config; the helper rejects a broken config without printing it.

This change adds the record itself: `openspec/changes/eval-jsonc-key/`
(proposal, design, tasks, and a capability delta under `specs/reviewer/`).

## Capabilities

### New Capabilities

None. The reviewer's behaviour and the evals' assertions don't change.

### Modified Capabilities

- `reviewer-evals`: the nightly's key extraction now accepts the org secret
  as written (JSONC), normalizing it through the same kind of conversion
  opencode performs. The recorded decisions of `reviewer-evals` are amended
  as described under Impact.

## Impact

Touches nothing executable — four new documentation files under
`openspec/changes/eval-jsonc-key/`.

It amends decisions `reviewer-evals` recorded:

- **Helper provenance.** `reviewer-evals/proposal.md` says
  `lib/key-from-opencode-config.sh` was "copied from uf" without a commit pin.
  This record pins the mirror: byte-identical to
  `unbound-force/unbound-force@e967182`.
- **The pinned model config, not the org's.** The key-only contract — only the
  EnMaaS key comes from `OPENCODE_CONFIG_CONTENT` — now passes through a JSONC
  normalization stage before any `jq` read; the raw secret is still never
  echoed and never handed to `jq`.
- **Bun provisioning.** The eval job now gets bun from mise behind the
  SHA-pinned `jdx/mise-action` (as the CI job already did at `ci.yml:20`),
  instead of `oven-sh/setup-bun@0c5077e`.

The nightly run remains driven by the zero-dot-force org secret
`OPENCODE_CONFIG_CONTENT`, taking only its EnMaaS key.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS — the repair mirrors the fix the upstream project
already made and shipped (`unbound-force/unbound-force@e967182`); this change
only records it, keeping the two repos' helpers identical.

### 2. Composability First

**Assessment**: PASS — the JSONC conversion is one stage in front of the
existing `jq` extraction; no component rewrites another's contract.

### 3. Observable Quality

**Assessment**: PASS — the failure mode of first run 48540138832 is now
covered by regression checks: the helper accepts JSONC, and rejects broken
config without printing it (`scripts/test-review.sh`).

### 4. Testability

**Assessment**: PASS — both regression checks run in the repo's existing
review test script; CI run 48542072378 is green on the head this record
documents.

### 5. Security by Default

**Assessment**: PASS — parse-stderr is discarded because bun quotes the
offending text, which could hold the key; every `jq` pass runs against the
converted `$config`, never the raw secret; the eval job holds one fewer
third-party action.

Gatekeeping Integrity: the pin move keeps the version unchanged (both jobs
already ran bun 1.4.4), moves the pin to the manifest's existing exact-pin
style behind the SHA-pinned `jdx/mise-action`, records the rollback path
(the previous SHA-pinned `setup-bun` step), and carries validation evidence
(the two regression checks plus green CI run 48542072378).
