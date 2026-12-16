@testable import MathTypeset
import Testing

/// Brackets drawn with the font's own forms. Written before the code; the numbers are worked out by hand.
///
/// The text is 10 units large, so a font unit is a hundredth. The made-up font has ready parentheses of 1000, 1200 and 1800
/// units around a middle at 250, and pieces of 500, 400 and 500. The axis is at 1.03, as in `MathDelimiterSizeTests`.
@Suite("Brackets drawn with the forms of the font")
struct MathGlyphBracketTests {
    private typealias Table = MathTypeset.OpenType.Table

    private static let glyphs: [Character: UInt16] = ["(": 1, ")": 1, "\u{27E8}": 20, "\u{27E9}": 20]
    private static let bounds: [UInt16: ClosedRange<Double>] = [
        1: -250 ... 750, 2: -350 ... 850, 3: -650 ... 1150, 10: 0 ... 500, 11: 0 ... 400, 12: 0 ... 500, 20: -250 ... 750,
    ]

    private static func source(knowsBounds: Bool = true) -> MathTypeset.Layout.GlyphSource {
        let parts: [Table.GlyphPart] = [
            .init(glyphID: 10, startConnectorLength: 0, endConnectorLength: 100, fullAdvance: 500, partFlags: 0),
            .init(glyphID: 11, startConnectorLength: 100, endConnectorLength: 100, fullAdvance: 400, partFlags: 1),
            .init(glyphID: 12, startConnectorLength: 100, endConnectorLength: 0, fullAdvance: 500, partFlags: 0),
        ]
        let ready: [Table.GlyphVariant] = [(1, 1000), (2, 1200), (3, 1800)].map { .init(glyphID: $0.0, advanceMeasurement: $0.1) }
        return .init(
            unitsPerEm: 1000,
            variants: .init(
                minConnectorOverlap: 20,
                verticalConstructions: [
                    .init(glyphID: 1, assembly: .init(italicsCorrection: .init(value: 0, deviceOffset: 0), parts: parts), variants: ready),
                    .init(glyphID: 20, assembly: nil, variants: [.init(glyphID: 20, advanceMeasurement: 1000)]),
                ],
                horizontalConstructions: [],
            ),
            glyphID: { glyphs[$0] },
            advance: { $0 < 10 ? 400 : 800 },
            bounds: { glyph in
                knowsBounds ? bounds[glyph].map { .init(minX: 0, minY: $0.lowerBound, maxX: 300, maxY: $0.upperBound) } : nil
            },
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

    private func brackets(_ box: MathTypeset.Layout.Box) -> [String] {
        box.elements.compactMap { element in
            if case let .glyph(glyph, _, _) = element {
                glyph.text
            } else {
                nil
            }
        }
    }

    private func drawn(_ box: MathTypeset.Layout.Box) -> [(id: UInt16, x: Double, y: Double)] {
        box.elements.flatMap { element -> [(id: UInt16, x: Double, y: Double)] in
            if case let .glyph(glyph, x, y) = element {
                glyph.parts.map { ($0.glyphID, x + $0.x, y + $0.y) }
            } else {
                []
            }
        }
    }

    private func texts(_ box: MathTypeset.Layout.Box) -> [String] {
        box.elements.compactMap { element in
            if case let .text(run, _, _) = element {
                run.text
            } else {
                nil
            }
        }
    }

    /// The wanted height is 22.50698 (`MathDelimiterSizeTests`), 2250.698 units. Four extenders reach 2500; the 249.302 too many
    /// are shared by five joints, so each overlaps by 69.8604 and the pieces stand at 0, 430.1396, 760.2792, 1090.4188,
    /// 1420.5584 and 1750.698. The bottom is half the height under the axis.
    @Test("a pair around a displayed fraction is joined from pieces")
    func joined() throws {
        let found = try box(#"\left(\frac{1}{2}\right)"#)
        let pieces = drawn(found).prefix(6)
        #expect(pieces.map(\.id) == [10, 11, 11, 11, 11, 12])
        let bottom = 1.03 - 22.50698 / 2
        for (piece, offset) in zip(pieces, [0, 430.1396, 760.2792, 1090.4188, 1420.5584, 1750.698]) {
            #expect(abs(piece.y - (bottom + offset / 100)) < 1e-9, "\(piece)")
            #expect(piece.x == 0)
        }
        #expect(drawn(found).count == 12)
        #expect(texts(found) == ["1", "2"])
    }

    @Test("a bracket of several pieces is one element, so that it is filled as one shape and read once")
    func one() throws {
        #expect(try brackets(box(#"\left(\frac{1}{2}\right)"#)) == ["(", ")"])
    }

    /// `plain.tex`, line 1003: `\big` covers a box of 8.5 pt at 10 pt, which reaches 6 above an axis of 2.5. That is half the
    /// scale of 1.2 that the parser gives. Wanted are 6 * 901 / 500 = 10.812, so the form of 1200 is taken. Its middle is at 250.
    @Test("a scaled bracket takes a ready form, with its middle on the axis")
    func ready() throws {
        let found = try box(#"\big("#)
        let piece = try #require(drawn(found).first)
        #expect(piece.id == 2 && brackets(found) == ["("])
        #expect(abs(piece.y - (1.03 - 2.5)) < 1e-9, "\(piece.y)")
        #expect(abs(found.height - 7.03) < 1e-9 && abs(found.depth - 4.97) < 1e-9)
        #expect(found.width == 4)
    }

    /// Two rows of 9.4 and a gap of 3 are 21.8 high: 10.9 * 901 / 500 = 19.6418 are wanted.
    @Test("the fences of a matrix are joined from pieces too")
    func matrix() throws {
        let found = try box(#"\begin{pmatrix}1\\2\end{pmatrix}"#)
        let foot = try #require(drawn(found).first)
        #expect(foot.id == 10)
        #expect(abs(foot.y - (1.03 - 19.6418 / 2)) < 1e-9, "\(foot.y)")
        #expect(abs(found.height - 11.93) < 1e-9)
    }

    @Test("around a line of text the bracket stays a character")
    func line() throws {
        let found = try box(#"\left(1\right)"#)
        #expect(drawn(found).isEmpty)
        #expect(texts(found) == ["(", "1", ")"])
    }

    @Test("an angle bracket is the bracket of the font, not the sign for less than")
    func angle() throws {
        let found = try box(#"\left\langle 1\right\rangle"#)
        #expect(drawn(found).map(\.id) == [20, 20])
        #expect(brackets(found) == ["<", ">"])
        #expect(texts(found) == ["1"])
    }

    /// Without a font that answers, the character is enlarged, as before: 22.50698 large.
    @Test("a bracket the font has no form for is the enlarged character", arguments: [0, 1, 2])
    func fallback(reason: Int) throws {
        let formula = reason == 0 ? #"\left[\frac{1}{2}\right]"# : #"\left(\frac{1}{2}\right)"#
        let found = try box(formula, source: reason == 2 ? nil : Self.source(knowsBounds: reason != 1))
        #expect(drawn(found).isEmpty)
        guard case let .text(run, _, y) = try #require(found.elements.first) else {
            Issue.record("no text")
            return
        }
        #expect(abs(run.size - 22.50698) < 1e-9 && abs(y - (1.03 - 22.50698 / 4)) < 1e-9)
    }
}
