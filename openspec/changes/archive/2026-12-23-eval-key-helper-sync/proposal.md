# Proposal: Re-mirror the eval key helper

## Why

`.eval/lib/key-from-opencode-config.sh` is a byte-identical mirror of
unbound-force/unbound-force's helper, last synced at `e967182`
(`eval-jsonc-key`). Review of PR #41 filed two defects against it, and both
were to be fixed upstream first, then mirrored:

- #44: the parse steps discard stderr so bun can't quote the key into the
  logs, which also hid "command not found". A missing bun or jq was
  reported as a bad `OPENCODE_CONFIG_CONTENT`.
- #43: the header cited `design.md D3, EV-FR-007`, which resolve only in
  unbound-force, and nothing in the file said where it came from.

Both are fixed upstream in unbound-force/unbound-force#1709, merged as
`2fa2489fde0eab83cd5840fa60b0ca344a6baf55`.

## What Changes

- `.eval/lib/key-from-opencode-config.sh`: byte-identical to
  `unbound-force/unbound-force@2fa2489f`. It checks for bun and jq before
  parsing and names a missing one; says "parses, but is not shaped like an
  opencode config" when jq can't read a parsed config; names the repo and
  change behind D3 and EV-FR-007; and names unbound-force as the canonical
  copy, to be changed there first.
- `scripts/test-review.sh`: a missing bun and a missing jq are each named,
  and the key isn't printed.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: the key extraction requirement now covers a missing tool.

## Impact

The nightly eval reads the same key from the same secret. Only the error
messages for a missing tool or a misshapen config change.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS — the re-mirror fixes the two defects the review of
PR #41 filed (#43, #44) the way that review prescribed: fixed upstream in
unbound-force/unbound-force#1709, mirrored back byte for byte. This
change records it.

### 2. Composability First

**Assessment**: PASS — the helper stays a single standalone script,
re-used verbatim from its canonical upstream copy; no component rewrites
another's contract, and the mirror rule keeps the two repos from forking.

### 3. Observable Quality

**Assessment**: PASS — the failure mode of #44 (a missing tool misreported
as a bad secret) is covered by regression checks in
`scripts/test-review.sh`: a missing bun and a missing jq are each named,
the key is never printed, and both fail on the `e967182` copy this
re-mirror replaces.

### 4. Testability

**Assessment**: PASS — the regression checks run in the repo's existing
review test script; the `test` and `Name guard` CI checks are green on
the head this record documents, `6dfb7f8` (runs 51414625289 and
51414624881).

### 5. Security by Default

**Assessment**: PASS — the tool preflight runs before the first
stderr-suppressed parse step, so the suppression that keeps the key out
of the logs no longer hides a missing tool; errors name the problem and
never print anything from the config.

Gatekeeping Integrity: no gate changes — the re-mirror only sharpens the
helper's error messages; the change carries validation evidence (the two
missing-tool regression checks plus the green CI runs above).

### Development Workflow: Cross-Repo Documentation

Purely internal: the re-mirror changes a CI helper's error messages and
adds this change record; no user-facing behavior, CLI, or workflow
changes, so the constitution's website-tracker requirement does not
apply (the exemption for CI-only changes).
