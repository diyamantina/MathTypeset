---
title: "The bar of a root ends before the end of its content"
state: closed
labels: ["before-1.0", "bug"]
created: 2026-12-16
updated: 2026-12-16
---

## What

In `\sqrt{\pi}` the bar does not reach the right end of the letter. `layoutRadical` in
`Sources/MathTypeset/Layout/MathTypeset.Layout.Engine.swift` starts the bar at the end of the sign and gives it the width
of the content, but the content starts one gap (`radicalHorizontalGap`) further right. The bar is too short by that gap.

## How seen

The formula `\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}` in a PDF made with `f0157bc` and in one made with
`1e44d96`: the same in both, so it is older than either.

## Acceptance

The bar ends where the content ends, for every content. The change is shown to the owner on a page before a release,
because it changes the look of every root.

## Oracle first

The reference is the closed form: the right end of the bar equals the left end of the content plus its width, which is
the width of the box. Planted fault: the bar of today fails it by exactly the gap.

## Comments

### 2026-12-16

Done in `b5c0134`. `MathRadicalBarTests` holds it; before the repair it failed for every root. The owner saw one page of
eight formulas printed with `01b9451` and with `5eb06dd`, and said of the new one: "looking good now".
