# Tasks: The reviewer, in live mode

## 1. Action

- [x] 1.1 `review/scripts/post.sh`: live mode posts APPROVE or REQUEST_CHANGES with a `mode=live` marker.
- [x] 1.2 `review/scripts/select.sh`: live mode counts only APPROVED, CHANGES_REQUESTED and DISMISSED reviews of the head.
- [x] 1.3 `review/scripts/review.sh`: refuse an unknown mode before selecting.
- [x] 1.4 `review/action.yml`: describe both modes.

## 2. Tests

- [x] 2.1 `scripts/test-review.sh`: both live events, live selection, and unknown-mode refusal.

## 3. Docs

- [x] 3.1 README: both modes, overriding a live verdict, starting a repo in shadow.
- [x] 3.2 A tracking issue in unbound-force/website for the reviewer's live-mode docs (#589), before merge.

## 4. Rollout

- [ ] 4.1 unbound-force/dependency-ops: pin this commit and set `mode: live` for zero-dot-force/bump-bot.
- [ ] 4.2 A live run on zero-dot-force/bump-bot posts an APPROVE or REQUEST_CHANGES review.
