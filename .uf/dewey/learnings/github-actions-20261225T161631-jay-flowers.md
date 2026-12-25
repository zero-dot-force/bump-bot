---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-25T16:16:31Z
identity: github-actions-20261225T161631-jay-flowers
tier: draft
as_of: "bump-bot@ff0e4d7d0f641241acae91a4c086a10e46cf2908"
---

GitHub's automatic GITHUB_TOKEN cannot be granted the workflows permission, and GitHub refuses to enable auto-merge for a PR that changes workflow files while its branch is behind the base branch unless the enabling token has workflows write (observed in zero-dot-force: vibe-check #122, a workflow-changing PR behind main; fixed by adding workflows write to the gate App's token in dependency-ops#9). Consequence: an in-repo auto-merge gate driven by GITHUB_TOKEN structurally cannot arm GitHub Actions bumps that fall behind base — the enable call fails, and with per-PR failure isolation the gate run fails for exactly that PR on every attempt while other PRs stay gated, until someone updates the branch. Gates that must arm such PRs need a GitHub App installation token carrying contents write, pull requests write and workflows write; note the refusal is scoped to behind-base PRs, so the failure mode looks intermittent (most Actions bumps fall behind base between open and merge).
