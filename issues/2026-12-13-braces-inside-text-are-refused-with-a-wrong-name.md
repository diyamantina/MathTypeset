---
title: "Braces inside \\text are refused as an unexpected group close"
state: closed
labels: ["before-1.0", "bug"]
created: 2026-12-13T00:00:00+01:00
updated: 2026-12-13T00:00:00+01:00
---

## What

`\text{a {b} c}` is valid TeX (it reads "a b c"). The reader of a text group stops at the first closing brace, so the
last one is left over and the formula is refused with `unexpectedGroupClose`, which names the wrong thing.

## Acceptance

Either the braces are read as TeX reads them, or the formula is refused by a name that says braces in `\text` are not
supported; a test holds it, and the grammar page says which.

## Comments

2026-12-13: fixed, the first way: braces in `\text` group and are not drawn, `\{` and `\}` are the braces. `MathTextBraceTests`
holds it.
