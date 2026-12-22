# Proposal: Scrub the eval key from the results (retroactive hotfix record)

## Why

The nightly eval runs with the EnMaaS provider key in its environment, and
`::add-mask::` masks only the live job log: the run log and the results are
`tee`d into `$EVAL_OUT` and uploaded as a 30-day artifact, so a component
that printed the key — the eval driver, opencode, a provider client's crash
dump — would persist it there (#32). No first-party script prints it; the
mask held only because nothing had broken it yet.

The repair shipped on this branch as a hotfix (PR #172, fixes #32). The
review of PR #172 flagged that the branch carries no `openspec/changes/`
record for a change that handles a provider key in CI, and offered a
retroactive record as the resolution — the same remedy the review of PR #41
accepted for the JSONC key repair (`eval-jsonc-key`). This change is that
record: it documents work already on the branch, changes no source code of
its own, and sinks the decisions the hotfix made — which today live only in
the PR description and the review thread — into the repo's decision record.

## What Changes

PR #172 (branch `fix/eval-scrub-key`) already carries the repair this change
records:

- `.eval/lib/scrub-key.sh`: replaces every copy of `$ENMAAS_KEY` in the
  files under a directory with `***`, then fails if any copy is left. The
  key is read from the environment, never from argv, and is never printed.
  It is matched as a literal string, so regex and shell metacharacters in
  the key cannot turn the scrub into an arbitrary rewrite.
- `.github/workflows/eval.yml`: a new `Scrub the key from the results` step
  (`id: scrub`, `if: always()`) re-derives the key from the org secret with
  the JSONC helper, masks it, and scrubs `$EVAL_OUT` however the run ended.
  The `Upload results` step now runs only when
  `steps.scrub.outcome == 'success'` — a failed or skipped scrub uploads
  nothing.
- `scripts/test-review.sh`: two regression checks — a metacharacter-laden
  key is scrubbed from every result file without the key reaching the
  test's own output, and the upload step waits on the scrub.

This change adds the record itself: `openspec/changes/eval-scrub-key/`
(proposal, design, tasks, and a capability delta under `specs/reviewer/`).

## Capabilities

### New Capabilities

None. The reviewer's behaviour and the evals' assertions don't change.

### Modified Capabilities

- `reviewer`: the evals' results hygiene is extended — the nightly now
  scrubs the provider key from everything it uploads and withholds the
  artifact when the scrub fails. The recorded decisions of the eval
  requirements are amended as described under Impact.

## Impact

Touches nothing executable — four new documentation files under
`openspec/changes/eval-scrub-key/`.

It amends decisions the `reviewer` capability's eval requirements recorded:

- **The artifact is not masked, and now is not unmasked either.** The
  evals' requirements already said the evals never run on pull requests
  and never gate a merge; this record adds the other half of the hygiene
  contract: what the nightly uploads carries no copy of the key, whatever
  the run's outcome.
- **Upload is now fail-closed.** Before, `Upload results` ran under
  `if: always()` unconditionally; now it also requires
  `steps.scrub.outcome == 'success'`, so a withheld artifact replaces a
  possibly key-bearing one.

The nightly remains driven by the zero-dot-force org secret
`OPENCODE_CONFIG_CONTENT`, taking only its EnMaaS key.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS — the repair fixes the leak the nightly's own review
flagged (#32) with the same shape of control the repo already runs
(env-only secrets, fail-closed gates); this change only records it.

### 2. Composability First

**Assessment**: PASS — the scrub is a standalone lib script the workflow
invokes; the upload gate is one step-level condition; no component
rewrites another's contract.

### 3. Observable Quality

**Assessment**: PASS — the failure mode of #32 (raw key bytes persisted in
the artifact) is covered by regression checks: the scrub removes every
copy, and the upload waits on it (`scripts/test-review.sh`).

### 4. Testability

**Assessment**: PASS — both regression checks run in the repo's existing
review test script; CI runs 51183336444 (`test`) and 51183336554
(`Name guard`) are green on the head this record documents.

### 5. Security by Default

**Assessment**: PASS — the upload gate fails closed (upload nothing when
any copy remains); the key is read from the environment, never argv,
never printed, and re-derived inside the scrub step so it never crosses a
step boundary; matching is literal, so a hostile key cannot steer the
rewrite.

Gatekeeping Integrity: the gate added here only strengthens — it withholds
an artifact rather than relaxing any check; the change carries validation
evidence (the two regression checks plus the green CI runs above).
