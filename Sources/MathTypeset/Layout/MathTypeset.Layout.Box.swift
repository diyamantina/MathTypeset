import Foundation

public extension MathTypeset.Layout {
    struct Box: Equatable, Sendable {
        public var width: Double
        public var height: Double
        public var depth: Double
        public var elements: [Element]

        public init(width: Double, height: Double, depth: Double, elements: [Element]) {
            self.width = width
            self.height = height
            self.depth = depth
            self.elements = elements
        }
    }
}
