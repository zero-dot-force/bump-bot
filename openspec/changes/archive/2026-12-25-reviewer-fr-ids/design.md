# Design: Give the reviewer's requirements FR identifiers

## Context

The merge-gate capability got MG-FR identifiers when `gate-app-token`
added its requirements. The reviewer's requirements came in over
twelve archived changes, and none was numbered. #16 asked
for numbers after `reviewer-shadow`; #192 asked again after
`eval-scrub-key` copied the bare shape.

## Goals / Non-Goals

### Goals

- A stable identifier for every reviewer requirement.
- A numbering header for later reviewer deltas to follow.

### Non-Goals

- Rewording, splitting or reordering requirements.
- Rewrapping the spec's long lines; #214 settles the wrap width.

## Decisions

**Prefix `RV-FR`.** MP-002 asks for capability-prefixed identifiers in
OpenSpec deltas, and merge-gate uses `MG-FR`. `RV` keeps the two the
same width.

**Number in spec order.** The living spec's order is the order the
requirements were archived, which is as close to history as any. An
identifier says nothing beyond itself, so no other order helps.

**Inline, as merge-gate does.** Each requirement's first sentence
opens with its identifier (`RV-FR-001. Where ...`), matching
`openspec/specs/merge-gate/spec.md`.

**One MODIFIED block per requirement.** OpenSpec has no rename-only
delta, and MP-013 requires a Previously paragraph on each MODIFIED
requirement. Each block copies its requirement's text and scenarios
unchanged.

## Risks / Trade-offs

**A large delta for a small change.** Seventeen MODIFIED blocks are
long to read. Each differs from the living spec only by its identifier
and Previously paragraph, so a diff against the living spec shows
nothing else.

## Coverage strategy

`openspec validate --all --strict`. The delta was generated from the
living spec by a script. Archiving it in a scratch copy, then taking
the 17 Previously paragraphs out of the living spec as earlier archives
did, changes exactly 17 lines: each requirement's first, which gains
its identifier. That spec passes `--strict`; with the Previously
paragraphs still in, four requirements go over openspec's
500-character limit, so they have to come out when this is archived.
