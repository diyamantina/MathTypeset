public extension MathTypeset.Layout.Glyph {
    /// One glyph of the font by its number, with its origin at `(x, y)` from the origin of the shape, in points.
    struct Part: Equatable, Sendable {
        public var glyphID: UInt16
        public var x: Double
        public var y: Double

        public init(glyphID: UInt16, x: Double, y: Double) {
            self.glyphID = glyphID
            self.x = x
            self.y = y
        }
    }
}
