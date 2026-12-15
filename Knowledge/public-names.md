# Public names (issue 3)

Status: BUILT on branch `nest-public-api-issue-3` (compiles, 115 tests pass, 2026-12-15); not on main until the consumers move.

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
- Which types become `Sendable` is decided type by type in the same series (the parser, linearizer, layout, byte reader, MATH parser and table are not today).
- `Table.ValueRecord`, `Table.KernRecord` and `Table.Kern` drop the `Math` word, which the package name supplies.
