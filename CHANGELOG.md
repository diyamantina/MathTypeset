# Changelog

All notable changes to MathTypeset are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- **Source breaking: every type is nested under the package name** (issue 3). A type is written
  `MathTypeset.<Area>.<Name>`; the flat names are gone and no alias stays. The old to new table:

  | Old | New |
  |---|---|
  | `MathNode` | `MathTypeset.Syntax.Node` |
  | `MathParser` | `MathTypeset.Syntax.Parser` |
  | `MathParser.ParsedFormula` | `MathTypeset.Syntax.Parser.Formula` |
  | `MathParser.ParseError` | `MathTypeset.Syntax.Parser.Failure` |
  | `MathLayout` | `MathTypeset.Layout.Engine` |
  | `MathLayout.SymbolStyle` | `MathTypeset.Layout.Engine.SymbolStyle` |
  | `MathLayout.LayoutError` | `MathTypeset.Layout.Engine.Failure` |
  | `MathBox` | `MathTypeset.Layout.Box` |
  | `MathRun` | `MathTypeset.Layout.Run` |
  | `MathLayoutElement` | `MathTypeset.Layout.Element` |
  | `MathLayoutMetrics` | `MathTypeset.Layout.Metrics` |
  | `MathColor` | `MathTypeset.Style.Color` |
  | `MathFontStyle`, `MathFontStyle.Variant` | `MathTypeset.Style.Font`, `MathTypeset.Style.Font.Variant` |
  | `MathLinearizer` | `MathTypeset.Speech.Linearizer` |
  | `TrueTypeMathTable` | `MathTypeset.OpenType.Table` |
  | `TrueTypeMathTable.MathValueRecord` | `MathTypeset.OpenType.Table.ValueRecord` |
  | `TrueTypeMathTable.MathKernRecord`, `.MathKern` | `MathTypeset.OpenType.Table.KernRecord`, `.Kern` |
  | `TrueTypeMathTable.Constants`, `.GlyphInfo`, `.Variants`, `.GlyphConstruction`, `.GlyphVariant`, `.GlyphAssembly`, `.GlyphPart`, `.GlyphValueRecord` | the same names under `MathTypeset.OpenType.Table` |
  | `TrueTypeMathTableParser` | `MathTypeset.OpenType.Table.Parser` |
  | `TrueTypeByteReader` | `MathTypeset.OpenType.ByteReader` |
  | `TrueTypeFontError` (was internal) | `MathTypeset.OpenType.Failure`, now public: the public reader and parser throw it |

  The errors are named `Failure` and not `Error`, so that they never collide with `Swift.Error` in a `catch`.
  `scripts/check-package-namespace.sh` refuses a flat public type; the reviewed list is `Knowledge/public-names.md`.
- A MATH constant of zero in a font is now used as zero, where a fraction of the size stood before. A rule thickness
  of zero still draws the fallback bar.
- In display style an operator with limits whose display text is ASCII is drawn at the size of the text. A node built by
  hand as `.symbol(display: "sum", linearized: "sum", isBigOperator: true)` is therefore smaller than before; give it
  the sign (`"\u{2211}"`), as the parser does, for the large one.

- Each part of a formula is set in one of the four styles of TeX, with their cramped forms. The parts of a fraction on a
  line of its own are as large as the text; in a line of text they are smaller than before. What stands under a root keeps
  its size, and scripts have two sizes, however deep they are nested.

- `\left` and `\right` are one node, `MathTypeset.Syntax.Node.delimited`, and the two brackets grow with what stands
  between them, by the rule of TeX. They had the size of the text before. A script of a tall base stands by the height
  of the base. A consumer that switches over `Node` has a new case to handle.

### Added

- The sign of a root in the forms of the font, when the caller sets `MathTypeset.Layout.Engine.glyphs`.
- `\middle` between `\left` and `\right`, once or several times. `MathTypeset.Syntax.Delimited` gains `continuations`: a user of the tree that does not
  read it leaves out what stands after the bracket.
- `\widehat` and `\widetilde` are as wide as what they stand over, in the forms of the font, when the caller sets `MathTypeset.Layout.Engine.glyphs`.
  `MathTypeset.Syntax.Node` gains the case `wideAccent`, so an exhaustive `switch` over it needs one more case.
- Tall brackets in the forms of the font. A caller that sets `MathTypeset.Layout.Engine.glyphs` gets the brackets of
  `\left` and `\right`, of a matrix and of `\big` to `\Bigg` as glyphs named by number
  (`MathTypeset.Layout.Element.glyph`), joined from pieces when no single form is tall enough, with strokes as thick as
  the text asks. Without it, or for a font without such forms, the character is enlarged as before. A consumer that
  switches over `Element` has a new case to handle.
