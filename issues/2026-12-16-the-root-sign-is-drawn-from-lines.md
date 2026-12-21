---
title: "The root sign is drawn from lines, the sign of the font is not used"
state: closed
labels: ["gap", "enhancement"]
created: 2026-12-16
updated: 2026-12-21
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

## 2026-12-21: done

Built in `0a9a9c4`: with the glyphs of a font the sign is one of its own forms and its top is the top of the bar (`MathRootSignTests`); without them the strokes
stay. This issue asked for a drawn page before it lands. The owner waived the page and said on 2026-12-21 to land it without seeing it, so the look has
not been judged by eye.
