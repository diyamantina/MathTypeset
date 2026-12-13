import Foundation

extension TrueTypeMathTableParser {
    /// What one `parse()` has read so far through offsets that several entries may name. Each offset is read once, and
    /// the entries of all distinct offsets are held to the number of bytes of the table: an entry takes at least four
    /// bytes, so only offsets that overlap can reach that bound.
    struct SeenOffsets {
        let limit: Int
        private(set) var entries = 0
        var kerns: [Int: TrueTypeMathTable.MathKern] = [:]
        var constructions: [Int: (assembly: TrueTypeMathTable.GlyphAssembly?, variants: [TrueTypeMathTable.GlyphVariant])] = [:]
        var assemblies: [Int: TrueTypeMathTable.GlyphAssembly] = [:]

        init(limit: Int) {
            self.limit = limit
        }

        mutating func add(_ count: Int) throws {
            entries += count
            guard entries <= limit else {
                throw TrueTypeFontError.malformedTable(tag: "MATH", reason: "constructions and kern tables overlap")
            }
        }
    }
}
