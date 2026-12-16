# The oracle: the answer key of every correctness surface of MathTypeset

Status: written before any engine work of the 1.0 series (issue 2). It states, for each surface, what is checked against what, and what is not checked at all. Nothing here changes behaviour. Labels: MEASURED (read in a file or a run, with the path), DOCUMENTED (a document says it), UNVERIFIED (not read or not run).

The nine fields of every section are the same: the question, the input domain, the authority, the equivalence, the failure report, the classification of every case, the negative controls, the parity with any optimized path, and the status.

## 1. The font table reader (the MATH table and its byte reader)

- **Question:** does the reader return exactly the values the font's bytes hold, and refuse any other bytes with a named error and no crash?
- **Input domain:** the bytes of an OpenType MATH table: the header, MathConstants (4 fields, 51 value records, 1 field: 214 bytes), MathGlyphInfo (italics corrections, top accent attachments, extended shapes, kerns), MathVariants (vertical and horizontal constructions with variants and assemblies), and coverage tables of formats 1 and 2. Files: `Sources/MathTypeset/OpenType/MathTypeset.OpenType.Table.Parser.swift`, `MathTypeset.OpenType.ByteReader.swift` beside it.
- **Authority:** a table built byte by byte from a closed form in the test (`Tests/MathTypesetTests/MathTableFixture.swift`): every constant is `100 + 3 * place`, every glyph list is written out, every offset is a named constant; and an independent read of the same bytes at `8 + 4 * place` from the start of MathConstants, which does not use the parser. The order of the 51 records is written out in the test in the order of the OpenType specification, not derived from the enumeration under test.
- **Equivalence:** exact (integers).
- **Failure report:** `MathTypeset.OpenType.Failure.truncated(table, offset, needed, tableLength)` for a read past the end, and `MathTypeset.OpenType.Failure.malformedTable(tag, reason)` with the reason as a fixed string; a case of the corpus names its exact error.
- **Classification:** accepted, or rejected with a named error. MEASURED (one run on 2026-11-24, 44 tests in 5 suites, all passed, no compile error; `MathTableHostileBytesTests`): 21 named cases with exact errors, two named cases of the widest coverage ranges (the bound is derived in `Knowledge/math-table-reader.md`), the table cut at every length short of the whole (each rejected with a named error), and every byte of the table set to 0xFF and to 0x00 (each accepted or rejected with a named error, none a crash).
- **Negative controls:** a table with the 51 records written one place late must disagree with the closed form at every place (`plantedLateRecords`). MEASURED (three faults planted in the production code of a copy, one at a time, each reverted, and the clean tree run green afterwards): (a) the count-match guard of `parseGlyphValues` removed: 1 test red, the case `an italics count of 4 for a coverage of 3 glyphs`; (b) `scriptScriptPercentScaleDown` read at offset + 4: 1 test red, `the four leading fields and the trailing percent are read from their own bytes`; (c) two cases of the constants enumeration swapped: 3 issues in 2 tests red, the order test and the table of the oracle document. The closed-form test of the constants does NOT see fault (c), because it walks the enumeration with its own index: it is the order test, with the order written out, that sees it.
- **Parity:** not applicable.
- **Status:** tests are written for the constants, the italics corrections, the extended shapes, the variants and the assemblies; they passed on their first run (MEASURED, above). MEASURED (2026-12-13, `MathTableSharedOffsetTests`): shared and overlapping construction offsets, one shared kern table, and the strictly increasing heights rule; the entries of the distinct offsets are at most the bytes of the table. Also covered (`MathTableSubtableTests`): top accent attachments from a coverage of two ranges, a horizontal construction, overlapping assemblies, and, for time, 30,000 glyphs on one construction of 16,000 variants under a limit of one minute. Planted and caught the same day: the bounds check on the coverage ranges removed, and the assembly parts not counted. NOT covered: overlapping kern tables by a case of their own, a real font (no font file is tracked in the repository), and the Device tables behind a non-zero device offset (only the offset range is checked).

The 51 value records of MathConstants, their place, their byte offset from the start of the table in the fixture, and the value of the closed form:

