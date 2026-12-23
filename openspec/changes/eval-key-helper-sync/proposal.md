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

### Modified Capabilities

- `reviewer`: the key extraction requirement now covers a missing tool.

## Impact

The nightly eval reads the same key from the same secret. Only the error
messages for a missing tool or a misshapen config change.
