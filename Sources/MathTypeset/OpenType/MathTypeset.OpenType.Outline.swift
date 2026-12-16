public extension MathTypeset.OpenType {
    /// The outline of a glyph in font units, with y upwards.
    struct Outline: Equatable, Sendable {
        /// The drawing steps of the glyph, in order.
        public var elements: [Element]

        public init(elements: [Element]) {
            self.elements = elements
        }
    }
}
