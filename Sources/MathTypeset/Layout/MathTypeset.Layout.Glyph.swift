public extension MathTypeset.Layout {
    /// A shape drawn with glyphs of the font that no character stands for: a tall bracket.
    ///
    /// Fill all its parts as one shape. They overlap, and the soft edges of two parts painted one after the other are darker where
    /// they meet, so that the joint shows.
    struct Glyph: Equatable, Sendable {
        /// What the whole shape reads as.
        public var text: String
        /// One glyph, or the pieces of a joined bracket from the bottom to the top.
        public var parts: [Part]
        public var size: Double
        public var color: MathTypeset.Style.Color

        public init(text: String, parts: [Part], size: Double, color: MathTypeset.Style.Color) {
            self.text = text
            self.parts = parts
            self.size = size
            self.color = color
        }
    }
}
