---
tag: eval-fixtures
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:46:50Z
identity: eval-fixtures-20261225T194650-jay-flowers
tier: draft
as_of: "bump-bot@8d718a1f69c70429cb1b7558818c3e3057bbb0e8"
---

A PR-time fixture-signal ratchet can replay an eval driver's setup.sh keylessly when the setup is built for it: setup-reviewer.sh requires only EVAL_WORKDIR/EVAL_FIXTURE_DIR/EVAL_REPO_ROOT, builds its own fake-tools directory (fresh mktemp + install_fakes), prepends it to PATH only for the production evidence.sh call, and writes exclusively into its workdir (evidence.md + .opencode layout + a local git init). The replay therefore inherits no key, contacts no model or network, cannot contaminate the harness's own fake state (the fixture-fed fakes shadow the harness fakes during the evidence call), and fails closed when evidence is absent. Verifying planted signals this way turns a nightly report-only eval into a merge-blocking check with no secrets in scope.
