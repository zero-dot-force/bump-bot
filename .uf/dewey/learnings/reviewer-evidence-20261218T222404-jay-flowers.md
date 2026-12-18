---
tag: reviewer-evidence
author: jay-flowers
category: gotcha
created_at: 2026-12-18T22:24:04Z
identity: reviewer-evidence-20261218T222404-jay-flowers
tier: draft
as_of: "bump-bot@53d5a934b091b811778d6d52deb3e56d45dab431"
---

In bump-bot's reviewer pipeline, every package-derived string must reach evidence.md through fence() — pkg_diff's control-character refusal blocks newlines and tabs in file names but not backticks, HTML, or markdown, so an unfenced echo of a package file name lets reviewed-package content restructure the evidence markup around it. Fenced sections (bulky stats, the left-out list) and unfenced prose must never both carry package-controlled names; route new evidence prose that names a package file through `fence text`, or escape it the way post.sh escapes verdict text.
