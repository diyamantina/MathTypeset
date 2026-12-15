@testable import MathTypeset
import Testing

/// The parts of the MATH table that the fixture leaves empty (issue 8): top accent attachments, horizontal
/// constructions, a coverage of several ranges, and assemblies that overlap. Each case appends a subtable of its own to
/// the valid table and points one offset at it; the expected values are written out here.
@Suite("MATH table reader: top accents, horizontal constructions, several ranges, overlapping assemblies")
struct MathTableSubtableTests {
    typealias Fixture = MathTableFixture

    static func words(_ values: [UInt16]) -> [UInt8] {
        MathTableSharedOffsetTests.words(values)
    }

    static func parse(_ bytes: [UInt8]) throws -> MathTypeset.OpenType.Table {
        try MathTypeset.OpenType.Table.Parser(bytes: bytes, numGlyphs: Fixture.numGlyphs).parse()
    }

    /// The valid table with `table` at its end as the top accent attachments.
    static func topAccent(_ table: [UInt16]) -> [UInt8] {
        let valid = Fixture.valid()
        let offset = UInt16(valid.count - Fixture.glyphInfoStart)
        return Fixture.setting(valid, at: Fixture.glyphInfoStart + 2, to: offset) + words(table)
    }

    /// The valid table with `table` at its end as MathVariants.
    static func variants(_ table: [UInt16]) -> [UInt8] {
        let valid = Fixture.valid()
        return Fixture.setting(valid, at: 8, to: UInt16(valid.count)) + words(table)
    }

    @Test("top accent attachments are read with their glyphs, from a coverage of two ranges")
    func topAccents() throws {
        // Coverage offset 16, three records, then format 2 with the ranges 7 to 8 (index 0) and 20 (index 2).
        let table = try Self.parse(Self.topAccent([16, 3, 300, 0, 0xFFFF, 0, 302, 0, 2, 2, 7, 8, 0, 20, 20, 2]))
        #expect(table.glyphInfo.topAccentAttachments.map(\.glyphID) == [7, 8, 20])
        #expect(table.glyphInfo.topAccentAttachments.map(\.value.value) == [300, -1, 302])
    }

    @Test("a top accent count that is not the coverage's is refused")
    func topAccentCount() {
        let expected = MathTypeset.OpenType.Failure.malformedTable(
            tag: "MATH",
            reason: "MathTopAccentAttachment count must match its coverage glyph count",
        )
        #expect(throws: expected) { try Self.parse(Self.topAccent([12, 2, 300, 0, 301, 0, 1, 3, 7, 8, 9])) }
    }

    @Test("a horizontal construction is read, with its variants and no assembly")
    func horizontalConstruction() throws {
        // Overlap 20, no vertical coverage, horizontal coverage at 12, no vertical and one horizontal glyph, its
        // construction at 18: coverage of glyph 30, then no assembly and two variants.
        let table = try Self.parse(Self.variants([20, 0, 12, 0, 1, 18, 1, 1, 30, 0, 2, 31, 500, 32, 900]))
        #expect(table.variants.verticalConstructions.isEmpty)
        let construction = try #require(table.variants.horizontalConstructions.first)
        #expect(construction.glyphID == 30)
        #expect(construction.assembly == nil)
        #expect(construction.variants.map(\.glyphID) == [31, 32])
        #expect(construction.variants.map(\.advanceMeasurement) == [500, 900])
    }

    @Test("a hundred assemblies that overlap are refused by name, not read out")
    func overlappingAssemblies() {
        let glyphs = 100
        let coverageStart = 10 + glyphs * 2
        let constructionsStart = coverageStart + 10
        let blockStart = constructionsStart + glyphs * 4
        var table: [UInt16] = [20, UInt16(coverageStart), 0, UInt16(glyphs), 0]
        table += (0 ..< glyphs).map { UInt16(constructionsStart + $0 * 4) }
        table += [2, 1, 0, UInt16(glyphs - 1), 0]
        // Construction i: no variants, its assembly at two bytes times i into a block of the number 99, which reads as
        // an italics correction, its device offset, 99 parts and the parts themselves.
        table += (0 ..< glyphs).flatMap { [UInt16(blockStart + $0 * 2 - (constructionsStart + $0 * 4)), 0] }
        table += Array(repeating: 99, count: 3 + 99 * 5 + glyphs)
        let expected = MathTypeset.OpenType.Failure.malformedTable(tag: "MATH", reason: "constructions and kern tables overlap")
        #expect(throws: expected) { try Self.parse(Self.variants(table)) }
    }
}
