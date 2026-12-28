---
topic: constitution-alignment
tier: draft
compiled_at: 2026-12-28T23:15:21Z
compiled_by: dewey-distill-auto
synthesis_model: gpt-6.2-sol
sources:
  - constitution-alignment-20261205T145037-jay-flowers
  - constitution-alignment-20261205T151549-jay-flowers
  - constitution-alignment-20261205T151552-jay-flowers
---

# constitution-alignment

## Failure mode: A passing gate can miss an active principle

An OpenSpec proposal’s Constitution Alignment section uses one subheading per principle, but when `openspec/schemas/unbound-force/templates/proposal` hard-codes that list, constitution amendments can leave new proposals assessing only the principles the scaffold names. [constitution-alignment-20261205T145037-jay-flowers, constitution-alignment-20261205T151549-jay-flowers] Every listed principle can record PASS and the constitution-check task can be marked complete even though an active principle was never assessed. [constitution-alignment-20261205T151549-jay-flowers, constitution-alignment-20261205T151552-jay-flowers]

In `zero-dot-force/bump-bot#10`, the `reviewer-shadow` proposal and its template listed principles I–IV, but org constitution v1.3.1 had five active principles; task 4.2 was already checked even though principle V, Security by Default, had no assessment. [constitution-alignment-20261205T151549-jay-flowers] The omitted principle was the one the change exercised most: it used deny-all tool settings, stripped tokens, fenced untrusted evidence, and accepted injection risk. [constitution-alignment-20261205T151552-jay-flowers]

## Authoring and review

Derive the proposal’s principle headings from `.specify/memory/constitution.md` at authoring time rather than copying the scaffold’s list, and record the constitution version assessed so later amendments make drift detectable. [constitution-alignment-20261205T145037-jay-flowers, constitution-alignment-20261205T151549-jay-flowers] Before marking the constitution-check task complete, compare the proposal’s subheadings with the active principles in the constitution by both count and name. [constitution-alignment-20261205T151549-jay-flowers]

## Scaffold maintenance

When an amendment adds or changes principles, sweep all shipped artifacts that enumerate principles or state their count, including OpenSpec schema templates and instructions, checklists, and command files. [constitution-alignment-20261205T145037-jay-flowers] To avoid maintaining a duplicate list, have the scaffold direct authors to read the current constitution and enumerate its active principles when writing the proposal. [constitution-alignment-20261205T145037-jay-flowers]
