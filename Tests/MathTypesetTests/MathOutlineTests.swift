@testable import MathTypeset
import Testing

/// The outlines of a `CFF ` table, on a small table written byte by byte. A number `v` from -107 to 107 is the one byte
/// `139 + v` (Adobe Technical Note 5177, "The Type 2 Charstring Format"). That every outline of a whole font stays as it was
/// is compared in TileDown, which has the font.
@Suite("Glyph outlines from a CFF table")
struct MathOutlineTests {
    private static func index(_ objects: [[UInt8]]) -> [UInt8] {
        guard !objects.isEmpty else {
            return [0, 0]
        }
        var offset = 1
        var offsets = [offset]
        for object in objects {
            offset += object.count
            offsets.append(offset)
        }
        let table = offsets.flatMap { [UInt8($0 >> 8), UInt8($0 & 0xFF)] }
        return [UInt8(objects.count >> 8), UInt8(objects.count & 0xFF), 2] + table + objects.flatMap(\.self)
    }

    /// Header, names, one Top DICT that gives the place of the charstrings, strings, subroutines, charstrings.
    private static func table(glyphs: [[UInt8]], subroutines: [[UInt8]] = [], extraDict: [UInt8] = []) -> [UInt8] {
        func start(_ charStrings: Int) -> [UInt8] {
            let place = [UInt8(29), 0, 0, UInt8(charStrings >> 8), UInt8(charStrings & 0xFF), 17]
            return [1, 0, 4, 1] + index([]) + index([extraDict + place]) + index([]) + index(subroutines)
        }
        return start(start(0).count) + index(glyphs)
    }

    private static func numbers(_ values: Int...) -> [UInt8] {
        values.map { UInt8(139 + $0) }
    }

    /// 10 20 rmoveto, 50 hlineto, 30 vlineto, -50 hlineto, endchar.
    private static let box = numbers(10, 20) + [21] + numbers(50) + [6] + numbers(30) + [7] + numbers(-50) + [6, 14]
    /// 0 hmoveto, one curve from (0, 0) by (0, 40) and (60, 40) to (60, 0), endchar.
    private static let arch = numbers(0) + [22] + numbers(0, 40, 60, 0, 0, -40) + [8, 14]

    private func outline(_ glyph: [UInt8], subroutines: [[UInt8]] = []) throws -> MathTypeset.OpenType.Outline {
        let outlines = try MathTypeset.OpenType.Outlines(cff: Self.table(glyphs: [glyph], subroutines: subroutines))
        return try #require(try outlines.outline(ofGlyph: 0))
    }

    @Test("the steps of a box")
    func steps() throws {
        let found = try outline(Self.box)
        #expect(found.elements == [
            .move(.init(x: 10, y: 20)), .line(.init(x: 60, y: 20)), .line(.init(x: 60, y: 50)), .line(.init(x: 10, y: 50)), .close,
        ])
        #expect(found.bounds == .init(minX: 10, minY: 20, maxX: 60, maxY: 50))
    }

    /// The control points reach 40, the curve only 40 * 3/4 = 30, half way along.
    @Test("the bounds follow the curve, not its control points")
    func curveBounds() throws {
        #expect(try outline(Self.arch).bounds == .init(minX: 0, minY: 0, maxX: 60, maxY: 30))
    }

    @Test("a glyph without ink has no bounds, and a number beyond the font has no outline")
    func empty() throws {
        #expect(try outline([14]).bounds == nil)
        let outlines = try MathTypeset.OpenType.Outlines(cff: Self.table(glyphs: [Self.box]))
        #expect(try outlines.outline(ofGlyph: 1) == nil)
    }

    /// With fewer than 1240 subroutines the number -107 calls the first one.
    @Test("a subroutine is followed")
    func subroutine() throws {
        #expect(try outline(Self.numbers(-107) + [29], subroutines: [Self.box]) == outline(Self.box))
    }

    @Test("a damaged glyph is refused by name", arguments: [
        ("a number cut off", [28, 1]), ("a long number cut off", [255, 0, 0]), ("a flex without its kind", [12]),
        ("a curve and line without numbers", [24]), ("a line and curve with too few", numbers(1, 2) + [25]),
    ])
    func damaged(name: String, glyph: [UInt8]) {
        #expect(throws: MathTypeset.OpenType.Failure.self, "\(name)") { try outline(glyph) }
    }

    @Test("a subroutine that calls itself, or far too many others, is refused")
    func endless() {
        let itself = Self.numbers(-107) + [29]
        #expect(throws: MathTypeset.OpenType.Failure.self) { try outline(itself, subroutines: [itself]) }
        // Each of eight levels calls the next one 100 times, and the last one draws a line.
        let levels = (0 ..< 8).map { level in (0 ..< 100).flatMap { _ in Self.numbers(-106 + level) + [29] } } + [Self.numbers(1) + [6]]
        #expect(throws: MathTypeset.OpenType.Failure.self) { try outline(itself, subroutines: levels) }
    }

    @Test("a font with several private dictionaries is refused, not drawn wrongly")
    func keyedByCharacterCollection() {
        let dict = Self.numbers(0) + [12, 36]
        #expect(throws: MathTypeset.OpenType.Failure.self) {
            try MathTypeset.OpenType.Outlines(cff: Self.table(glyphs: [Self.box], extraDict: dict))
        }
    }

    @Test("a table cut at any length, or with any byte changed, gives an outline or a named error, never a crash")
    func hostile() {
        let whole = Self.table(glyphs: [Self.box, Self.arch, Self.numbers(-107) + [29]], subroutines: [Self.box])
        func read(_ bytes: [UInt8]) {
            do {
                let outlines = try MathTypeset.OpenType.Outlines(cff: bytes)
                for glyph in UInt16(0) ..< 4 {
                    _ = try outlines.outline(ofGlyph: glyph)?.bounds
                }
            } catch {
                #expect(error is MathTypeset.OpenType.Failure, "\(error)")
            }
        }
        for length in 0 ..< whole.count {
            read(Array(whole.prefix(length)))
        }
        for place in whole.indices {
            for value in UInt8.min ... UInt8.max {
                var changed = whole
                changed[place] = value
                read(changed)
            }
        }
    }
}
