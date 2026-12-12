---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-12T20:05:51Z
identity: github-actions-20261212T200551-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

Porting a repository-automation from in-repo GITHUB_TOKEN to a cross-repository App installation token re-verifies every API it reads against the new token class's permission floor, not just the calls that write — and a fixture-based suite cannot show the gap, because fixtures mirror raw responses and never exercise real permissions. Observed reviewing bump-bot PR #67 (gate-app-token): the ported repo-settings check reads classic branch protection via GET /repos/{owner}/{repo}/branches/{branch}, whose `protection` object is documented to be populated only for admin-privileged callers (an App needs the Administration read permission), while the shipped token recipe grants contents/pull-requests/checks only; a classic-protected base branch then reads as having zero required status checks and the gate fail-closes every sweep with "requires no status checks, so auto-merge would merge before CI" — an error that blames the repo instead of the token. The premise could not be confirmed offline in review (flagged MEDIUM, verify-before-rollout, not asserted); the change's own probe discipline (D1's automerge probe, D3's default derivation, task 4.3's App-push check) is the model — a one-repo probe with the real token class against a classic-protection repo is the cheap disambiguator. Derive the required-permission list in the adoption recipe from the API surface actually read, granting or dropping each on evidence.
