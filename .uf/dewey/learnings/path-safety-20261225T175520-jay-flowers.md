---
tag: path-safety
author: jay-flowers
category: pattern
created_at: 2026-12-25T17:55:20Z
identity: path-safety-20261225T175520-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@a7aac590b918736e2a74502f5af9bbf42b5ff09f"
---

When a CI script materializes one working directory per externally-supplied ref name (branch names arriving from an API), name the directory by `git hash-object` of the ref — `dir=$root/clone-$(printf '%s' "$ref" | git hash-object --stdin)` — instead of embedding or sanitizing the name. Every possible ref (slashes, unicode, near-flag spellings, empty) maps to one fixed-length hex path component under the script's own work root, so there is no traversal, collision, or option-injection case left to audit; the ref itself is then passed only as a quoted `--branch` value, which consumes it as data even if it were to begin with a dash. Verified in bump-bot's reviewer-base-clone change (PR #228, review/scripts/review.sh clone_of), which clones each Dependabot PR's base branch once per distinct base; a failed clone's directory is removed so a later PR on the same base retries rather than grepping a partial checkout.
