# The glyph of a typed character

## The authority

DOCUMENTED (`plain.tex` from the CTAN archive, `systems/knuth/dist/lib/plain.tex`): INITEX gives a letter the math code `"7100` plus the letter (family 1, math italic) and a digit `"7000` plus the digit (family 0, upright). `\mathcode` of `-` is `"2200`: a binary operator, the minus sign of the symbol family. The lowercase Greek letters are `\mathchardef`s in family 1, the uppercase ones `"7000` and up in family 0. The matching section of `tex.web` was not read (UNVERIFIED).

## What the layout does

MEASURED (`MathGlyphStyleTests`): the change is in the drawn glyph only (`MathLayout+TeXGlyphs.swift`). The expected italic characters are checked by their Unicode names from the standard library. The italic small h is U+210E, the Planck constant; the italic alphabet has no character at its own place.

## Not done

- UNVERIFIED how it looks with a font other than Latin Modern Math.
- The italic correction of the MATH table is not applied, so a script on a slanted letter may sit close.
- `\mathcode` also turns `*` into the centred asterisk and `'` into a prime; neither is done.
