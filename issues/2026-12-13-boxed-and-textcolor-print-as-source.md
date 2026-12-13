---
title: "A formula with \\boxed or \\textcolor is printed as its source"
state: closed
labels: ["gap"]
created: 2026-12-13
updated: 2026-12-13
---

## What happens

`\textcolor{red}{c}\boxed{x}` is not parsed, so a consumer shows the whole formula as its source, with the dollar
signs, instead of a red `c` beside a boxed `x`.

## How to see it

The last formula of `Tests/MarkdownPDFTests/Fixtures/math-formulas.md` in MarkdownPDF, under the heading about
visible source fallback. The same at the revision `f0157bc` that TileDown pins and at `c983f60`: neither has these
commands in its sources. `docs/grammar.md` lists `\boxed` and `\color` among the commands not supported.

## The owner's words

About that page, 2026-12-13: "only this is a problem".

## Acceptance

Both commands are parsed, laid out and linearized; MarkdownPDF draws the colour and the box and tags the formula;
the web output of TileDown shows the same. The fixture's fallback example then uses a command that is still
unsupported.

## Oracle first

The reference is the closed form of the box (the content's box plus the frame rule and separation) and the named
colour's components; exact linearized text. Planted fault: a box that does not enclose its content is seen.

## Comments

### 2026-12-13

Done in MathTypeset (`50c9b17`) and MarkdownPDF (`dba05f3`). `\color` stays refused. Open: the web output of TileDown,
which needs TileDown's MathTypeset pin to move; the pin also brings the integral limits change, so it waits for the
owner's word on that.

The owner: "yes, I accept the integral limits, do TileDown's web part". Done in TileDown (`d266835`): the pins moved,
MathML and SVG draw the frame and the colour. Held by `MathBoxedColorTests`, the renderer tests of MarkdownPDF and the
TileMath tests. Closed.
