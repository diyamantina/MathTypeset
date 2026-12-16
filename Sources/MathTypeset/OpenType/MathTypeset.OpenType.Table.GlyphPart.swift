import Foundation

public extension MathTypeset.OpenType.Table {
    struct GlyphPart: Equatable, Sendable {
        public var glyphID: UInt16
        public var startConnectorLength: UInt16
        public var endConnectorLength: UInt16
        public var fullAdvance: UInt16
        public var partFlags: UInt16

        public init(
            glyphID: UInt16,
            startConnectorLength: UInt16,
            endConnectorLength: UInt16,
            fullAdvance: UInt16,
            partFlags: UInt16,
        ) {
            self.glyphID = glyphID
            self.startConnectorLength = startConnectorLength
            self.endConnectorLength = endConnectorLength
            self.fullAdvance = fullAdvance
            self.partFlags = partFlags
        }

        public var isExtender: Bool {
            partFlags & 0x0001 != 0
        }
    }
}
