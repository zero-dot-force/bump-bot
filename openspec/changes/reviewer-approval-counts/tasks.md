# Tasks: Make the reviewer's live approvals count

## 1. Decision

- [x] 1.1 The user chooses option A (2026-12-10).

## 2. App permissions (user's clicks)

- [x] 2.1 The uf-bump-bot App's settings: Repository permissions, Contents: Read and write.
- [x] 2.2 Accept the new permission on the zero-dot-force installation.
- [x] 2.3 zero-dot-force/bump-bot#23's review decision is `APPROVED` with the existing approval, or after the reviewer runs again. (2026-12-11: `APPROVED` with the existing review, posted when the App had contents read, so counting follows the installation's permission.)

## 3. Downscoped token

- [x] 3.1 unbound-force/dependency-ops `reviewer.yml`: `permission-contents: read`, `permission-pull-requests: write`, `permission-checks: read` on the token step. (unbound-force/dependency-ops#5, 2026-12-11.)
- [ ] 3.2 The next live approval, posted with the downscoped token on a new head, counts. (A dismissed review isn't redone on the same head, so #23 can't test this. Its approval, 2026-12-10, predates 3.1. zero-dot-force/vibe-check also requires one approval, so its first live approval, once it moves from shadow to live, can show this too.)
- [x] 3.3 With the App holding contents write, the reviewer still leaves human PRs alone, so its write access doesn't approve one (#61). (2026-12-14: bump-bot's human PRs #115, #116, #121 and #123, opened 2026-12-12 to 2026-12-14, have no review from `uf-bump-bot[bot]`. The reviewer was running in that window: unbound-force/dependency-ops run 49421958342, 2026-12-14T23:42Z, reported "No Dependabot PRs in zero-dot-force/bump-bot need a review", and the same workflow posted reviews on zero-dot-force/vibe-check#120, #121, #122 and #141 that day. This shows a 3-day, 4-PR window, not every case.)

## 4. Docs

- [x] 4.1 README: App permissions for shadow and live, and the downscoped token in the caller example.
- [x] 4.2 Open a fresh per-change unbound-force/website tracker for
  this change naming the approval-counting scope (house title style:
  'docs: bump-bot reviewer — ... (reviewer-approval-counts)'),
  before the implementing PR merges. (unbound-force/website#700,
  2026-12-14. Deadline missed: the tracker was due before the
  implementing PRs merged, and it was filed after #56, #65 and
  unbound-force/dependency-ops#5 had merged. Next time, open the
  tracker when the change is proposed. See proposal.md's Cross-Repo
  Documentation entry.)
