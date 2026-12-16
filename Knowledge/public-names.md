# Public names (issue 3)

Status: on main since 2026-12-15, and both consumers follow it.

The rule: every type, public or not, is `MathTypeset.<Area>.<Name>`, each area a caseless enum, one type per file named after the full nested name, the folder mirrors the area, no word repeated that a parent supplies.

## Areas

| Area | Folder | Holds |
|---|---|---|
| `Syntax` | `Sources/MathTypeset/Syntax/` | the formula tree and the parser that reads TeX into it |
| `Layout` | `Sources/MathTypeset/Layout/` | boxes, runs, elements and metrics the layout produces, and the layout itself |
| `Style` | `Sources/MathTypeset/Style/` | colour and font style of a run |
| `Speech` | `Sources/MathTypeset/Speech/` | the spoken (linear) form of a formula |
| `OpenType` | `Sources/MathTypeset/OpenType/` | the reader of the font's MATH table |

## Old to new

| Old | New | Access |
|---|---|---|
| `MathNode` | `MathTypeset.Syntax.Node` | public |
| `MathParser` | `MathTypeset.Syntax.Parser` | public |
| `MathParser.ParsedFormula` | `MathTypeset.Syntax.Parser.Formula` | public |
| `MathParser.ParseError` | `MathTypeset.Syntax.Parser.Failure` | public |
| `MathParser.Scanner` | `MathTypeset.Syntax.Parser.Scanner` | internal |
| `MathLayout` | `MathTypeset.Layout.Engine` | public |
| `MathLayout.SymbolStyle` | `MathTypeset.Layout.Engine.SymbolStyle` | public |
| `MathLayout.LayoutError` | `MathTypeset.Layout.Engine.Failure` | public |
| `MathBox` | `MathTypeset.Layout.Box` | public |
| `MathRun` | `MathTypeset.Layout.Run` | public |
| `MathLayoutElement` | `MathTypeset.Layout.Element` | public |
| `MathLayoutMetrics` | `MathTypeset.Layout.Metrics` | public |
| `MathAtomClass` | `MathTypeset.Layout.AtomClass` | internal |
| `MathSpacing` | `MathTypeset.Layout.Spacing` | internal |
| `MathColor` | `MathTypeset.Style.Color` | public |
| `MathFontStyle` | `MathTypeset.Style.Font` | public |
| `MathFontStyle.Variant` | `MathTypeset.Style.Font.Variant` | public |
| `MathLinearizer` | `MathTypeset.Speech.Linearizer` | public |
| `TrueTypeMathTable` | `MathTypeset.OpenType.Table` | public |
| `TrueTypeMathTable.MathValueRecord` | `MathTypeset.OpenType.Table.ValueRecord` | public |
| `TrueTypeMathTable.Constants` | `MathTypeset.OpenType.Table.Constants` | public |
| `TrueTypeMathTable.Constants.ValueName` | `MathTypeset.OpenType.Table.Constants.ValueName` | public |
| `TrueTypeMathTable.GlyphValueRecord` | `MathTypeset.OpenType.Table.GlyphValueRecord` | public |
| `TrueTypeMathTable.GlyphInfo` | `MathTypeset.OpenType.Table.GlyphInfo` | public |
| `TrueTypeMathTable.MathKernRecord` | `MathTypeset.OpenType.Table.KernRecord` | public |
| `TrueTypeMathTable.MathKern` | `MathTypeset.OpenType.Table.Kern` | public |
| `TrueTypeMathTable.Variants` | `MathTypeset.OpenType.Table.Variants` | public |
| `TrueTypeMathTable.GlyphConstruction` | `MathTypeset.OpenType.Table.GlyphConstruction` | public |
| `TrueTypeMathTable.GlyphVariant` | `MathTypeset.OpenType.Table.GlyphVariant` | public |
| `TrueTypeMathTable.GlyphAssembly` | `MathTypeset.OpenType.Table.GlyphAssembly` | public |
| `TrueTypeMathTable.GlyphPart` | `MathTypeset.OpenType.Table.GlyphPart` | public |
| `TrueTypeMathTableParser` | `MathTypeset.OpenType.Table.Parser` | public |
| `TrueTypeMathTableParser.SeenOffsets` | `MathTypeset.OpenType.Table.Parser.SeenOffsets` | internal |
| `TrueTypeByteReader` | `MathTypeset.OpenType.ByteReader` | public |
| `TrueTypeFontError` | `MathTypeset.OpenType.Failure` | internal today, becomes public (the public parser and reader throw it, and a consumer cannot name it) |

