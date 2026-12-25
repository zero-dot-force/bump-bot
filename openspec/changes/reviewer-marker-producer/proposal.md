# Proposal: Name each verdict's producer in the review's marker

## Why

The review's marker (`<!-- bump-bot-reviewer mode=... head=... -->`)
names the mode and head commit but not what produced the verdict.
Shadow and live verdicts are measured over time. Once the agent or
command prompt changes, a verdict can't be traced to the prompt that
gave it, and one from the model can't be told from one the reviewer
gave without asking it (#14).

## What Changes

- `review/scripts/verdict.sh`: writes `$WORK/producer`. It holds
  `prompt=none` for a refusal; otherwise `prompt=` with the first 12
  characters of `git hash-object` over the agent and command that ran,
  and `model=` with `MODEL` when it is set.
- `review/scripts/post.sh`: puts the producer in the marker, after the
  head.
- `scripts/test-review.sh`: tests for each.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: RV-FR-018 is added, for the marker's producer fields.

### Removed Capabilities

None.

## Impact

Reviews posted from this change on carry two more marker fields. No
script reads the marker, so nothing else changes. Reviews posted before
it have no producer fields.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: fixes a review finding in the repo that owns the
reviewer.

### 2. Composability First

**Assessment**: PASS: verdict.sh records what it ran in one file, and
post.sh reads it, as with the verdict itself.

### 3. Observable Quality

**Assessment**: PASS: each posted verdict can be traced to the prompt
and model that produced it.

### 4. Testability

**Assessment**: PASS: `scripts/test-review.sh` checks the producer
for a model run, with and without a model set, for a refusal, and in
the posted marker; each fails with its fix undone.

### 5. Security by Default

**Assessment**: PASS: the marker holds only a hex hash and `MODEL`,
which verdict.sh already restricts to `[A-Za-z0-9._/:-]`, so it can't
hold the `>` that would close the comment.

### Development Workflow: Cross-Repo Documentation

Purely internal: an HTML comment in the posted review, read by
measurement, not by adopters, so the website-tracker requirement does
not apply.
