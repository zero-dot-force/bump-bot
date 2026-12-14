---
tag: security-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-14T19:38:20Z
identity: security-documentation-20261214T193820-jay-flowers
tier: draft
as_of: "bump-bot@8dfcdae522f9ef616f1e6020b8e935410479831b"
---

A risk register's containment claims must state the enforcing gate's per-tier values, not a single headline number. bump-bot's reviewer-approval-counts design.md claimed a wrong live approval would still meet "the merge gate's 14-day cooldown", but the gate's cooldown is tiered (merge-gate.yml default: patch=3 minor=7 major=14 github_actions=14; facts.sh takes the longer of update-type and ecosystem), so the true catch window for a Go patch is 3 days — the claim overstated the backstop for every tier below major. The fix (issue #62, PR #125) scoped the claim: 14 days for github_actions, otherwise 3/7/14 by update type, with the concrete consequence spelled out ("a wrong approval of a Go patch has 3 days to be caught"). When documenting a security backstop, derive the claim from the enforcing config and state the minimum window — the minimum is the risk the reader is being asked to accept.
