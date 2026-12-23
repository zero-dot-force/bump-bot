# Tasks: Re-mirror the eval key helper

## 1. Mirror

- [x] 1.1 Copy `.eval/lib/key-from-opencode-config.sh` byte for byte from
  `unbound-force/unbound-force@2fa2489f` (unbound-force/unbound-force#1709).
- [x] 1.2 Test in `scripts/test-review.sh` that a missing bun and a missing
  jq are each named and the key isn't printed; both fail on the `e967182`
  copy.