`Failure` is used and not `Error`, so the name never collides with `Swift.Error` in a `catch`.

## Measured and open points

- MEASURED (build and tests of this package, 2026-12-15): the root `MathTypeset` has the same name as the module, and `MathTypeset.Syntax.Node` resolves inside the package and in its tests (`@testable import MathTypeset`) with no module of its own for the root. UNVERIFIED for a consuming package: MarkdownPDF needed a root module (`MarkdownPDFNamespace`) for its own name; this is measured again when the first consumer builds against the branch.
- Which types are `Sendable`: decided on 2026-12-16, see the section below.
- `Table.ValueRecord`, `Table.KernRecord` and `Table.Kern` drop the `Math` word, which the package name supplies.

## Sendable

Decided on 2026-12-16. A type whose stored properties are plain values is `Sendable`: it costs a caller nothing, and a caller that renders on several tasks may share it. The compiler holds each yes, and a public type without a row here fails `MathSendableTests`. The namespaces hold no values and are not listed.

| Type | Sendable |
|---|---|
| `MathTypeset.Syntax.Node` | yes |
| `MathTypeset.Syntax.Delimited` | yes |
| `MathTypeset.Syntax.Parser` | yes |
| `MathTypeset.Syntax.Parser.Formula` | yes |
| `MathTypeset.Syntax.Parser.Failure` | yes |
| `MathTypeset.Layout.Box` | yes |
| `MathTypeset.Layout.Run` | yes |
| `MathTypeset.Layout.Glyph` | yes |
| `MathTypeset.Layout.Glyph.Part` | yes |
| `MathTypeset.Layout.GlyphSource` | no: it stores the caller's closures `glyphID`, `advance` and `bounds` |
| `MathTypeset.Layout.Element` | yes |
| `MathTypeset.Layout.Metrics` | yes |
| `MathTypeset.Layout.Engine` | no: it stores the caller's closures `measureText` and `symbolCoverage` |
| `MathTypeset.Layout.Engine.SymbolStyle` | yes |
| `MathTypeset.Layout.Engine.Failure` | yes |
| `MathTypeset.Style.Color` | yes |
| `MathTypeset.Style.Font` | yes |
| `MathTypeset.Style.Font.Variant` | yes |
| `MathTypeset.Speech.Linearizer` | yes |
| `MathTypeset.OpenType.ByteReader` | yes |
| `MathTypeset.OpenType.Failure` | yes |
| `MathTypeset.OpenType.Table` | yes |
| `MathTypeset.OpenType.Table.Parser` | yes |
| `MathTypeset.OpenType.Table.Constants` | yes |
| `MathTypeset.OpenType.Table.Constants.ValueName` | yes |
| `MathTypeset.OpenType.Table.ValueRecord` | yes |
| `MathTypeset.OpenType.Table.GlyphValueRecord` | yes |
| `MathTypeset.OpenType.Table.GlyphInfo` | yes |
| `MathTypeset.OpenType.Table.KernRecord` | yes |
| `MathTypeset.OpenType.Table.Kern` | yes |
| `MathTypeset.OpenType.Table.Variants` | yes |
| `MathTypeset.OpenType.Table.GlyphConstruction` | yes |
| `MathTypeset.OpenType.Table.GlyphVariant` | yes |
| `MathTypeset.OpenType.Table.GlyphAssembly` | yes |
| `MathTypeset.OpenType.Table.GlyphPart` | yes |
| `MathTypeset.OpenType.Outlines` | yes |
| `MathTypeset.OpenType.Outline` | yes |
| `MathTypeset.OpenType.Outline.Element` | yes |
| `MathTypeset.OpenType.Outline.Point` | yes |
| `MathTypeset.OpenType.Outline.Bounds` | yes |

Why the engine is not, on purpose:

- MEASURED (2026-12-16, tried and undone): with both closures `@Sendable`, MarkdownPDF `6ec5ef8` stops compiling at three places in `MarkdownPDF.Render.Engine.swift`, where the closures capture its own layout, which is not `Sendable`.
- DERIVED: an engine is a value made for one formula, so a task makes its own. What goes in and comes out (`Node`, `Metrics`, `Box`) is `Sendable`.
- DERIVED: after 1.0 the closures cannot become `@Sendable` without breaking callers. A `Sendable` engine can still be added then as a second type beside this one.
