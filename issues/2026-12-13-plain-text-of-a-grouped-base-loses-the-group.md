---
title: "Plain text of a grouped base loses the group: {a+b}^2 reads as a+b^2"
state: closed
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

## Comments

### 2026-12-13: fixed

A base of more than one atom is bracketed unless its text already stands inside one pair of fences. Three of the new rows failed on the old code. MEASURED after the change: `{a+b}^2` gives `(a+b)^{2}`, `\left(a+b\right)^2` gives `(a+b)^{2}`, `10^{-6}` gives `10^{-6}`. Not checked: the expected output of the consumers (MarkdownPDF, TileDown), which is read when they next take a new version of this package.
