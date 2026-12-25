# Proposal: Give the reviewer's requirements FR identifiers

## Why

`openspec/specs/reviewer/spec.md` holds 17 requirements with no
identifiers, and its deltas have had no requirement-numbering header.
The meta-prompt pack requires both (MP-002, MP-013, MP-014), and the
merge-gate spec already has them (MG-FR-001 to MG-FR-007). Every
reviewer delta so far has copied the bare shape, so the requirements
can be cited only by title (#16, #192).

## What Changes

- `specs/reviewer/spec.md` (delta): an allocation header for
  RV-FR-001 to RV-FR-017, and each requirement MODIFIED to open with
  its identifier. Text and scenarios are otherwise unchanged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: every requirement gains an RV-FR identifier; no
  behaviour changes.

### Removed Capabilities

None.

## Impact

No behaviour, script or workflow changes. Later reviewer deltas cite
requirements by identifier, allocate from RV-FR-018 and open with a
numbering header.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: closes two review findings in the repo that owns
the spec.

### 2. Composability First

**Assessment**: PASS: the identifiers follow the scheme the merge-gate
capability already uses, so the two specs cite alike.

### 3. Observable Quality

**Assessment**: PASS: each requirement becomes citable by a stable
identifier.

### 4. Testability

**Assessment**: PASS: `openspec validate --all --strict` checks the
delta and the spec it produces; no tests change.

### 5. Security by Default

**Assessment**: PASS: no behaviour changes.

### Development Workflow: Cross-Repo Documentation

Purely internal: identifiers in this repo's own spec, with no
user-facing behaviour, so the website-tracker requirement does not
apply.
