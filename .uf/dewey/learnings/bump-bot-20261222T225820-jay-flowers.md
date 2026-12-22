---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:58:20Z
identity: bump-bot-20261222T225820-jay-flowers
tier: draft
as_of: "bump-bot@6611e2302f6c1de99f0018f62d2f6827cbee7144"
---

bump-bot's comment-plus-grep drift-guard pattern (the metadata-lines precedent, now also the live-mode review-state set): when two scripts must keep an expression identical — review/scripts/select.sh's live `counts` state set and gate/scripts/facts.sh condition 4's review-state filter — place a cross-reference comment at BOTH sites naming the sibling file and the test that checks identity, and enforce it with a test that greps the expression from both files and compares the extracted text (test-review.sh: `grep -o '.state | IN([^)]*)'` over both scripts). The comments state the coupling so a future editor learns of it before the edit; the grep test makes the invariant fail-closed. Line-greps guard exactly the lines they cover, so the comment must sit directly above the guarded line, and the guarded expression must remain the only match of its pattern in each file.
