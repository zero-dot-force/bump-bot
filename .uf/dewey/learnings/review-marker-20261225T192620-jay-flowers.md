---
tag: review-marker
author: jay-flowers
category: gotcha
created_at: 2026-12-25T19:26:20Z
identity: review-marker-20261225T192620-jay-flowers
tier: draft
as_of: "bump-bot@1652b05720c261de3a47c5db11a6facf3988ab28"
---

bump-bot's $WORK/producer contract is enforced in two scripts with no single owner: verdict.sh writes the file (the refusal path writes prompt=none and exits before any model runs; the model path writes prompt=<first 12 chars of git hash-object over agent file + NUL + command file>${MODEL:+ model=$MODEL} after pre-validating MODEL against ^[A-Za-z0-9._/:-]+$), and post.sh validates the first line with a regex that must accept exactly those shapes before it enters the review marker (PR #243, issue #236). The two character classes are deliberately identical. Any future change to the producer's shape or the MODEL charset in verdict.sh must update post.sh's regex in the same change or well-formed producers start failing the shape check and post.sh posts nothing (fail-closed), and the drift is invisible to CI: the post tests seed $WORK/producer directly and the review-loop test stubs evidence.sh so verdict.sh's producer-writing path never runs under test.
