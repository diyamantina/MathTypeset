# The four styles of a formula and their cramped forms

On the branch `feat/style-cascade`. The look has not been approved yet, see `approved-looks.md` for what has.

- DOCUMENTED (`tex.web`, the source of TeX, sections 688 and 702): TeX sets each part of a formula in the display, text, script or script of a script style, each with a cramped form. Five rules give the style of a part from the style around it. `MathTypeset.Layout.TeXStyle` holds them, and `MathStyleTableTests` compares all eight styles with a table worked out by hand.
- DOCUMENTED (section 703): the display and text styles have the size of the text, and each script style has one size. A size is taken from the style and the size of the text, so it does not shrink without end: `x^{y^{z^w}}` has two sizes of scripts.
- DOCUMENTED (section 758): a superscript is raised less in a cramped style. The font gives the amount as `superscriptShiftUpCramped`.
- UNVERIFIED against the printed TeXbook: no copy was at hand. Where the program and the book differ, the program is followed.
- MEASURED (`MathStyleCascadeTests`, seen failing before the change): the sizes of the parts of 18 formulas in both styles, nine superscripts and four pairs of spaces, all worked out by hand.

## What is chosen here and not taken from TeX

- The cells of a matrix and the content of `\boxed` start from the size of the part they stand in. In LaTeX they start from the size of the text again, which differs only inside a fraction or a script.
- The accents over a letter (`\hat`) are set at 0.9 of the size, as before.
- Without a font the sizes are 0.68 and 0.68 of 0.68, as before.
- The places of numerators, denominators and scripts still come from the gaps alone. The shifts of sections 743 to 759 are a later step.
