# Proposal: Re-mirror the eval key helper with a tool probe

## Why

`.eval/lib/key-from-opencode-config.sh` is a byte-identical mirror of
unbound-force/unbound-force's helper, last synced at `2fa2489f`
(`eval-key-helper-sync`). Review of PR #196 filed two follow-ups against
that copy, both to be fixed upstream first, then mirrored:

- #203: the `command -v` preflight proves a tool is on PATH, not that it
  runs. A corrupt or wrong-architecture bun or jq passed it, then failed
  inside the stderr-suppressed parse steps, and the run blamed
  `OPENCODE_CONFIG_CONTENT` again.
- #199: the message "is not installed" describes installation, but the
  check only looked up PATH.

Both are fixed in unbound-force/unbound-force#1712, merged as
`c766838edb1e47ca629043b07685a62a75b5adb6`.

## What Changes

- `.eval/lib/key-from-opencode-config.sh`: byte-identical to
  `unbound-force/unbound-force@c766838`. After `command -v`, it runs
  `"$tool" --version` and names a tool that fails it ("is on PATH but
  doesn't run"). A tool it can't find is reported as "is not on PATH".
- `scripts/test-review.sh`: the missing-tool checks expect "is not on
  PATH", and new checks put a stub that exits 1 on PATH in place of bun,
  then jq, and expect the tool to be named and the key not printed.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: the key extraction requirement now covers a tool that is on
  PATH but can't run.

### Removed Capabilities

None.

## Impact

The nightly eval reads the same key from the same secret. Only the error
messages for a missing or broken tool change.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: the re-mirror fixes the two follow-ups the review of
PR #196 filed (#199, #203) the way the mirror rule prescribes: fixed
upstream in unbound-force/unbound-force#1712, mirrored back byte for byte.

### 2. Composability First

**Assessment**: PASS: the helper stays one standalone script, copied
verbatim from its canonical upstream copy.

### 3. Observable Quality

**Assessment**: PASS: the failure mode of #203 (a broken tool misreported
as a bad secret) is covered by regression checks in
`scripts/test-review.sh` for bun and jq; all four tool checks fail on the
`2fa2489f` copy this re-mirror replaces.

### 4. Testability

**Assessment**: PASS: the regression checks run in the repo's existing
review test script.

### 5. Security by Default

**Assessment**: PASS: the probe runs `--version`, which reads no config,
before the first stderr-suppressed parse step, so it can't print the key;
errors name the tool and never print anything from the config.

Gatekeeping Integrity: no gate changes; the re-mirror only sharpens the
helper's error messages.

### Development Workflow: Cross-Repo Documentation

Purely internal: a CI helper's error messages and this record change; no
user-facing behavior changes, so the website-tracker requirement does not
apply (the exemption for CI-only changes).
