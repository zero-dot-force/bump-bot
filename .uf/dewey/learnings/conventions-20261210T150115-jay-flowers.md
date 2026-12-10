---
tag: conventions
author: jay-flowers
category: pattern
created_at: 2026-12-10T15:01:15Z
identity: conventions-20261210T150115-jay-flowers
tier: draft
as_of: "bump-bot@b0917fd822ce732d51f88c892cef1c9a028afc49"
---

When a change mirrors constants or logic from a component that cannot source shared code — e.g. a checkout-less GitHub Actions workflow job that must stay self-contained — guard the duplication mechanically: a keep-identical comment at both sites plus a drift test that greps each file and asserts the copies match. bump-bot's precedent: merge-gate.yml's metadata-parsing lines mirror review/scripts/evidence.sh, marked "keep them identical (scripts/test-review.sh checks)" and enforced by a test that extracts the lines from the workflow. Design-doc prose naming the counterpart does not survive refactors; the comment-plus-test does. Without it, sides drift silently and the invariant only fails at runtime.
