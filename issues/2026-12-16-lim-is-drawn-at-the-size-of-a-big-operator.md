---
title: "In display style lim is drawn as large as a sum sign"
state: closed
labels: ["before-1.0", "bug"]
created: 2026-12-16
updated: 2026-12-16
---

## What

`\lim_{n \to \infty}` in display style draws the word "lim" far larger than the text around it. The parser marks `\lim` as
a big operator, so that its limit goes below it, and `layoutLimits` in
`Sources/MathTypeset/Layout/MathTypeset.Layout.Engine.swift` draws every big operator at `displayOperatorSize`. That size is
meant for signs such as the sum. In TeX the word keeps the size of the text. `\max`, `\min`, `\sup` and `\inf` are marked
the same way in the parser, so they are affected too (read from the code, not yet seen on a page).

## How seen

Page 2 of the formula fixture of MarkdownPDF, `\lim_{n \to \infty} \left(1 + \frac{1}{n}\right)^n = e`, the same in the
PDF made with `f0157bc` and the one made with `1e44d96`. The brackets of that formula do not grow around the fraction
either: that is known and belongs to issue 5.

## Acceptance

The operators written as words keep the size of the text in display style, with their limits below and above; the signs
keep the display size. The change is shown to the owner on a page before a release, because it changes the look.

## Oracle first

The reference is the size of the run: equal to the size of the formula for a word, and `displayOperatorSize` for a sign.
Planted fault: today's layout fails it for every word that has limits.

## Comments

### 2026-12-16

Done in `5eb06dd`, for `\lim`, `\max`, `\min`, `\sup` and `\inf`. `MathWordOperatorSizeTests` holds it; before the repair it
failed for the five words and for no sign. The owner saw old and new on one page, and said of the new one: "looking good
now".
