# The wide hat and the wide tilde

- DOCUMENTED (`tex.web`, section 740): TeX goes from one form of the accent to the next larger one as long as the next is no wider than the letters, and keeps
  the last that fits. (Section 738): it stands in the middle over them and adds nothing to the width.
- MEASURED (Latin Modern Math, its MATH table and outlines): the wide forms belong to the combining signs U+0302 and U+0303, not to the typed `^` and `~`, which
  have none. Seven forms each: hats of 0.644 to 1.896 em, tildes of 0.652 to 1.915 em. No assembly, so the sign stops growing there, as in TeX.
- The first form in the table is the combining sign itself, 0.364 em, with its ink left of its origin and an advance of 0. The ordinary sign is drawn instead.
- Chosen here: the ink decides, not the advance, because the two differ for the first form. MEASURED: `MathWideAccentTests`, worked out by hand.
- The amount of skew (section 741) is not applied, to this sign or to any other accent.
