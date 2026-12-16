import Foundation

public extension MathTypeset.OpenType.Table {
    struct GlyphVariant: Equatable, Sendable {
        public var glyphID: UInt16
        public var advanceMeasurement: UInt16

        public init(glyphID: UInt16, advanceMeasurement: UInt16) {
            self.glyphID = glyphID
            self.advanceMeasurement = advanceMeasurement
        }
    }
}