| place | name | byte offset | closed form |
|---|---|---|---|
| 0 | mathLeading | 18 | 100 |
| 1 | axisHeight | 22 | 103 |
| 2 | accentBaseHeight | 26 | 106 |
| 3 | flattenedAccentBaseHeight | 30 | 109 |
| 4 | subscriptShiftDown | 34 | 112 |
| 5 | subscriptTopMax | 38 | 115 |
| 6 | subscriptBaselineDropMin | 42 | 118 |
| 7 | superscriptShiftUp | 46 | 121 |
| 8 | superscriptShiftUpCramped | 50 | 124 |
| 9 | superscriptBottomMin | 54 | 127 |
| 10 | superscriptBaselineDropMax | 58 | 130 |
| 11 | subSuperscriptGapMin | 62 | 133 |
| 12 | superscriptBottomMaxWithSubscript | 66 | 136 |
| 13 | spaceAfterScript | 70 | 139 |
| 14 | upperLimitGapMin | 74 | 142 |
| 15 | upperLimitBaselineRiseMin | 78 | 145 |
| 16 | lowerLimitGapMin | 82 | 148 |
| 17 | lowerLimitBaselineDropMin | 86 | 151 |
| 18 | stackTopShiftUp | 90 | 154 |
| 19 | stackTopDisplayStyleShiftUp | 94 | 157 |
| 20 | stackBottomShiftDown | 98 | 160 |
| 21 | stackBottomDisplayStyleShiftDown | 102 | 163 |
| 22 | stackGapMin | 106 | 166 |
| 23 | stackDisplayStyleGapMin | 110 | 169 |
| 24 | stretchStackTopShiftUp | 114 | 172 |
| 25 | stretchStackBottomShiftDown | 118 | 175 |
| 26 | stretchStackGapAboveMin | 122 | 178 |
| 27 | stretchStackGapBelowMin | 126 | 181 |
| 28 | fractionNumeratorShiftUp | 130 | 184 |
| 29 | fractionNumeratorDisplayStyleShiftUp | 134 | 187 |
| 30 | fractionDenominatorShiftDown | 138 | 190 |
| 31 | fractionDenominatorDisplayStyleShiftDown | 142 | 193 |
| 32 | fractionNumeratorGapMin | 146 | 196 |
| 33 | fractionNumDisplayStyleGapMin | 150 | 199 |
| 34 | fractionRuleThickness | 154 | 202 |
| 35 | fractionDenominatorGapMin | 158 | 205 |
| 36 | fractionDenomDisplayStyleGapMin | 162 | 208 |
| 37 | skewedFractionHorizontalGap | 166 | 211 |
| 38 | skewedFractionVerticalGap | 170 | 214 |
| 39 | overbarVerticalGap | 174 | 217 |
| 40 | overbarRuleThickness | 178 | 220 |
| 41 | overbarExtraAscender | 182 | 223 |
| 42 | underbarVerticalGap | 186 | 226 |
| 43 | underbarRuleThickness | 190 | 229 |
| 44 | underbarExtraDescender | 194 | 232 |
| 45 | radicalVerticalGap | 198 | 235 |
| 46 | radicalDisplayStyleVerticalGap | 202 | 238 |
| 47 | radicalRuleThickness | 206 | 241 |
| 48 | radicalExtraAscender | 210 | 244 |
| 49 | radicalKernBeforeDegree | 214 | 247 |
| 50 | radicalKernAfterDegree | 218 | 250 |

## 2. The parser of the TeX subset

- **Question:** does the parser accept exactly the documented subset and refuse the rest by name, with a position?
- **Input domain:** a TeX math string; `Sources/MathTypeset/Syntax/MathTypeset.Syntax.Parser.Scanner.swift`. 81 commands are in use in the sources of the consumers (the list of commands in use, 2026-11-24); only `\boxed` and `\textcolor` of them are not known to the parser.
- **Authority today:** hand-written expected trees in 13 parser tests (`Tests/MathTypesetTests/MathParserTests.swift`). There is no written grammar and no reference parser. Issue 4 adds both.
- **Equivalence:** exact on the tree.
- **Failure report:** MEASURED (read in the sources): some mistakes are reported (an unknown command by name, a trailing lone backslash with an empty command name), others are silent: an environment end is not compared with its begin; `&`, `~`, `%` and `#` outside a matrix become literal text; a scaled delimiter given as a dot gives an empty node.
- **Classification:** parsed, a named error, or parsed silently into something else (the silent cases are defects named in issue 4).
- **Negative controls:** none.
- **Parity:** not applicable.
- **Status:** weak. Blocks issues 4, 9.

