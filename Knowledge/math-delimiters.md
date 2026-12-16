# The brackets of `\left` and `\right`

On the branch `feat/growing-brackets`, not yet seen by the owner.

- The parser keeps a pair as one node, `MathTypeset.Syntax.Node.delimited`. A side left out (`\left.`) is `nil`.
- `\middle` is not read and is refused by name. It is not in `tex.web`; it came with e-TeX. `MathTypeset.Syntax.Delimited` can take a field for it without a new case in the tree.
- DOCUMENTED (`tex.web`, section 762): the size follows from the longer of the two distances from the axis to the edges of the content, with a factor of 901 thousandths and a shortfall of 5 pt at 10 pt (`plain.tex`). MEASURED: `MathDelimiterSizeTests`, worked out by hand.
- DOCUMENTED (section 1191): the pair is one inner atom, so `1\left(2\right)` has a thin space before the bracket. (Section 706): a missing side takes 1.2 pt at 10 pt.
- DOCUMENTED (sections 756 and 758): a script of a tall base stands by the height of the base. Without it the exponent of a tall pair would stand at its middle.

## What is chosen here

- The box of a character is a line high, not as high as its ink. TeX measures the ink. So content no taller than a line keeps ordinary brackets, and a script is placed by the height of its base only when the base is taller than a line.
- The shortfall and the room of a missing side grow with the size of the text, where TeX has fixed points.

## The font's own tall forms

- DOCUMENTED (OpenType specification, "MathVariants table"): the smallest ready form that is tall enough, then an assembly whose extenders are all repeated equally often. Neighbours overlap by at least `minConnectorOverlap` and at most by the shorter of their two connectors.
- MEASURED: `MathStretchTests`, worked out by hand. Nothing draws these forms yet.
- The table gives the height of a form, not where its top and bottom lie. To centre it on the axis the outline of the glyph has to be read.
- Chosen here: an assembly stops at 256 pieces, so that a font whose extender hardly grows the bracket cannot keep the layout busy. The tallest ready form is used then.
