---
tag: bump-bot
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:58:19Z
identity: bump-bot-20261222T225819-jay-flowers
tier: draft
as_of: "bump-bot@6611e2302f6c1de99f0018f62d2f6827cbee7144"
---

When a composite action's token input is fed by two delivery routes with different scopes — a GitHub App installation token, and a reusable-workflow GITHUB_TOKEN route — a change to the input's permission documentation must be fanned out to every route's permission copy in the same change: the input description, the wrapper workflow's header comment, the wrapper's own `permissions:` block, and the README examples. The wrapper's own `permissions:` block caps what any caller can grant, so a requirement the block omits is structurally unmeetable on that route; an input description that states it without scoping it to the route that can meet it leaves the two routes' documentation contradictory. bump-bot PR #179: the github-token input description gained \"plus workflows write to turn auto-merge on for a PR that changes a workflow file\" while merge-gate.yml still grants and documents only contents + pull-requests write for the GITHUB_TOKEN it passes into that input.
