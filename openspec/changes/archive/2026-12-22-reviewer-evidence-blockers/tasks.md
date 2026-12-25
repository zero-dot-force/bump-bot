# Tasks: The reviewer refuses incomplete evidence and keeps its text out of the markup

1.x records PR #149. 2.x is this change's own work.

## 1. Shipped in #149

- [x] 1.1 `evidence.sh` refuses a package with control characters in
  its file names and writes a blocker.
- [x] 1.2 `verdict.sh` turns blockers into CHANGES_REQUESTED without
  running the model.
- [x] 1.3 `post.sh` escapes HTML and table syntax in the verdict's text.

## 2. This change

- [x] 2.1 The blocker names the package and its new version (#155).
- [x] 2.2 Every field is HTML-escaped, and table cells escape
  backslashes and backticks (#151).
- [x] 2.3 A summary line can't open a code fence (#153).
- [x] 2.4 Tests: the blocker names the package; markup in every field at
  once.
- [x] 2.5 This record (#152).
- [x] 2.6 CR and CRLF line endings in the summary can't open a code
  fence (#159).
- [x] 2.7 `reviewer-shadow`'s evidence requirement names the refusal as
  its exception (#161).
- [x] 2.8 `design.md`, including the archive order (#163).

## 3. Docs

- [x] 3.1 A tracking issue in unbound-force/website for the refusal's
  docs: #858, filed on 2026-12-25, after this change merged (#160).
