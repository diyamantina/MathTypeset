public extension MathTypeset.Syntax {
    /// The content of `\left` and `\right` with its two brackets, which grow with it.
    ///
    /// `nil` is a side the author left out (`\left.`).
    struct Delimited: Equatable, Sendable {
        /// `\middle`: a bracket as tall as the outer two, and what stands after it. A user of the tree that leaves it out loses a part of the formula.
        public struct Continuation: Equatable, Sendable {
            public var bracket: String?
            public var body: Node

            public init(bracket: String?, body: Node) {
                self.bracket = bracket
                self.body = body
            }
        }

        public var open: String?
        /// The content up to the first `\middle`, or all of it.
        public var body: Node
        public var continuations: [Continuation]
        public var close: String?

        public init(open: String?, body: Node, continuations: [Continuation] = [], close: String?) {
            self.open = open
            self.body = body
            self.continuations = continuations
            self.close = close
        }
    }
}
