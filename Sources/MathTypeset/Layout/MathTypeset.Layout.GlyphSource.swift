public extension MathTypeset.Layout {
    /// What the layout has to know of a font to draw brackets with the font's own tall forms. All lengths are in font units.
    ///
    /// Not `Sendable`, on purpose, for the same reason as ``Engine``: it stores the caller's closures.
    struct GlyphSource {
        public var unitsPerEm: Double
        public var variants: MathTypeset.OpenType.Table.Variants
        /// The glyph of a character, or nil when the font has none.
        public var glyphID: (Character) -> UInt16?
        public var advance: (UInt16) -> Double?
        /// The box around the ink, from ``MathTypeset/OpenType/Outline/bounds``.
        public var bounds: (UInt16) -> MathTypeset.OpenType.Outline.Bounds?

        public init(
            unitsPerEm: Double,
            variants: MathTypeset.OpenType.Table.Variants,
            glyphID: @escaping (Character) -> UInt16?,
            advance: @escaping (UInt16) -> Double?,
            bounds: @escaping (UInt16) -> MathTypeset.OpenType.Outline.Bounds?,
        ) {
            self.unitsPerEm = unitsPerEm
            self.variants = variants
            self.glyphID = glyphID
            self.advance = advance
            self.bounds = bounds
        }
    }
}
