---
tag: review-evidence
author: jay-flowers
category: pattern
created_at: 2026-12-18T22:24:02Z
identity: review-evidence-20261218T222402-jay-flowers
tier: draft
as_of: "bump-bot@53d5a934b091b811778d6d52deb3e56d45dab431"
---

When a deterministic pipeline triages what an LLM reviewer sees, labels derived from untrusted inputs become ground-truth claims the model is told to trust. bump-bot's package-diff ordering classifies changed files as entry-point/source/tests/documentation from path-name patterns, but the package author controls those names: a composite action at docs/act/action.yml or .github/actions/tests/act/action.yml (or a script a shown action file invokes) is runnable yet labeled tests or documentation, so an over-budget cut drops it and the reviewer guidance excuses exactly those kinds. Derive "runs vs. doesn't run" from manifest structure — action.y(a)ml at any depth, anything under .github/ — rather than from directory names, or phrase labels as what a path looks like, never as what the file does.
