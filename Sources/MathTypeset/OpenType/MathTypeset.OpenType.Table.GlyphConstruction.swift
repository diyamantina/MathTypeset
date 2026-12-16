import Foundation

public extension MathTypeset.OpenType.Table {
    struct GlyphConstruction: Equatable, Sendable {
        public var glyphID: UInt16
        public var assembly: GlyphAssembly?
        public var variants: [GlyphVariant]

        public init(glyphID: UInt16, assembly: GlyphAssembly?, variants: [GlyphVariant]) {
            self.glyphID = glyphID
            self.assembly = assembly
            self.variants = variants
        }
    }
}
