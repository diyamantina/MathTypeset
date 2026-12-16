public extension MathTypeset.OpenType {
    /// Reads the outlines of a font from its `CFF ` table, by glyph number.
    struct Outlines: Sendable {
        private let reader: ByteReader
        private let cff: CFF

        /// - Parameter bytes: the bytes of the `CFF ` table alone.
        public init(cff bytes: [UInt8]) throws {
            reader = ByteReader(table: "CFF ", bytes: bytes)
            cff = try CFF.parse(reader, cffOffset: 0)
        }

        /// The outline of a glyph, or nil when the font has no glyph of this number. A glyph without ink, as a space, has an
        /// outline without steps.
        public func outline(ofGlyph glyphID: UInt16) throws -> Outline? {
            try CFF.Interpreter(reader: reader, cff: cff).outline(forGlyph: Int(glyphID))
        }
    }
}
