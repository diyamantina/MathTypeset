import Foundation

public extension MathTypeset.OpenType.Table {
    struct GlyphInfo: Equatable, Sendable {
        public var italicsCorrections: [GlyphValueRecord]
        public var topAccentAttachments: [GlyphValueRecord]
        public var extendedShapeGlyphIDs: [UInt16]
        public var mathKerns: [KernRecord]

        public init(
            italicsCorrections: [GlyphValueRecord],
            topAccentAttachments: [GlyphValueRecord],
            extendedShapeGlyphIDs: [UInt16],
            mathKerns: [KernRecord],
        ) {
            self.italicsCorrections = italicsCorrections
            self.topAccentAttachments = topAccentAttachments
            self.extendedShapeGlyphIDs = extendedShapeGlyphIDs
            self.mathKerns = mathKerns
        }
    }
}
