import Foundation

public extension MathTypeset.OpenType.Table {
    struct Variants: Equatable, Sendable {
        public var minConnectorOverlap: UInt16
        public var verticalConstructions: [GlyphConstruction]
        public var horizontalConstructions: [GlyphConstruction]

        public init(
            minConnectorOverlap: UInt16,
            verticalConstructions: [GlyphConstruction],
            horizontalConstructions: [GlyphConstruction],
        ) {
            self.minConnectorOverlap = minConnectorOverlap
            self.verticalConstructions = verticalConstructions
            self.horizontalConstructions = horizontalConstructions
        }
    }
}
