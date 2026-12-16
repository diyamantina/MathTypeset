---
title: "The root sign is drawn from lines, the sign of the font is not used"
state: open
labels: ["gap", "enhancement"]
created: 2026-12-16
updated: 2026-12-16
---

## What happens

`layoutRadical` in `MathTypeset.Layout.Engine` draws the sign as straight strokes of one thickness. The sign of the font has a
thin and a thick stroke, so a root looks plainer than the letters beside it.

## What it needs

The sign chosen as a tall bracket is chosen now (`verticalForm`, `Element.glyph`), and its top joined to the bar. TeX takes
the smallest form that covers the content with its gap and shares what is left over between the gap above and below
(`tex.web`, the section on making a radical; to be read and cited before the work). The look changes, so a drawn page is shown
before it lands.

## Acceptance

With the glyphs of a font the sign is one of its own forms and meets the bar without a step, compared with a hand-computed
example; without them the strokes stay as they are.
