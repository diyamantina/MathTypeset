# Glyph outlines from a `CFF ` table

- `MathTypeset.OpenType.Outlines` reads an outline by glyph number; `Outline.bounds` is the box around the curves, not around their control points. The byte level (`CFF`, its `Index` and `Interpreter`) is internal.
- The reader came from TileDown, which has no copy of its own any more. MEASURED on 2026-12-16: all 4802 outlines of Latin Modern Math are identical before and after the move, by `cmp` of one text file with every step of every glyph.
- MEASURED (`MathOutlineTests`): a small table cut at every length, and with every byte set to every value, gives an outline or a named error. This test found a trap: an index whose offsets claimed 255 bytes each gave places so large that a subtraction overflowed. The offsets are now checked where they are read.
- A glyph stops after 200,000 steps and ten open subroutines. The ten are DOCUMENTED (Adobe Technical Note 5177); the steps are chosen here, because subroutines that call each other many times could take billions.

## Not read

- Fonts keyed by character collection (`FDArray`), which have several private dictionaries. They are refused by name, because their glyphs would be drawn wrongly.
- Hints, which do not change an outline. TrueType outlines and `CFF2`.
