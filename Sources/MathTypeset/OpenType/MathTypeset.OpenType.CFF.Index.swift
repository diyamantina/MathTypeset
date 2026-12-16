extension MathTypeset.OpenType.CFF {
    /// A CFF `INDEX`: a count-prefixed array of variable-length objects. Stores
    /// the absolute font offset of each object boundary, so an object's bytes are
    /// `bytes[bounds[i] ..< bounds[i + 1]]`.
    struct Index {
        let bounds: [Int]

        var count: Int {
            max(bounds.count - 1, 0)
        }

        /// The absolute offset and length of object `i`, or `nil` if out of range.
        func object(_ index: Int) -> (offset: Int, count: Int)? {
            guard index >= 0, index + 1 < bounds.count else {
                return nil
            }
            return (bounds[index], bounds[index + 1] - bounds[index])
        }

        /// Parses an `INDEX` at `offset`, returning it and the offset just past it.
        static func parse(
            _ reader: MathTypeset.OpenType.ByteReader,
            at offset: Int,
        ) throws -> (index: Index, end: Int) {
            guard (0 ... reader.count).contains(offset) else {
                throw MathTypeset.OpenType.CFF.malformed("an index lies outside the table")
            }
            let count = try Int(reader.uint16(at: offset))
            guard count > 0 else {
                return (Index(bounds: []), offset + 2)
            }
            let offSize = try Int(reader.uint8(at: offset + 2))
            guard (1 ... 4).contains(offSize) else {
                throw MathTypeset.OpenType.CFF.malformed("the offsets of an index have \(offSize) bytes")
            }
            let offsetArray = offset + 3
            // Object offsets are 1-based from the byte before the data region.
            let dataBase = offsetArray + (count + 1) * offSize - 1
            var bounds: [Int] = []
            bounds.reserveCapacity(count + 1)
            for entry in 0 ... count {
                var value = 0
                for byte in 0 ..< offSize {
                    value = try value << 8 | Int(reader.uint8(at: offsetArray + entry * offSize + byte))
                }
                let place = dataBase + value
                guard place >= bounds.last ?? dataBase + 1, place <= reader.count else {
                    throw MathTypeset.OpenType.CFF.malformed("the offsets of an index do not rise inside the table")
                }
                bounds.append(place)
            }
            return (Index(bounds: bounds), bounds[count])
        }
    }
}
