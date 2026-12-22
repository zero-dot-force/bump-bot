---
tag: secret-scrubbing
author: jay-flowers
category: gotcha
created_at: 2026-12-22T23:36:21Z
identity: secret-scrubbing-20261222T233621-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@501197adc7014909096cf60330227f4b1239806e"
evidence:
  - "zero-dot-force/bump-bot#172"
  - ".eval/lib/scrub-key.sh"
---

Perl's \Q$var\E regex construct is not a complete literal-quoting primitive for a value the code does not control: the \E terminator is honored wherever it appears in the pattern source, including inside the interpolated variable, so a value containing a literal backslash-E escapes the quotemeta and its remainder compiles as live regex — matching more or less than the value itself. For secret scrubbing, pre-escape with the quotemeta() function instead (perl -pi -e 'BEGIN { $k = quotemeta($ENV{KEY}) } s/$k/***/g' — the function escapes the backslash itself), or avoid regex entirely with index()/substr(). Pair the rewrite with a verification pass built on index() (byte-literal, regex-free) so a rewrite that misses or overreaches still fails the pipeline closed instead of uploading. Observed in bump-bot's .eval/lib/scrub-key.sh (PR #172): the index()-based verification pass is the load-bearing backstop that keeps the \E edge leak-safe; the earlier ci-cd-20261222T222916 learning that records the scrub-step pattern should carry this caveat too.
