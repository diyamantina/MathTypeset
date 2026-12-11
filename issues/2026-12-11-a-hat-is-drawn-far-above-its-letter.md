---
title: "A hat is drawn far above its letter"
state: closed
labels: [bug, layout]
created: 2026-12-11
updated: 2026-12-11
---

## What happened

`\hat{x}` drawn with Latin Modern Math put the hat's ink about 0.9 em above the top of the x, as high as the line of
text above. The tilde was lifted too, less. MEASURED from a page drawn by MarkdownPDF.

## Cause

`layoutAccent` put the baseline of the accent character above the box of the letter. The characters already sit above
their own baseline (the circumflex from about 0.57 em), so the height was counted twice.

## Done, 2026-12-11

The caller can give the ink of each accent character (`MathLayout.accentInk`), and the ink is then placed 0.08 em above
the letter, using the x height for a small letter. A caller that gives nothing sees no change: MarkdownPDF and TileDown
have to set `latinModernAccentInk` to gain it. The values are read from pixels, not from the font file. TeX's own rule
(the MATH table's `accentBaseHeight` with the combining characters) is not implemented.
