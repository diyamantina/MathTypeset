public extension MathTypeset.Syntax {
    /// The content of `\left` and `\right` with its two brackets, which grow with it.
    ///
    /// `nil` is a side the author left out (`\left.`). `\middle` is not read; a field for it can be added here without a new
    /// case in ``Node``.
    struct Delimited: Equatable, Sendable {
        public var open: String?
        public var body: Node
        public var close: String?

        public init(open: String?, body: Node, close: String?) {
            self.open = open
            self.body = body
            self.close = close
        }
    }
}
