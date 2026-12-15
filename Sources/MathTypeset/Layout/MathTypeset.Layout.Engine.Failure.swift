import Foundation

public extension MathTypeset.Layout.Engine {
    /// What the layout reports instead of guessing.
    enum Failure: Error, Equatable, Sendable {
        /// A symbol node whose Unicode string has no atom class in the table (a symbol the parser does not read): the space around
        /// it cannot be decided, so it is named and not guessed.
        case unclassifiedSymbol(String)
    }
}