## 3. The layout rules

- **Question:** does the layout place every box where the TeXbook's rules (Appendix G) and the font constants put it?
- **Input domain:** a parsed tree and the constants of the font; `Sources/MathTypeset/Layout/MathTypeset.Layout.Engine.swift` and `MathTypeset.Layout.Metrics.swift` beside it.
- **Authority today:** 12 layout tests with hand-written numbers. There is no table of the rules, no reference implementation, and no slow exhaustive reference. Issues 5 and 18 add them.
- **Equivalence:** exact on integers, or a tolerance derived and named (issue 6); today the arithmetic is floating point on one path.
- **Failure report:** none: the layout does not report that a rule is missing.
- **Classification:** laid out by a rule, or laid out by a fixed constant where the rule is missing. MEASURED (read in the sources): atom classes and the spacing table exist (slice 1, below); the four styles and their cramped forms exist (slice 2, `Knowledge/math-styles.md`); `\left` and `\right` grow (slice 3, below).
- **Negative controls:** none.
- **Parity:** not applicable.
- **Status:** no answer key. Issues 5, 6, 18 wait for this section; the engine slices 1 to 4 each start by writing their rows here.

### The rows of slice 1: spacing between atoms

- **Classes:** the eight classes of the TeXbook (ordinary, operator, binary, relation, opening, closing, punctuation, inner). Source: the TeXbook, chapter 18; DOCUMENTED, UNVERIFIED against a copy of the book (none was at hand).
- **The table of spaces between two classes:** the 8 by 8 matrix of `Tests/MathTypesetTests/MathSpacingReference.swift`: 64 cells, 8 of them stars (a pair that cannot occur once a binary operator without two operands is an ordinary atom). It was first typed from memory of the TeXbook, page 170; it was then compared with the data of KaTeX, `src/spacingData.js` version 0.16.11, read from the file itself on 2026-11-24 (MEASURED by reading: a fetch of `https://cdn.jsdelivr.net/npm/katex@0.16.11/src/spacingData.js`), kept as data in `MathSpacingKaTeXData.swift` in KaTeX's own form (a table for the display and text styles, a table of the pairs that keep their space in the script styles); the two forms are compared by `matrixAgreesWithKaTeX`, 64 cells by 2 style groups. ONE CELL DIFFERED: a punctuation atom followed by a relation: KaTeX gives a thick space (5 mu), my memory of the book a thin space (3 mu). A reviewer who remembered the same as I did named it, and the question was then decided by the primary source: the 64 digits of `math_spacing` in Knuth's `tex.web` (read on 2026-11-24 from the file of the CTAN archive, section on typesetting math formulas; the digits are kept as data in `MathSpacingTeXWebData.swift`, none of the text around them is copied). In that string the punctuation row is `11*11111`: punctuation then relation is a conditional thin space (3 mu, display and text styles only). So KaTeX deviates from TeX in this one cell (DOCUMENTED by the source of the program), the matrix and the code follow `tex.web`, `matrixEqualsTeXWeb` compares all 64 cells with the digits, and `katexDiffersInOneCell` pins KaTeX's deviation as the only difference. The printed page of the book was not compared (`tex.web` is the program; that the printed table is the same is UNVERIFIED here).
- **The conditional entries:** an entry is only in the display and text styles (the book prints it in parentheses): the matrix carries a flag; KaTeX has it as a second table for the script styles; the two are compared.
- **The rules that cancel a binary operator** (rules 5 and 6 of Appendix G): a binary operator is an ordinary atom after nothing, or after a binary operator, an operator, a relation, an opening or a punctuation atom; and before nothing, or before a relation, a closing or a punctuation atom. Source: the vendored KaTeX file `docs/research/tex-math-web/references/katex/buildHTML.ts` of the TileDown repository states them as two sets (read, MEASURED): `binLeftCanceller` and `binRightCanceller`; the slow loop of `MathSpacingReference.cancelled` follows them.
- **The unit:** 1 mu = 1/18 em of the font size of the style. DERIVED, not stated by any source read: the operator dictionary of MathML Core (candidate recommendation of 24 June 2025, appendix B.1) has the spaces 0.1666..., 0.2222... and 0.2777... em for its categories C, B and A, which are 3, 4 and 5 over 18; the specification does not use the word mu nor relate spacing to the TeX classes (a fetch of about two thirds of the page, read verbatim). The quad of the TeX font is not in the OpenType MATH table; this is a named choice.
- **The test:** every sequence of up to 4 atoms over the 8 classes (4,680 sequences) is written as a formula, laid out in the text style and in the display style, and its width must equal the sum of the widths of its atoms laid out alone plus the space of the table (tolerance 1e-9, derived in the test). The same check runs for the content of a script (the conditional entries absent), and the code's rule equals the matrix cell by cell in `ruleEqualsMatrix` (all 64 cells in both style groups). The four styles are checked in `MathStyleCascadeTests`; here the content of a script and the limits of a big operator are laid out in "script" (no conditional space), and so are the parts of a fraction in a line of text.
- **Symbols with no class:** a symbol of the parser's table has a class typed in `Sources/MathTypeset/Layout/MathTypeset.Layout.AtomClass.swift`; a symbol of plain ASCII text (the functions and every `\operatorname`) is an operator, as in TeX; any other symbol is reported by name and never guessed. Cross-check of the typed sets for binary operators, relations and punctuation against the sets of the vendored `_mathtext.py` of matplotlib: read by an independent reviewer (no conflict found), not by the author. A character typed as Unicode (`≤`, `∈`, `×`) has the class of the command of the same character. Limits, named: `\frac` is one ordinary atom (LaTeX braces it), not inner; sized delimiters (`\big`) are classed by character, not by the l, r or m of their command.
- **Groups:** a braced group or `\text{...}` is one ordinary atom whatever it holds (`1{,}5`, `{-}`, `\text{=}` carry no space), as TeX does; a `\text{ }` of only spaces is the control space.
- **Where a typed space is kept:** in the ASCII fallback (and for symbols a font does not cover) two symbols drawn as ASCII words keep their typed space when the classes give no space between them, so that `\alpha \beta` is not drawn "alphabeta"; nowhere else.
- **Typed spaces (decision, 2026-11-24):** a space typed in a formula is ignored, as in TeX: the space between atoms comes from their classes, so `a + b` and `a+b` lay out alike (keeping the typed space as well would double the glue and make the result depend on how the author typed). Explicit spacing commands (`\,` `\:` `\;` `\!` `\quad`, the control space) stay as they are. A visible change: documents with typed spaces in math change in the corpus re-baseline.
- **Where slice 2 stands:** the four styles and their cramped forms are built (`MathStyleCascadeTests`, `MathStyleTableTests`, `Knowledge/math-styles.md`).
- **Where slice 1 stands:** the oracle of the spaces was written before the code (first run red: 4,087 of 4,680 sequences differ) and is now green. The tests for groups, Unicode operators, angle delimiters, set braces, limits, the fallback words and the operator names were written AFTER a reviewer and a reading of the corpus pairs with the PDF reader found the cases (the loss of a typeset `\operatorname` formula; the others by reading), so they were not red before their fixes: said here. What a test cannot see: a class chosen wrongly in a table the author typed (the sets of symbols). NOT in the slice (named limits): stretch and shrink of the spaces (natural widths only), line breaking, the `\mathbin`-like macros unless they are among the commands in use, the cramped styles (slice 2), growing delimiters (slice 3).

