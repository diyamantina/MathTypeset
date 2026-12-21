# The sign of a root

- DOCUMENTED (`tex.web`, section 737): TeX takes the smallest form of the sign that covers the content, the gap above it and the bar. What the form is taller is
  shared: one half goes above the content, one half below it. The top of the sign is the top of the bar.
- Built so (`MathTypeset.Layout.Engine.RootSign`), when the caller sets `Engine.glyphs` and the font has forms of U+221A. Without them the sign is drawn from lines as
  before. MEASURED: `MathRootSignTests`.
- The bar begins half its thickness before the ink of the sign ends. MEASURED (Latin Modern Math drawn at 900 dots an inch): the stroke ends round, and a bar that
  begins at its outermost point leaves a notch.
- The box of a character is a whole line high here, where TeX measures its ink. So the sign over one letter is a size larger than in TeX.
- The look was not judged by eye. The owner waived the drawn page and said on 2026-12-21 to land it, see `approved-looks.md`.
