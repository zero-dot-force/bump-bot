---
tag: merge-gate-security
author: jay-flowers
category: pattern
created_at: 2026-12-14T15:25:05Z
identity: merge-gate-security-20261214T152505-jay-flowers
tier: draft
as_of: "bump-bot@50f0451c5b099c14c66134f9874d6edfaae71c15"
---

The merge-gate's log-injection defense (MG-FR-007) layers three controls, all visible in repo.sh's read_api: (1) capture gh's stderr inside the command substitution (`out=$(gh api ... 2>&1)`) so API error text never reaches the Actions log raw; (2) strip control characters with the oneline idiom (`printf '%s' \"$1\" | tr '\\000-\\037\\177' ' '`) before logging; (3) open every ::error:: line with static gate text ("couldn't read X for Y: ") so no API-derived value can start a workflow command even if a sanitizer regresses. The test harness enforces this for real: a fixture line `#FAIL boom\\n::error::injected` is replayed through `printf '%b\\n'`, and %b turns the literal \\n into a genuine newline in the stub's stderr — so the test feeds the script actual multi-line hostile error output and greps that no log line starts with the injected marker.