### The rows of slice 3: growing brackets

- **The size:** sections 706, 762 and 1191 of `tex.web` and the two constants of `plain.tex` (DOCUMENTED, both files read; the book was not at hand). The answers are worked out by hand in `MathDelimiterSizeTests`.
- **The form:** the OpenType specification, "MathVariants table" (DOCUMENTED). The answers are worked out by hand in `MathStretchTests`: the smallest ready form that covers, then an assembly, with the count of its extenders and the overlap of each joint.
- **The place:** the ink of the form is centred on the axis. `MathGlyphBracketTests`, by hand, with a small made-up font.
- **The outlines:** the 4,802 glyphs of Latin Modern Math, compared byte for byte with the reader of TileDown that has drawn them until now (MEASURED once, 2026-12-16, all equal); hostile tables in the tests of `MathTypeset.OpenType.Outlines`.
- **Without the glyphs of a font:** with `Engine.glyphs` unset the answers of `Tests/Torture/expected.txt` hold.
- **Limits, named:** `\middle` is refused; horizontal forms (a wide hat, a brace under a sum) are not chosen; the root sign is still drawn from lines.

## 4. The measurement contract and the output boxes

- **Question:** does a consumer get boxes whose numbers follow from the contract, and plain text that is the formula's text?
- **Input domain:** `MathTypeset.Layout.Box`, `MathTypeset.Layout.Run`, `MathTypeset.Speech.Linearizer`, and the contract in the documentation catalogue.
- **Authority today:** the tests of the layout read boxes; the linearizer has its own section (6). DOCUMENTED: the contract and the README say `baselineOffset` is used for scripts, and MEASURED (read in the sources) the layout never sets it.
- **Equivalence:** exact on box numbers.
- **Failure report:** none.
- **Classification:** not classified.
- **Negative controls:** none.
- **Parity:** not applicable.
- **Status:** weak. The canonical serialization of boxes (issue 10) does not exist yet.

