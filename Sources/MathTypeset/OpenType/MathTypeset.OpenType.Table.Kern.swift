import Foundation

public extension MathTypeset.OpenType.Table {
    struct Kern: Equatable, Sendable {
        public var correctionHeights: [ValueRecord]
        public var kernValues: [ValueRecord]

        public init(correctionHeights: [ValueRecord], kernValues: [ValueRecord]) {
            self.correctionHeights = correctionHeights
            self.kernValues = kernValues
        }
    }
}
