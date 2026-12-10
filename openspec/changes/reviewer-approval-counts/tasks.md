# Tasks: Make the reviewer's live approvals count

## 1. Decision

- [x] 1.1 The user chooses option A (2026-12-10).

## 2. App permissions (user's clicks)

- [ ] 2.1 The uf-bump-bot App's settings: Repository permissions, Contents: Read and write.
- [ ] 2.2 Accept the new permission on the zero-dot-force installation.
- [ ] 2.3 zero-dot-force/bump-bot#23's review decision is `APPROVED` with the existing approval, or after the reviewer runs again.

## 3. Downscoped token

- [ ] 3.1 unbound-force/dependency-ops `reviewer.yml`: `permission-contents: read`, `permission-pull-requests: write`, `permission-checks: read` on the token step.
- [ ] 3.2 The next live approval, posted with the downscoped token on a new head, counts. (A dismissed review isn't redone on the same head, so #23 can't test this.)

## 4. Docs

- [ ] 4.1 README: App permissions for shadow and live, and the downscoped token in the caller example.
- [ ] 4.2 Open a fresh per-change unbound-force/website tracker for
  this change naming the approval-counting scope (house title style:
  'docs: bump-bot reviewer — ... (reviewer-approval-counts)'),
  before the implementing PR merges.
