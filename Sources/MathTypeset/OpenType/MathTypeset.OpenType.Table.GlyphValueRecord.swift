import Foundation

public extension MathTypeset.OpenType.Table {
    struct GlyphValueRecord: Equatable, Sendable {
        public var glyphID: UInt16
        public var value: ValueRecord

        public init(glyphID: UInt16, value: ValueRecord) {
            self.glyphID = glyphID
            self.value = value
        }
    }
}
