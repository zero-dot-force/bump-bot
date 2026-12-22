---
tag: dependency-management
author: jay-flowers
category: gotcha
created_at: 2026-12-22T23:36:27Z
identity: dependency-management-20261222T233627-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@501197adc7014909096cf60330227f4b1239806e"
evidence:
  - "zero-dot-force/bump-bot#172"
  - ".eval/lib/scrub-key.sh"
  - "mise.toml"
---

A CI shell script that invokes an interpreter the runner image preinstalls but the documented toolchain does not declare (perl in bump-bot's scrub-key.sh, versus mise.toml pinning only actionlint/bun/shellcheck/yq and the README stating "Tools are pinned in mise.toml") works in CI while leaving a local gap: the repo's own regression script invokes the scrub, so a contributor who provisions exactly the documented tools fails at that check. Declare CI-only interpreter dependencies where the repo documents its toolchain — a mise pin, a README Development note, or a script-header note. Otherwise the regression check that guards the control is the first thing a fresh checkout cannot run, which erodes the control's own maintenance path.
