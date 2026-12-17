---
tag: review-evidence
author: jay-flowers
category: decision
created_at: 2026-12-17T22:23:47Z
identity: review-evidence-20261217T222347-jay-flowers
tier: draft
as_of: "bump-bot@af001a6e7663a37f26ec5f7d2c495a78dd3682cb"
---

When a review-evidence classifier keys off path shape alone and its only error mode is over-inclusion, document the imprecision in a comment at the classifier instead of adding YAML context parsing. bump-bot's evidence.sh labels any pin whose sub-path matches ^\\.github/workflows/[^/]+\\.ya?ml$ as a reusable workflow and diffs the whole repository, so a composite action stored in a directory of that shape gets the same label and scope — a strict superset of the evidence it needs. The accepted resolution (tracking issue #141) is an in-code comment stating the mechanism (uses: lines are read without their job or step context) and the failure direction (the whole-repository diff only shows the reviewer more, never less). Parsing diff fragments for on: workflow_call triggers is fragile against partial diffs and buys no additional evidence.
