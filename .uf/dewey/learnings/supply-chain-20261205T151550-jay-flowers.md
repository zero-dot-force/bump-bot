---
tag: supply-chain
author: jay-flowers
category: gotcha
created_at: 2026-12-05T15:15:50Z
identity: supply-chain-20261205T151550-jay-flowers
tier: draft
as_of: "bump-bot@b69429ba4069c67e9873d1969f14fc32119b8fe7"
---

Line-based file inventories of untrusted trees (find -exec cksum parsed line-by-line, or find | while read loops) silently lose files whose names contain embedded newlines — legal in git repositories and preserved through tarball extraction. In bump-bot's reviewer evidence script, such a file appears in neither the source diff nor the line-count list, letting a malicious package publisher hide changed files from the model. Inventory untrusted trees with NUL-delimited paths (find -print0, read -r -d '') or explicitly detect and report control characters in file names as an evidence gap.
