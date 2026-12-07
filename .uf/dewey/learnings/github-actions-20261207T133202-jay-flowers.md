---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-07T13:32:02Z
identity: github-actions-20261207T133202-jay-flowers
tier: draft
as_of: "bump-bot@b8a744a3de1b6ddf5878844f80c079631cccc003"
---

Migrating actions/create-github-app-token from app-id to client-id (upstream deprecation, tracked in unbound-force/dependency-ops#3) changes the value contract, not just the input name: app-id takes the numeric App ID while client-id takes the App's Client ID string (Iv1./Iv23. prefix) from the App settings page. A caller that renames its variable but keeps the old numeric value fails at token creation — fail-closed and visible in the job log, but only at runtime. The Client ID is a public identifier and belongs in Actions vars., while the private key stays in secrets. Observed in zero-dot-force/bump-bot PR #20 (README reviewer example, which is that repo's only documentation surface).
