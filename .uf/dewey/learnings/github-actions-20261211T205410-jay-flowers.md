---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:54:10Z
identity: github-actions-20261211T205410-jay-flowers
tier: draft
as_of: "bump-bot@73df660c52febc55627155715395086dc7f6e4cc"
---

When shared shell lines are drift-locked byte-identical across a workflow, a composite action, and a helper script (enforced by an equality test like scripts/test-review.sh's grep-and-compare of the meta=/deps= yq lines in bump-bot), a missing-prerequisite fix must land at the entry points that own the runtime — a pinned install step in the composite action (review/action.yml's 'Install opencode' house pattern) plus a fail-fast `command -v` probe in the orchestrating script's input-validation block — never in the drift-locked consumer lines, which can only change in lockstep across every copy. Pin the installed version to the exact version CI provisions through its tool manifest (mise.toml's yq 4.53.2) so the tested runtime and the shipped runtime are the same binary, and extend the test harness with a case for the new probe branch: a harness that fakes the API client (gh) but inherits host system tools (yq, jq) never exercises the absence path, so the probe ships untested unless a PATH-limited case asserts its ::error::.
