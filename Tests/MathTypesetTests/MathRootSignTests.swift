@testable import MathTypeset
import Testing

/// The sign of a root in the forms of the font. Written before the code.
///
/// The text is 10 units large, so a font unit is a hundredth. A letter is 7.2 high and 2.2 deep. The made-up sign has forms of 1000, 1800 and 4000
/// units; their ink ends 20 units after their width.
@Suite("The sign of a root in the forms of the font")
struct MathRootSignTests {
    private static let ink: [UInt16: ClosedRange<Double>] = [40: -40 ... 960, 41: -850 ... 950, 42: -3000 ... 1000]
    private static let metrics = MathTypeset.Layout.Metrics.openType(constants: MathMetricsOracleTests.constants(), unitsPerEm: 1000)

    private func box(_ formula: String, hasSign: Bool = true, displayStyle: Bool) throws -> MathTypeset.Layout.Box {
        var engine = MathTypeset.Layout.Engine(
            font: .regular, color: .black, measureText: { Double($0.text.count) * $0.size * 0.5 }, metrics: Self.metrics,
        )
        engine.glyphs = .init(
            unitsPerEm: 1000,
            variants: .init(
                minConnectorOverlap: 20,
                verticalConstructions: [.init(glyphID: 40, assembly: nil, variants: [(40, 1001), (41, 1801), (42, 4001)].map {
                    .init(glyphID: $0.0, advanceMeasurement: $0.1)
                })],
                horizontalConstructions: [],
            ),
            glyphID: { hasSign && $0 == "\u{221A}" ? 40 : nil },
            advance: { _ in 800 },
            bounds: { glyph in Self.ink[glyph].map { .init(minX: 0, minY: $0.lowerBound, maxX: 820, maxY: $0.upperBound) } },
        )
        return try engine.layout(MathTypeset.Syntax.Parser().parse(formula).root, size: 10, displayStyle: displayStyle)
    }

    @Test("the smallest form that covers the content, its top at the top of the bar, what is left over shared above and below", arguments: [
        #"\sqrt{x}"#, #"\sqrt{\frac{a}{b}}"#,
    ], [true, false])
    func sign(formula: String, displayStyle: Bool) throws {
        let content = try box(String(formula.dropFirst(6).dropLast()), displayStyle: displayStyle)
        let whole = try box(formula, displayStyle: displayStyle)
        guard case let .glyph(glyph, x, y) = whole.elements[0], case let .rule(barX, barY, barWidth, thickness, _) = whole.elements[1] else {
            Issue.record("no sign and bar: \(whole.elements.prefix(2))")
            return
        }
        let gap = Self.metrics.radicalVerticalGap(size: 10, displayStyle: displayStyle)
        let wanted = content.height + content.depth + gap + thickness
        let ink = try #require(Self.ink[glyph.parts[0].glyphID])
        let length = (ink.upperBound - ink.lowerBound) / 100
        #expect(length >= wanted)
        for other in Self.ink.values where (other.upperBound - other.lowerBound) / 100 >= wanted {
            #expect(length <= (other.upperBound - other.lowerBound) / 100, "a smaller form covers it")
        }
        #expect(x == 0)
        #expect(abs(y + ink.upperBound / 100 - (barY + thickness)) < 1e-9)
        #expect(abs(barY - (content.height + gap + (length - wanted) / 2)) < 1e-9)
        #expect(abs(-(y + ink.lowerBound / 100) - (content.depth + (length - wanted) / 2)) < 1e-9)
        #expect(abs(barX - (8.2 - thickness / 2)) < 1e-9)
        #expect(abs(barX + barWidth - whole.width) < 1e-9)
        #expect(abs(whole.width - (8 + content.width)) < 1e-9)
        #expect(glyph.text == "\u{221A}")
    }

    @Test("a font without the sign keeps the strokes")
    func strokes() throws {
        let whole = try box(#"\sqrt{x}"#, hasSign: false, displayStyle: true)
        guard case .line = whole.elements[0] else {
            Issue.record("\(whole.elements[0])")
            return
        }
    }
}