## 5. Determinism and numeric behaviour

- **Question:** are the same formula, font and version laid out to the same bytes on every machine?
- **Input domain:** every formula; the layout is floating point on one path.
- **Authority today:** none: no test compares two runs and no test compares two machines (issue 10).
- **Equivalence:** byte equality of a canonical serialization, once it exists.
- **Failure report:** none.
- **Classification:** not checked.
- **Negative controls:** none.
- **Parity:** the decision of an Apple counterpart waits for a paired release measurement (issue 11).
- **Status:** no answer key.

## 6. The linearizer: the formula as plain text

- **Question:** does the plain text of a parsed tree say the formula it came from?
- **Input domain:** every case of `MathTypeset.Syntax.Node`; `Sources/MathTypeset/Speech/MathTypeset.Speech.Linearizer.swift`.
- **Authority:** hand-written text, one row for every kind of node, in `Tests/MathTypesetTests/MathLinearizerOracleTests.swift`, and the parser tests that read `linearizedText`.
- **Equivalence:** exact on the string.
- **Failure report:** none: the linearizer has no error; a row that differs names its kind.
- **Classification:** linearized. Every kind of node has a row.
- **Negative controls:** MEASURED (planted once by hand and reverted, 2026-12-13): the two parts of a fraction swapped turned the fraction row red, and two parser tests.
- **Parity:** not applicable.
- **Status:** one row per kind. NOT covered: whether the text of a nested formula is unambiguous (a base made of several atoms is bracketed only when its text holds a space); no grammar of the plain text is written.

## 7. The metrics: font constants to layout parameters

- **Question:** does every layout parameter follow from the font's constants, the size and the units per em, or from a fixed fraction of the size where the font gives none?
- **Input domain:** `MathTypeset.Layout.Metrics` with and without constants; `Sources/MathTypeset/Layout/MathTypeset.Layout.Metrics.swift`.
- **Authority:** closed forms in `Tests/MathTypesetTests/MathMetricsOracleTests.swift`: all 24 parameters at size 1000, without a font and with the constants of the table fixture at 1000 units per em. The fixed fractions are the code's own choices written out: no book or font is their source (UNVERIFIED as typography).
- **Equivalence:** a tolerance of 1e-9: each parameter is at most two floating point operations on integers below 2000 and a size of 1000.
- **Failure report:** none: the metrics silently use the fraction.
- **Classification:** from the font, or from a fraction. A constant of zero is taken as the font gives it, except a rule thickness, where zero would remove the bar; a negative constant is read as absent.
- **Negative controls:** MEASURED (planted once by hand and reverted, 2026-12-13): the fraction padding changed from 0.22 to 0.23 turned both metric tables red.
- **Parity:** not applicable.
- **Status:** the mapping is pinned; whether each parameter uses the right constant of the specification is issue 7.

## The check

`Tests/MathTypesetTests/MathOracleDocumentTests.swift` fails when a section lacks one of the nine fields or leaves one empty, when the table of the 51 value records disagrees with the enumeration of the constants in place, name or byte offset, or with the closed form of the fixture.
