---
tag: supply-chain
author: jay-flowers
category: gotcha
created_at: 2026-12-04T20:26:55Z
identity: supply-chain-20261204T202655-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

Extracting an untrusted git-repo tarball with default tar flags inside a CI job that later invokes curl/git/go/opencode by PATH lookup turns a file-write escape into code execution: git trees cannot carry '..' path components but can carry symlink members pointing anywhere, so extraction containment depends on the tar version's default protections rather than on your code, and a planted executable in a user-writable PATH directory (e.g. ~/.local/bin/curl) runs with the job's GH_TOKEN and API keys in the environment. Make containment explicit: --no-same-owner --no-same-permissions, a post-extraction symlink audit that verifies every readlink target resolves inside the extraction directory, and absolute-path (or PATH-restricted) invocation of helpers in any phase that touches untrusted content.
