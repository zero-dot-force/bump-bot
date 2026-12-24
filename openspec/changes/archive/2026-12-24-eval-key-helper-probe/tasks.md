# Tasks: Re-mirror the eval key helper with a tool probe

## 1. Mirror

- [x] 1.1 Copy `.eval/lib/key-from-opencode-config.sh` byte for byte from
  `unbound-force/unbound-force@c766838` (unbound-force/unbound-force#1712).
- [x] 1.2 Update `scripts/test-review.sh`: a missing bun or jq yields "is
  not on PATH", a bun or jq that exits 1 yields "is on PATH but doesn't
  run", and neither prints the key; all four fail on the `2fa2489f` copy.