- `MathTypeset.OpenType.Outlines`, which reads the outline of a glyph from the `CFF ` table of a font, and
  `MathTypeset.OpenType.Outline` with the box of its ink.
- 14 more public types are `Sendable`: the formula parser, the linearizer, the byte reader, and the MATH table with its
  parser and its records. Every public type is now `Sendable` but `MathTypeset.Layout.Engine` and
  `MathTypeset.Layout.GlyphSource`, which store the caller's closures: make them for each formula. `Knowledge/public-names.md` lists them all.
- `docs/grammar.md`, the TeX subset the parser reads, held to the parser by a test. A formula whose `\begin` and `\end`
  name different environments is now refused; it was typeset as the first of the two.
- `MathTypeset.Layout.Engine.accentInk`, where the ink of an accent character lies in the face, and `latinModernAccentInk` for Latin
  Modern Math. With it a hat, a tilde, an arrow or a bar stands just above its letter. A hat stood about two thirds of
  an em above an x, into the line above. Without the table the layout is unchanged.
- The commands `\varpi`, `\varrho` and `\varsigma`. A formula that used one did not parse.
- `\boxed` and `\textcolor` with the base colour names of `xcolor`. `MathTypeset.Syntax.Node` gains the cases `boxed` and `colored`,
  and `MathTypeset.Syntax.Parser.Failure` gains `unknownColor`: a consumer that switches over either has new cases to handle.

### Fixed

- On a line of its own, `\lim`, `\max`, `\min`, `\sup` and `\inf` with a limit keep the size of the text. The word was
  drawn as large as a sum sign.
- The bar of a root reaches the end of what is under it. It was too short by the gap after the root sign.
- A formula nested thousands deep overflowed the stack and ended the program. The parser now refuses more than
  `MathTypeset.Syntax.Parser.maximumNesting` (50) levels with `Failure.nestingTooDeep`. Code that switches over every
  `Failure` of the parser needs the new case.
- Braces inside `\text{...}` were refused. They now group and are not drawn, and `\{` and `\}` are the braces.
- A small malformed font could make the MATH table reader build very large arrays, because many glyphs may name
  overlapping constructions. Each offset is now read once, and a table whose constructions and kern tables hold more
  entries than it has bytes is refused (`constructions and kern tables overlap`).
- `\vec` draws a small arrow over the letter. It drew a greater-than sign. A font without the arrow, and the ASCII
  fallback, keep the greater-than sign.
- The plain text of a formula brackets a base of several atoms: `{a+b}^2` is now `(a+b)^{2}`, where it read `a+b^{2}`,
  the same as `a+b^2`. A base already inside its own fences is not bracketed again.

### Changed

- A formula is drawn with TeX's glyphs: a variable is math italic, a typed `-` is the minus sign, and lowercase Greek
  and the partial sign are italic. Digits, uppercase Greek, function and operator names and the content of `\text` stay
  upright. Only the drawn glyph changes; atom classes, spacing rules and the linearized text keep the typed characters.
  A font that lacks the glyph, and the ASCII fallback, draw as before. The italic correction of a letter is not applied.
- New for a consumer that draws or reads a formula itself: `MathTypeset.Layout.Engine.drawnText(forTyped:)`,
  `drawnText(forSymbol:linearized:)` and `MathTypeset.Layout.Engine.readingText(ofDrawn:)`, which turns an italic letter back into the
  typed one.
- **Source breaking:** `MathTypeset.Syntax.Node` has a new case, `upright`, for the content of `\text`. A consumer that switches over
  every case must handle it.

## [0.8.0] - 2026-11-25

### Changed

- Layout follows the TeX atom classes and the space between atoms (relations, binary operators, punctuation, operator
  names, groups), written against an oracle first. An operator name written by the author is an operator.

### Fixed

- The pre-push hook unsets the variables git exports, so a cold worktree builds its packages.

## [0.7.0] - 2026-06-28

### Added

- LaTeX command coverage for constructs that previously fell back to raw source:
  the sized-delimiter family `\bigl \bigr \Bigl \Bigr \biggl \biggr \Biggl \Biggr`
  (only the symmetric `\big \Big \bigg \Bigg` were recognized before), the
  `\text{...}` command for upright literal text, and `\le` / `\ge` as aliases of
  `\leq` / `\geq`.

### Changed

- License changed from MIT to AGPL-3.0. MathTypeset is now dual licensed:
  AGPL-3.0 for open-source use, with a commercial license available for
  closed-source or otherwise AGPL-incompatible use (see `COMMERCIAL.md`).
  Versions published before this change remain available under their original
  MIT terms.

## [0.6.0]

### Added

