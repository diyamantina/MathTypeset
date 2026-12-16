# MathTypeset

[![Style and namespacing](https://codeberg.org/MarkdownPdfHQ/MathTypeset/actions/workflows/style.yml/badge.svg)](https://codeberg.org/MarkdownPdfHQ/MathTypeset/actions/workflows/style.yml)
[![Swift macOS](https://codeberg.org/MarkdownPdfHQ/MathTypeset/actions/workflows/swift-macos.yml/badge.svg)](https://codeberg.org/MarkdownPdfHQ/MathTypeset/actions/workflows/swift-macos.yml)
[![Swift Linux](https://codeberg.org/MarkdownPdfHQ/MathTypeset/actions/workflows/swift-linux.yml/badge.svg)](https://codeberg.org/MarkdownPdfHQ/MathTypeset/actions/workflows/swift-linux.yml)
[![License: AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-blue.svg)](LICENSE)

A small, dependency-free Swift package that typesets a TeX-math subset into a
neutral, positioned layout. It parses `\frac`, `\sqrt`, scripts, accents,
matrices, big operators, scaling and fixed delimiters, and an extended symbol
set, then lays them out with a box-and-glue engine driven by an OpenType `MATH`
table. The result is a backend-neutral `MathTypeset.Layout.Box` that any consumer can emit to
PDF, SVG, or MathML.

The engine is extracted from the
[MarkdownPDF](https://codeberg.org/MarkdownPdfHQ/MarkdownPDF) renderer so it can be
shared with other projects without duplicating the layout and metrics work.

- Pure Swift, only `Foundation`. No PDF, AppKit, CoreGraphics, UIKit, or C
  libraries.
- Builds and tests on macOS and Linux.
- The package never renders pixels and never reads glyph outlines or `hmtx`
  advances. Font measurement and emission are the consumer's job.

## Install

```swift
.package(url: "https://codeberg.org/MarkdownPdfHQ/MathTypeset.git", from: "0.7.0"),
```

```swift
.target(name: "YourTarget", dependencies: ["MathTypeset"]),
```

## Usage

```swift
import MathTypeset

// 1. Parse a formula.
let parsed = try MathTypeset.Syntax.Parser().parse(#"\frac{-b \pm \sqrt{b^2 - 4ac}}{2a}"#)

// 2. Build metrics from the font's OpenType MATH table.
let table = try MathTypeset.OpenType.Table.Parser(bytes: mathTableBytes, numGlyphs: numGlyphs).parse()
let metrics = MathTypeset.Layout.Metrics.openType(constants: table.constants, unitsPerEm: unitsPerEm)

// 3. Lay it out. `measureText` is your font measurement (see the contract).
let layout = MathTypeset.Layout.Engine(
    font: .regular,
    color: .black,
    measureText: { run in myAdvanceWidth(of: run.text, at: run.size) },
    metrics: metrics,
)
let box = try layout.layout(parsed.root, size: 11, displayStyle: true)

// 4. Emit. Walk box.elements and draw each in your backend.
for element in box.elements {
    switch element {
    case let .text(run, x, y):
        draw(run.text, at: (x, y), size: run.size, color: run.color)
    case let .rule(x, y, width, height, color):
        fillRect(x: x, y: y, width: width, height: height, color: color)
    }
}
```

## The measurement contract

This is load-bearing. The layout never measures glyphs itself; it calls your
`measureText` closure and trusts the result. For the layout and the MATH-table
metrics to agree:

- `measureText(run)` returns the **advance width of `run.text`, set in `run.font`
  at `run.size`, in typographic points** (the same space `run.size` is in).
- `MathTypeset.Layout.Metrics.openType(constants:unitsPerEm:)` must be given the
  `unitsPerEm` of the **same font** you measure against, so the MATH constants
  (font units) normalize to the same point space your advances use.
- The resulting `MathTypeset.Layout.Box` (`width`, `height`, `depth`) and every element
  coordinate are in **points at the formula's base size**. Emit at those
  coordinates directly; do not rescale.

If you measure with one font but pass another font's `unitsPerEm`, or measure in
a different unit than `run.size`, advances and metrics will disagree and the
output will drift. Measure and feed metrics from one font artifact.

`baselineOffset` on a `MathTypeset.Layout.Run` shifts that run vertically from the run's
baseline (used for scripts). `MathTypeset.Layout.Box.depth` is the extent below the baseline,
useful for baseline-aligning inline math.

## Public surface

- `MathTypeset.Syntax.Parser().parse(_:) -> MathTypeset.Syntax.Parser.Formula` (`.root: MathTypeset.Syntax.Node`)
- `MathTypeset.Syntax.Node` (the AST)
- `MathTypeset.Layout.Engine(font:color:measureText:metrics:).layout(_:size:displayStyle:) -> MathTypeset.Layout.Box`
- `MathTypeset.Layout.Box`, `MathTypeset.Layout.Element` (`.text(run:x:y:)` / `.glyph(glyph:x:y:)` /
  `.rule(...)` / `.line(...)`)
- `MathTypeset.Layout.Run`, `MathTypeset.Style.Font`, `MathTypeset.Style.Color`
- `MathTypeset.Layout.Metrics.openType(constants:unitsPerEm:)` and `.default`
- `MathTypeset.OpenType.Table.Parser(bytes:numGlyphs:).parse() -> MathTypeset.OpenType.Table`
  (`.constants`, `.variants`)
- `MathTypeset.Layout.GlyphSource`, set as `engine.glyphs`, for tall brackets in the forms of the font, and
  `MathTypeset.OpenType.Outlines(cff:)`, which reads the outlines and boxes of its glyphs

### Tall brackets

A font with a MATH table has tall forms of its brackets. They have no character, only a glyph number, so the engine
asks for what it needs about them: the `variants` of the table, the glyph of a character, the advance of a glyph and the
box of its ink, all in font units. It answers with `.glyph` elements. Each is a whole bracket: fill the outlines of all its `parts` as one shape,
because pieces painted one by one show their joints. Leave
`glyphs` unset and no such element appears: a tall bracket is then the enlarged character.

## License

MathTypeset is dual licensed as [AGPL-3.0](LICENSE) / commercial.

The AGPL is a free, open-source license, but that does not mean the software is
free of obligations. It is a copyleft license: any derivative work, including
software or a network service that incorporates MathTypeset, must also be
released under the AGPL-3.0 with its complete corresponding source. If you are
building something that cannot comply with the AGPL terms, a
[commercial license](COMMERCIAL.md) is available that exempts you from them.

See [COMMERCIAL.md](COMMERCIAL.md) for commercial licensing.
