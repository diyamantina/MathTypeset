# ``MathTypesetDocumentation``

@Metadata {
    @DisplayName("MathTypeset")
}

A small, dependency-free Swift package that typesets a TeX-math subset into a
neutral, positioned layout.

## Overview

MathTypeset parses `\frac`, `\sqrt`, scripts, accents, matrices, big operators,
scaling and fixed delimiters, and an extended symbol set, then lays them out
with a box-and-glue engine driven by an OpenType `MATH` table. The result is a
backend-neutral `MathTypeset.Layout.Box` that any consumer can emit to PDF, SVG, or MathML.

The engine is extracted from the
[MarkdownPDF](https://codeberg.org/MarkdownPdfHQ/MarkdownPDF) renderer so it
can be shared with other projects without duplicating the layout and metrics
work.

- Pure Swift, only `Foundation`. No PDF, AppKit, CoreGraphics, UIKit, or C
  libraries.
- Builds and tests on macOS and Linux.
- The package never renders pixels and never reads glyph outlines or `hmtx`
  advances. Font measurement and emission are the consumer's job; see
  <doc:MeasurementContract>.

## The pipeline

A formula travels four stages, described in <doc:Design>:

1. **Parse**: `MathTypeset.Syntax.Parser` turns a TeX-math string into a `MathTypeset.Syntax.Node` tree and
   a linearized ASCII reading for accessibility.
2. **Metrics**: `MathTypeset.OpenType.Table.Parser` reads the font's OpenType `MATH`
   table; `MathTypeset.Layout.Metrics.openType(constants:unitsPerEm:)` normalizes its
   constants into point space.
3. **Layout**: `MathTypeset.Layout.Engine` positions every run, rule, and stroke with a
   box-and-glue pass, returning a `MathTypeset.Layout.Box`.
4. **Emit**: the consumer walks `MathTypeset.Layout.Box.elements` and draws each `.text`,
   `.rule`, and `.line` element in its own backend.

## Public surface

- `MathTypeset.Syntax.Parser().parse(_:)` returning a parsed formula with its `MathTypeset.Syntax.Node` root
- `MathTypeset.Layout.Engine(font:color:measureText:metrics:).layout(_:size:displayStyle:)`
- `MathTypeset.Layout.Box`, `MathTypeset.Layout.Element`, `MathTypeset.Layout.Run`, `MathTypeset.Style.Font`, `MathTypeset.Style.Color`
- `MathTypeset.Layout.Metrics.openType(constants:unitsPerEm:)` and `.default`
- `MathTypeset.OpenType.Table.Parser(bytes:numGlyphs:).parse()` returning a
  `MathTypeset.OpenType.Table`

## Topics

### Design

- <doc:Design>
- <doc:MeasurementContract>
