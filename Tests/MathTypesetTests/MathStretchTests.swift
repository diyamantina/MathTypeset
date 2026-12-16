@testable import MathTypeset
import Testing

/// Which form of a bracket the font's MATH table gives for a wanted height, and how the pieces of a very tall one are joined.
/// The numbers are worked out by hand, in font units. Written before the code.
///
/// The rule is the one of the OpenType specification, "MathVariants table": the smallest ready form that is tall enough, and
/// beyond the tallest one an assembly. Its extenders are repeated as often as needed, all equally often, and neighbours
/// overlap by at least `minConnectorOverlap` and at most by the shorter of their two connectors.
@Suite("The tall forms of a bracket")
struct MathStretchTests {
    private typealias Table = MathTypeset.OpenType.Table

    private static let ready = [(1, 1000), (2, 1200), (3, 1800)].map {
        Table.GlyphVariant(glyphID: UInt16($0.0), advanceMeasurement: UInt16($0.1))
    }

    /// A foot of 500, an extender of 400 and a head of 500, each with connectors of 100 where they meet.
    private static func parts(extenderEnd: UInt16 = 100) -> [Table.GlyphPart] {
        [
            .init(glyphID: 10, startConnectorLength: 0, endConnectorLength: 100, fullAdvance: 500, partFlags: 0),
            .init(glyphID: 11, startConnectorLength: 100, endConnectorLength: extenderEnd, fullAdvance: 400, partFlags: 1),
            .init(glyphID: 12, startConnectorLength: 100, endConnectorLength: 0, fullAdvance: 500, partFlags: 0),
        ]
    }

    private func form(
        _ height: Double,
        ready: [Table.GlyphVariant] = Self.ready,
        parts: [Table.GlyphPart]? = Self.parts(),
    ) -> Table.Form? {
        let assembly = parts.map { Table.GlyphAssembly(italicsCorrection: .init(value: 0, deviceOffset: 0), parts: $0) }
        let table = Table.Variants(
            minConnectorOverlap: 20,
            verticalConstructions: [.init(glyphID: 1, assembly: assembly, variants: ready)],
            horizontalConstructions: [],
        )
        return table.verticalForm(of: 1, covering: height)
    }

    @Test("the smallest ready form that is tall enough", arguments: [
        (0, 1, 1000), (1000, 1, 1000), (1000.5, 2, 1200), (1200, 2, 1200), (1800, 3, 1800),
    ])
    func readyForm(height: Double, glyph: UInt16, length: Double) {
        #expect(form(height) == .init(pieces: [.init(glyphID: glyph, offset: 0)], length: length))
    }

    /// With the least overlap of 20 the pieces reach 980 without an extender, then 1360, 1740 and 2120. So 1801 needs three.
    /// The 319 too many are shared by four joints: each overlaps by 20 + 79.75 = 99.75.
    @Test("beyond the tallest ready form the pieces are joined to the exact height")
    func assembled() throws {
        let found = try #require(form(1801))
        #expect(found.pieces.map(\.glyphID) == [10, 11, 11, 11, 12])
        for (offset, wanted) in zip(found.pieces.map(\.offset), [0, 400.25, 700.5, 1000.75, 1301]) {
            #expect(abs(offset - wanted) < 1e-9, "\(offset)")
        }
        #expect(abs(found.length - 1801) < 1e-9)
    }

    /// 1400 needs two extenders (1360 is too short). Sharing 340 over three joints would overlap by 133, but the connectors
    /// are 100 long, so the bracket is 1800 - 300 = 1500 high: taller than asked, never torn.
    @Test("no overlap is longer than the connectors")
    func connectorLimit() throws {
        let found = try #require(form(1400, ready: []))
        #expect(found.pieces.map(\.offset) == [0, 400, 700, 1000])
        #expect(found.length == 1500)
    }

    /// The extender's upper connector is only 10 long, less than the least overlap: that joint overlaps by 10, the others by
    /// 20. Without an extender 980; with one 1400 - 20 - 10 = 1370.
    @Test("a connector shorter than the least overlap is used whole")
    func shortConnector() throws {
        let found = try #require(form(1370, ready: [], parts: Self.parts(extenderEnd: 10)))
        #expect(found.pieces.map(\.offset) == [0, 480, 870])
        #expect(found.length == 1370)
    }

    @Test("what the font cannot reach gets its tallest form")
    func unreachable() {
        #expect(form(5000, parts: nil)?.pieces.map(\.glyphID) == [3])
        let rigid = Self.parts().filter { !$0.isExtender }
        #expect(form(5000, parts: rigid)?.pieces.map(\.glyphID) == [3])
        // An extender no longer than its overlap never makes the bracket taller: the search has to end.
        let still = Table.GlyphPart(glyphID: 11, startConnectorLength: 20, endConnectorLength: 20, fullAdvance: 20, partFlags: 1)
        #expect(form(5000, parts: [still])?.pieces.map(\.glyphID) == [3])
    }

    @Test("a bracket the font says nothing about has no form")
    func unknown() {
        #expect(form(1000, ready: [], parts: nil) == nil)
        let empty = Table.Variants(minConnectorOverlap: 0, verticalConstructions: [], horizontalConstructions: [])
        #expect(empty.verticalForm(of: 1, covering: 1000) == nil)
    }
}
