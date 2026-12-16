---
title: "The limits beside a display integral look wrong: set them above and below again"
state: closed
labels: ["before-1.0", "bug"]
created: 2026-12-16
updated: 2026-12-16
---

## What

Since `1e44d96` a display integral had its limits beside the sign. They were placed by the shifts of a letter of the text
size, not by the height of the tall sign, so the two limits stood squeezed together beside its middle. TeX, which also
sets them beside, puts them at the top and at the bottom of the sign.

## How seen

`\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}` on page 2 of the printed article "Why I built TileDown", old and new
drawn side by side.

## The owner's words

2026-12-16, about the new page: "is not good, 1 is". 1 is the old page, with the limits above and below. On 2026-12-13 the
change had been accepted from its description; the page itself was judged on 2026-12-16, and that judgement stands.

## Acceptance

In display style the limits of `\int` and `\oint` are centred above and below the sign, as before `1e44d96`. In a line of
text they stay beside it.

## Oracle first

The reference is the layout before `1e44d96`: the same coordinates for the same formula. Planted fault: the layout of
`1e44d96` fails the test for both integrals and for no other operator.

## Comments

### 2026-12-16

Done. `MathIntegralLimitsTests` holds the look by coordinates, and the lines of `Tests/Torture/expected.txt` that `1e44d96`
changed are back to what they were. This overturns
`2026-12-13-integrals-in-display-style-get-limits-above-and-below.md`.

The owner on the second page, the formula fixture of MarkdownPDF in its `1e44d96` form: "not good". The only formula that
differed there was the integral. Printed again with `01b9451`, pages 1 to 3 equal the old pages pixel for pixel, and page
4 differs only at the formula with `\textcolor` and `\boxed`, which was drawn as its source before.

The owner on the third page, the playground's text case: "not good, old was correct". Printed with `01b9451` it equals the
old page pixel for pixel. The formulas of the other three documents equal the old ones too, except the formula with
`\textcolor` and `\boxed` in TileDown's fixture.

The owner then judged the last three pages, TileDown's formula fixture and the two pages of tiledown.com: "same, not
good", "same", "same". All six pages are judged, and the old look is the right one on every one of them.
