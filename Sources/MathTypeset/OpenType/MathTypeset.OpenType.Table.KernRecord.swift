import Foundation

public extension MathTypeset.OpenType.Table {
    struct KernRecord: Equatable, Sendable {
        public var glyphID: UInt16
        public var topRight: Kern?
        public var topLeft: Kern?
        public var bottomRight: Kern?
        public var bottomLeft: Kern?

        public init(
            glyphID: UInt16,
            topRight: Kern?,
            topLeft: Kern?,
            bottomRight: Kern?,
            bottomLeft: Kern?,
        ) {
            self.glyphID = glyphID
            self.topRight = topRight
            self.topLeft = topLeft
            self.bottomRight = bottomRight
            self.bottomLeft = bottomLeft
        }
    }
}
