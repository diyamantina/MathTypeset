---
number: 14
title: "Gaps that the TileDown 1.0 work finds in MathTypeset"
state: open
labels: ["before-1.0", "enhancement"]
assignees: []
created: 2026-11-24T10:26:11+01:00
updated: 2026-12-03
host: https://codeberg.org/MarkdownPDFHQ/MathTypeset/issues/14
synced: 2026-11-24T12:18:48+01:00 158427c7e299
neutralized: 2
---

## What

TileDown shows math formulas in pages and in PDFs through this package. Keep here the list of formulas, commands and layouts that the TileDown 1.0 work finds missing or wrong, each as a test case with its source (the page or document), and close each by fixing it or by naming it as a limit.

## Why

The two projects go to 1.0 together; a gap found by the consumer must not be lost.

## Oracle first

The reference is the formula that failed, kept as a regression test with the expected layout stated.

## Acceptance

Every gap found is a test, fixed or named as a limit, before the 1.0 tag.

## Gaps found

### 2026-12-03: variables print upright

Source: the PDF of a TileDown page with `$a^2 + b^2 = c^2$` in a sentence and the display formula
`x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}`. The letters a, b, c and x are drawn upright. TeX sets a variable in math
italic. Seen on the page drawn with `pdfpage`. The PDF is byte for byte the same from TileDown 0.19.0 and from
`630571d` of tile-down (MathTypeset `30b75fb`), so the newer package did not cause it.

Not checked: whether the choice of style belongs here or in the renderer that draws the runs.

Fixed on 2026-12-03 at `42e10851`: the choice of glyph is here (`MathLayout+TeXGlyphs.swift`), held by
`MathGlyphStyleTests.swift`, and MarkdownPDF draws with it from `b96085ac`. TileDown has not taken the new packages yet.
Limit: no italic correction, so an accent over a slanted letter sits a little to the left.

### 2026-12-03: a minus sign prints as a short hyphen

Source: the same page. In `y - 1`, `-b` and `b^2 - 4ac` the minus is drawn as a hyphen, much shorter than the plus
sign. TeX draws the minus sign (U+2212) for `-` in math. Seen on the page drawn with `pdfpage`; same bytes from both
versions.

Not checked: whether the character is replaced here or in the renderer.

Fixed on 2026-12-03 at `42e10851`, in the same place: a typed `-` is drawn as U+2212. MarkdownPDF draws with it from
`b96085ac`. TileDown has not taken the new packages yet.

### 2026-12-03: `\varpi`, `\varrho` and `\varsigma` are not commands

Source: a test in TileDown that asks for every slanted letter. Reproduced: the parser refuses each as an unsupported
control word (`MathGlyphStyleTests.swift`). The parser's symbol table has `\varepsilon`, `\vartheta` and `\varphi`, but not these three. The
italic forms of the three letters are already in `MathLayout+TeXGlyphs.swift`.

Fixed the same day: the three are in the symbol table, held by the lowercase Greek test of `MathGlyphStyleTests.swift`.

### 2026-12-03: `\vec` draws a greater-than sign over the letter

Source: a TileDown page with `\vec{v}`. Reproduced: the PDF shows `>` above the `v`, with the packages before
`42e10851` and with it. TeX draws a small arrow. `MathParser.swift` defines the accent of `vec` as `>`. The web page's
drawing comes from the same layout; it was not looked at.

Fixed the same day: the accent is the arrow U+2192, set at six tenths of the size, held by `MathGlyphStyleTests.swift`.
Limit: it does not widen over a longer base.
