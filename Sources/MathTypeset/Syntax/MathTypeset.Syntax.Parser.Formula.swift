import Foundation

public extension MathTypeset.Syntax.Parser {
    struct Formula: Equatable, Sendable {
        public var root: MathTypeset.Syntax.Node
        public var linearizedText: String

        public init(root: MathTypeset.Syntax.Node, linearizedText: String) {
            self.root = root
            self.linearizedText = linearizedText
        }
    }
}
