---
tag: preflight-checks
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:44:33Z
identity: preflight-checks-20261223T204433-jay-flowers
tier: draft
as_of: "bump-bot@5e001cea323a3bde6297b7e4ab3a464a7e20a5fd"
---

A `command -v` preflight proves only PATH lookup, never executability. Where later pipeline steps suppress a tool's stderr (e.g. so parse errors cannot quote a secret into logs), a binary that exists but cannot start — wrong architecture, missing loader, corrupt — fails inside the suppressed step and the run blames the data. For a secret-derived value, that misdiagnosis sends operators to rotate a healthy secret instead of fixing the tool. Probe executability before the first suppressed step: run `"$tool" --version >/dev/null 2>&1` and name the tool on failure. `--version` takes no input and its output is discarded, so the probe cannot echo the data it protects; the accepted residual is a tool that passes `--version` yet fails on the real step. Evidence: bump-bot eval-key-helper-probe (unbound-force/unbound-force#1712, mirrored at c766838), fixing issue #203 where a broken bun/jq was reported as a bad OPENCODE_CONFIG_CONTENT because the parse steps' 2>/dev/null hid the exec failure.
