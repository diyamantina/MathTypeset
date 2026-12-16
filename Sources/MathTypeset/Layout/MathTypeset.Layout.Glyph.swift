public extension MathTypeset.Layout {
    /// A glyph of the font that is drawn by its number, because no character stands for it: a tall bracket, or a piece of one.
    struct Glyph: Equatable, Sendable {
        public var glyphID: UInt16
        /// What the glyph reads as. The first piece of a bracket carries the bracket, the others are empty.
        public var text: String
        public var size: Double
        public var color: MathTypeset.Style.Color

        public init(glyphID: UInt16, text: String, size: Double, color: MathTypeset.Style.Color) {
            self.glyphID = glyphID
            self.text = text
            self.size = size
            self.color = color
        }
    }
}
