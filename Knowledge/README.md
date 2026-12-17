# Knowledge: what was learned while building MathTypeset

Every claim carries one of four marks: MEASURED (read in a run, with the test or the command that holds it), DERIVED (follows from the code or a specification by an argument written next to it), DOCUMENTED (a document says it, named) and UNVERIFIED (not run). Markdown only.

## Index

- [approved-looks.md](approved-looks.md): the looks the owner chose on a printed page, with the test that holds each; read it before changing how a formula looks.
- [glyph-outlines.md](glyph-outlines.md): how the outlines of a font are read, and which fonts are not.
- [math-delimiters.md](math-delimiters.md): how tall the brackets of `\left` and `\right` are, and where a script of a tall base stands.
- [wide-accents.md](wide-accents.md): which form of a wide hat or tilde is chosen, and where the font keeps them.
- [root-sign.md](root-sign.md): which form of the root sign is chosen and where its bar begins.
- [math-styles.md](math-styles.md): the size and the cramped form of each part of a formula, the sections of `tex.web` it follows, and what is chosen here.
- [math-glyphs.md](math-glyphs.md): which typed characters are drawn italic or as another sign, the authority in `plain.tex`, and what is not done.

- [math-spacing.md](math-spacing.md): the space between math atoms: `tex.web` is the authority of the table, KaTeX differs in one cell, the rules for groups, operator names and typed spaces, and the named limits.

- [math-table-reader.md](math-table-reader.md): how the MATH table reader is checked: the table built from a closed form, the independent read, the order of the constants, the bound on a coverage, the hostile-bytes cases.
- [public-names.md](public-names.md): every type is `MathTypeset.<Area>.<Name>`: the five areas, the old to new table, and what was measured about the root having the module's name.
- [metal-and-data-parallel-work.md](metal-and-data-parallel-work.md): why the performance work here needs no Metal path unless a profile names data-parallel work.
