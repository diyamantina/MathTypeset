---
title: "Tall brackets are drawn with thick strokes: the character is enlarged, the font's own tall forms are not used"
state: closed
labels: ["gap", "enhancement"]
created: 2026-12-16
updated: 2026-12-16
---

## What happens

The fences of a matrix and the delimiters of `\big` to `\Bigg` are the ordinary character at a larger size
(`layoutMatrix` and `scaledDelimiter` in `MathTypeset.Layout.Engine`). The strokes get thicker with the height, so a tall
bracket looks heavier than the text beside it. Seen on the comparison sheet of the styles, in the last formula, a matrix.

## What TeX does

`tex.web`, section 706: it takes the smallest form of the bracket in the font that is tall enough, and builds a taller one from
pieces. A MATH table lists those forms, and `MathTypeset.OpenType.Table.Variants` reads them already. Nothing uses them.

## Why it is not a small change

The forms are glyphs without a character of their own, and a layout hands its user text, rules and lines only
(`MathTypeset.Layout.Element`). It needs an element that names a glyph, and both users of the package have to draw it.

## Acceptance

With a font that has a MATH table, the fences of a matrix, `\big` to `\Bigg`, and `\left` with `\right` are drawn with the
font's own forms; the size chosen is compared with a hand-computed example; without such a font they stay as they are.

### 2026-12-16: done

The engine takes the glyphs of the font (`MathTypeset.Layout.Engine.glyphs`) and hands out `Element.glyph`. Sizes and
pieces are worked out by hand in `MathDelimiterSizeTests`, `MathStretchTests` and `MathGlyphBracketTests`; a font without
such forms keeps the enlarged character, tested there too. MarkdownPDF and TileDown take it up after it. Seen on a drawn
page with Latin Modern Math. Not done: `\middle` is not read.