- TeX horizontal spacing commands. New `MathNode.space(em:)` node, with the
  parser mapping `\quad` (1 em), `\qquad` (2 em), `\,` (thin), `\:` (medium),
  `\;` (thick), `\!` (negative thin), and `\ ` (control space) to em multiples.
  Layout draws nothing and only advances (or retreats) the cursor; the
  linearizer emits a single space. Previously these commands threw
  `unsupportedControlWord`, forcing the whole formula to a visible-source
  fallback in consumers. Additive.

## [0.5.0]

### Added

- `MathLayout.SymbolStyle.unicodeWhereCovered` plus a `symbolCoverage` closure on
  `MathLayout`. Each math symbol draws its Unicode glyph when the consumer's font
  covers it and the ASCII transliteration otherwise, decided per symbol by the
  closure. The engine stays font-program-free: the consumer owns the coverage
  lookup, exactly as it owns `measureText`. A font with full math coverage then
  behaves like `.unicode`, a base-14 font like `.asciiFallback`, and a partial
  font gets real glyphs where it can and a readable fallback where it cannot.
  Additive: `.unicode` and `.asciiFallback` are unchanged.

## [0.4.0]

### Changed

- The radical sign (`\\sqrt`) is now drawn as two **scaling vector strokes**
  instead of a fixed glyph, so it grows with the radicand height and its
  up-stroke meets the vinculum. Fixes the detached small-sign look on tall
  radicands.

### Added

- `MathLayoutElement.line(x1:y1:x2:y2:thickness:color:)`: a stroked segment for
  shapes a rule cannot express (the diagonal radical strokes), in the same
  baseline-relative +y-up space as the other elements.

### Breaking

- `MathLayoutElement` has a new `.line` case. Consumers that `switch` over it
  exhaustively must add a branch that strokes a line between the two points.

## [0.3.0]

### Changed

- Symbol commands now carry their **Unicode glyph** as the drawn `display`
  (`\\sum` -> ∑, `\\sqrt` -> √, `\\pm` -> ±, `\\leq` -> ≤, `\\infty` -> ∞, Greek letters, and
  the common operators, relations, and arrows) instead of an ASCII command word.
  The ASCII transliteration is retained as `linearized` (accessibility /
  extraction text) and is selectable at draw time.

### Added

- `MathLayout.SymbolStyle` (`.unicode` default, `.asciiFallback`) chooses whether
  runs draw the Unicode glyph or the ASCII transliteration, so a consumer whose
  font cannot draw math glyphs (e.g. a PDF base-14 profile) can opt into the
  fallback. The layout algorithm is unchanged; only the run text differs.

## [0.2.3]

### Added

- Add `TrueTypeByteReader.bytes(at:count:)` for bounds-checked N-byte / sub-slice
  reads (throws on overflow), for consumers walking variable-length structures
  such as CFF `INDEX` data.

## [0.2.2]

### Added

- Make `TrueTypeByteReader` public (bounds-checked big-endian accessors,
  plus `uint8(at:)`) so consumers parsing their own font tables can reuse it.

## [0.2.1]

### Added

- Make `MathLinearizer` public so consumers can linearize an arbitrary `MathNode`
  to readable text (for ActualText / accessibility), not only via the parser.

## [0.2.0]

### Added

- Make the full `TrueTypeMathTable` public and constructible (glyph info,
  variants, kerns, assemblies, and their records), not just `.constants`, so
  consumers that parse fonts themselves can inspect and build the table. Purely
  additive; no breaking changes.
- Exclude `.build` from SwiftLint at the repo root.

## [0.1.1]

### Fixed

- Move `Package.swift` to the repository root (from `Packages/`) so the package
  can be consumed as a SwiftPM git dependency. SwiftPM resolves the manifest
  only at the repo root, so `0.1.0` could not be depended on.

## [0.1.0]

### Added

- TeX-math subset parser (`MathParser`) covering fractions, radicals, scripts,
  accents, matrices and cases, big operators with limits, fixed and scaling
  delimiters, `operatorname`, and an extended symbol set, producing a `MathNode`
  AST and a linearized text form.
- Box-and-glue layout (`MathLayout`) producing a backend-neutral `MathBox` of
  positioned `MathRun` and rule elements, with point-space geometry.
- OpenType `MATH` table reader (`TrueTypeMathTableParser` -> `TrueTypeMathTable`)
  and metrics derived from it (`MathLayoutMetrics.openType`), with sensible
  defaults when no table is present.
- Neutral value types `MathRun`, `MathFontStyle` (extensible variants plus an
  optional opaque font id), and `MathColor`.
- Font measurement is injected through a `measureText` closure, so the package
  has no font, PDF, or platform dependency.
- macOS and Linux CI; parser and layout test suites.
