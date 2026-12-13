---
title: "Plain text of a grouped base loses the group: {a+b}^2 reads as a+b^2"
state: open
labels: ["bug"]
created: 2026-12-13
updated: 2026-12-13
---

## What

MEASURED, by parsing and reading `linearizedText`:

| source | plain text |
|---|---|
| `{a+b}^2` | `a+b^{2}` |
| `a+b^2` | `a+b^{2}` |
| `(a+b)^2` | `(a+b)^{2}` |

The first two formulas mean different things and give the same text. `parenthesizedIfNeeded` (`Sources/MathTypeset/MathLinearizer.swift`) brackets a base of several atoms only when its text holds a space.

## To do

State the rule for when a base is bracketed (a base of more than one atom that is not already inside its own fences), add the rows to `MathLinearizerOracleTests` first, then change the code. The text is what a consumer shows when a formula cannot be drawn, so the change is visible there.
