@testable import MathTypeset
import Testing

/// The wide hat and the wide tilde in the forms of the font. The numbers are worked out by hand.
///
/// The text is 10 units large and a letter 5 units wide, so a font unit is a hundredth. The made-up font has an ordinary hat (glyph 30) and wide ones
/// of 600, 900 and 1500 units (31, 32, 33), all with their ink from 570 to 750 above the baseline.
@Suite("Wide accents in the forms of the font")
struct MathWideAccentTests {
    private typealias Table = MathTypeset.OpenType.Table
    private static let widths: [UInt16: Double] = [30: 365, 31: 600, 32: 900, 33: 1500]

    private static func source() -> MathTypeset.Layout.GlyphSource {
        .init(
            unitsPerEm: 1000,
            variants: .init(
                minConnectorOverlap: 20,
                verticalConstructions: [],
                horizontalConstructions: [
                    .init(glyphID: 30, assembly: nil, variants: widths.sorted { $0.key < $1.key }.map {
                        .init(glyphID: $0.key, advanceMeasurement: UInt16($0.value) + 1)
                    }),
                ],
            ),
            glyphID: { $0 == "\u{302}" ? 30 : nil },
            advance: { widths[$0] },
            bounds: { glyph in widths[glyph].map { .init(minX: 0, minY: 570, maxX: $0, maxY: 750) } },
        )
    }

    private func box(_ formula: String, source: MathTypeset.Layout.GlyphSource? = source()) throws -> MathTypeset.Layout.Box {
        var engine = MathTypeset.Layout.Engine(
            font: .regular,
            color: .black,
            measureText: { Double($0.text.count) * $0.size * 0.5 },
            metrics: .openType(constants: MathMetricsOracleTests.constants(), unitsPerEm: 1000),
        )
        engine.glyphs = source
        return try engine.layout(MathTypeset.Syntax.Parser().parse(formula).root, size: 10, displayStyle: true)
    }

    private func sign(_ box: MathTypeset.Layout.Box) -> (id: UInt16, x: Double, y: Double)? {
        for case let .glyph(glyph, x, y) in box.elements {
            return glyph.parts.first.map { ($0.glyphID, x, y) }
        }
        return nil
    }

    @Test("the widest form no wider than the letters, in the middle over them", arguments: [
        (#"\widehat{AB}"#, 32, 0.5), (#"\widehat{ABC}"#, 33, 0), (#"\widehat{ABCD}"#, 33, 2.5),
    ])
    func widest(formula: String, glyph: UInt16, x: Double) throws {
        let letters = try box(String(formula.dropFirst(8)))
        let whole = try box(formula)
        let drawn = try #require(sign(whole))
        #expect(drawn.id == glyph)
        #expect(abs(drawn.x - x) < 1e-9)
        // The ink begins 0.8 above the letters and is 1.8 high.
        #expect(abs(drawn.y - (letters.height + 0.8 - 5.7)) < 1e-9)
        #expect(abs(whole.height - (letters.height + 2.6)) < 1e-9)
        #expect(whole.width == letters.width)
    }

    @Test("over one narrow letter, and without the glyphs of a font, it is the ordinary sign")
    func ordinary() throws {
        #expect(try box(#"\widehat{x}"#) == box(#"\hat{x}"#))
        #expect(try box(#"\widehat{AB}"#, source: nil) == box(#"\hat{AB}"#, source: nil))
        #expect(try box(#"\widetilde{AB}"#) == box(#"\tilde{AB}"#))
        #expect(try sign(box(#"\hat{AB}"#)) == nil)
    }

    @Test("it is spoken as before")
    func spoken() throws {
        for (wide, plain) in [(#"\widehat{AB}"#, #"\hat{AB}"#), (#"\widetilde{x}"#, #"\tilde{x}"#)] {
            let parser = MathTypeset.Syntax.Parser()
            #expect(try parser.parse(wide).linearizedText == parser.parse(plain).linearizedText)
        }
    }
}
