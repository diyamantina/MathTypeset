import Foundation

public extension MathTypeset.OpenType.Table {
    struct GlyphAssembly: Equatable, Sendable {
        public var italicsCorrection: ValueRecord
        public var parts: [GlyphPart]

        public init(italicsCorrection: ValueRecord, parts: [GlyphPart]) {
            self.italicsCorrection = italicsCorrection
            self.parts = parts
        }
    }
}
