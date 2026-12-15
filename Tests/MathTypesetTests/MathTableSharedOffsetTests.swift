@testable import MathTypeset
import Testing

/// Offsets that are shared or overlap. A construction or a kern table may be named by many glyphs; reading it once for
/// each of them, or reading many overlapping ones, makes the output grow with the square of the input (issue 8). The
/// reader reads each offset once and holds the entries of all distinct offsets to the number of bytes of the table: an
/// entry takes at least four bytes, so a table without overlaps cannot reach the bound.
@Suite("MATH table reader: shared and overlapping offsets stay bounded")
struct MathTableSharedOffsetTests {
    typealias Fixture = MathTableFixture

    static func words(_ values: [UInt16]) -> [UInt8] {
        values.flatMap { [UInt8($0 >> 8), UInt8($0 & 0xFF)] }
    }

    /// The valid table with a MathVariants of its own at the end: `glyphs` vertical constructions, construction number
    /// `i` at `i * step` bytes into a block of `(0, count)` pairs. A pair reads as a construction header (no assembly,
    /// `count` variants) and as a variant record (glyph 0, advance `count`), so every construction is well formed.
    static func variants(glyphs: UInt16, count: UInt16, step: Int) -> [UInt8] {
        let coverageStart = 10 + Int(glyphs) * 2
        let blockStart = coverageStart + 10
        var table: [UInt16] = [20, UInt16(coverageStart), 0, glyphs, 0]
        table += (0 ..< Int(glyphs)).map { UInt16(blockStart + $0 * step) }
        table += [2, 1, 0, glyphs - 1, 0]
        let pairs = Int(count) + Int(glyphs) * step / 4 + 1
        table += (0 ..< pairs).flatMap { _ in [UInt16(0), count] }
        let valid = Fixture.valid()
        return Fixture.setting(valid, at: 8, to: UInt16(valid.count)) + words(table)
    }

    /// The valid table with a MathKernInfo of its own at the end, for `glyphs` glyphs that all name one top right kern
    /// table with the given heights and kern values.
    static func kerns(glyphs: UInt16, heights: [UInt16], values: [UInt16]) -> [UInt8] {
        let coverageStart = 4 + Int(glyphs) * 8
        let kernStart = coverageStart + 10
        var table: [UInt16] = [UInt16(coverageStart), glyphs]
        table += (0 ..< Int(glyphs)).flatMap { _ in [UInt16(kernStart), 0, 0, 0] }
        table += [2, 1, 0, glyphs - 1, 0]
        table += [UInt16(heights.count)] + (heights + values).flatMap { [$0, 0] }
        let valid = Fixture.valid()
        let offset = UInt16(valid.count - Fixture.glyphInfoStart)
        return Fixture.setting(valid, at: Fixture.glyphInfoStart + 6, to: offset) + words(table)
    }

    static func parse(_ bytes: [UInt8]) throws -> MathTypeset.OpenType.Table {
        try MathTypeset.OpenType.Table.Parser(bytes: bytes, numGlyphs: Fixture.numGlyphs).parse()
    }

    @Test("a hundred glyphs that name one construction are read, and each gets all its variants")
    func sharedConstruction() throws {
        let table = try Self.parse(Self.variants(glyphs: 100, count: 1000, step: 0))
        #expect(table.variants.verticalConstructions.count == 100)
        #expect(table.variants.verticalConstructions.allSatisfy { $0.variants.count == 1000 })
        #expect(table.variants.verticalConstructions.map(\.glyphID) == (0 ..< 100).map { UInt16($0) })
    }

    /// The time bound: each distinct offset is read once, so the work follows the bytes. Here 30,000 glyphs name one
    /// construction of 16,000 variants, the largest the 16-bit offsets allow at this shape; read once per glyph it would
    /// be 480 million entries. The limit is a ceiling far above the time it takes, not a measurement.
    @Test("thirty thousand glyphs on one large construction end inside a minute", .timeLimit(.minutes(1)))
    func largestShared() throws {
        let bytes = Self.variants(glyphs: 30000, count: 16000, step: 0)
        let table = try MathTypeset.OpenType.Table.Parser(bytes: bytes, numGlyphs: 65535).parse()
        #expect(table.variants.verticalConstructions.count == 30000)
        #expect(table.variants.verticalConstructions.last?.variants.count == 16000)
    }

    @Test("a hundred overlapping constructions are refused by name, not read out")
    func overlappingConstructions() {
        let expected = MathTypeset.OpenType.Failure.malformedTable(tag: "MATH", reason: "constructions and kern tables overlap")
        #expect(throws: expected) { try Self.parse(Self.variants(glyphs: 100, count: 1000, step: 4)) }
    }

    @Test("a kern table named by many glyphs is read with its heights and values")
    func sharedKern() throws {
        let table = try Self.parse(Self.kerns(glyphs: 3, heights: [10, 20], values: [1, 2, 3]))
        #expect(table.glyphInfo.mathKerns.map(\.glyphID) == [0, 1, 2])
        for record in table.glyphInfo.mathKerns {
            #expect(record.topRight?.correctionHeights.map(\.value) == [10, 20])
            #expect(record.topRight?.kernValues.map(\.value) == [1, 2, 3])
            #expect(record.topLeft == nil)
        }
    }

    @Test("kern heights that do not increase are refused")
    func kernHeights() {
        let expected = MathTypeset.OpenType.Failure.malformedTable(
            tag: "MATH",
            reason: "topRightMathKern correction heights must be strictly increasing",
        )
        #expect(throws: expected) { try Self.parse(Self.kerns(glyphs: 1, heights: [20, 20], values: [1, 2, 3])) }
    }
}
