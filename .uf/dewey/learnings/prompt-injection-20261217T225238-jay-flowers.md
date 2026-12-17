---
tag: prompt-injection
author: jay-flowers
category: gotcha
created_at: 2026-12-17T22:52:38Z
identity: prompt-injection-20261217T225238-jay-flowers
tier: draft
as_of: "bump-bot@146353fd90e3439f9ac3200275caf920c64711ca"
---

Escaping model-supplied fields one at a time is not enough when fields share a markdown structure: an unpaired backtick in one table cell field (the finding description) pairs with the opening backtick of a code span that wraps a NEIGHBORING field (the finding's file name), pushing that field's content outside the span — and content that was safe only inside the code span (an un-escaped '<') becomes live HTML in the posted review. bump-bot's post.sh hit this: cell left backticks alone while code left '<' alone, so a crafted verdict could open an unterminated '<!--' that swallowed the rendered review through the marker's '-->'. When interpolating untrusted or model-shaped text into markdown, make every field inert on its own (backslash-escape backticks outside code spans; escape '<') and test the composition of fields, not each escaper in isolation — or wrap shared content in a fence grown past anything the fields can close (evidence.sh's fence() pattern).
