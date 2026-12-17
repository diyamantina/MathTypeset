# The brackets of `\left` and `\right`

The look is approved, see `approved-looks.md`.

- The parser keeps a pair as one node, `MathTypeset.Syntax.Node.delimited`. A side left out (`\left.`) is `nil`.
- `\middle` is not in `tex.web`; it came with e-TeX. DOCUMENTED (`etex.ch`, the changes to sections 727 and 760): it is as tall as the outer two, counts as a closing
  bracket for what stands before it and as an opening one for what follows, so no space stands beside it, and the style of the pair begins again after it.
  MEASURED: `MathDelimiterSizeTests`, worked out by hand.
- DOCUMENTED (`tex.web`, section 762): the size follows from the longer of the two distances from the axis to the edges of the content, with a factor of 901 thousandths and a shortfall of 5 pt at 10 pt (`plain.tex`). MEASURED: `MathDelimiterSizeTests`, worked out by hand.
- DOCUMENTED (section 1191): the pair is one inner atom, so `1\left(2\right)` has a thin space before the bracket. (Section 706): a missing side takes 1.2 pt at 10 pt.
- DOCUMENTED (sections 756 and 758): a script of a tall base stands by the height of the base. Without it the exponent of a tall pair would stand at its middle.

## What is chosen here

- The box of a character is a line high, not as high as its ink. TeX measures the ink. So content no taller than a line keeps ordinary brackets, and a script is placed by the height of its base only when the base is taller than a line.
- The shortfall and the room of a missing side grow with the size of the text, where TeX has fixed points.

## The font's own tall forms

- DOCUMENTED (OpenType specification, "MathVariants table"): the smallest ready form that is tall enough, then an assembly whose extenders are all repeated equally often. Neighbours overlap by at least `minConnectorOverlap` and at most by the shorter of their two connectors.
- MEASURED: `MathStretchTests`, worked out by hand.
- The table gives the height of a form, not where its top and bottom lie. To centre it on the axis the outline of the glyph has to be read.
- Chosen here: an assembly stops at 256 pieces, so that a font whose extender hardly grows the bracket cannot keep the layout busy. The tallest ready form is used then.

## Drawing them

- MEASURED (`MathGlyphBracketTests`): with `Engine.glyphs` set, `\left` and `\right`, the fences of a matrix and `\big` to `\Bigg` are drawn with those forms, as `Element.glyph`. Without it, or for a bracket the font has no form for, the character is enlarged as before.
- A bracket of several pieces is one element with its parts, to be filled as one shape. MEASURED (Chromium at 2 device pixels, and the page drawer of the own tools at 220 and 900 dpi): painted one after the other, the soft edges of two pieces are darker where they overlap, and the joint shows as a small spot.
- DOCUMENTED (`plain.tex`, lines 1003 to 1006): `\big` to `\Bigg` cover boxes of 8.5, 11.5, 14.5 and 17.5 pt. Above an axis of 2.5 pt that is 6, 9, 12 and 15, half of the scales 1.2, 1.8, 2.4 and 3.0 at 10 pt.
- `\langle` is drawn with the angle bracket of the font (U+27E8) and reads as `<`, as before. MEASURED: Latin Modern Math has no tall form of `<`.
