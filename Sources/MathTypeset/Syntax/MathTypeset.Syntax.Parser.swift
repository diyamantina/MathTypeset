import Foundation

public extension MathTypeset.Syntax {
    struct Parser: Sendable {
        /// The deepest nesting of atoms the parser reads: braces, scripts, fractions, radicals, accents, delimiters and
        /// matrices each count one level. The parser, the linearizer and the layout all recurse, so the bound keeps a
        /// hostile formula from overflowing the stack. MEASURED in a debug build on a thread of 512 KB, the size of a
        /// secondary thread on Apple platforms: nested matrices, the deepest frames, are laid out to 75 levels.
        public static let maximumNesting = 50

        public init() {}

        public func parse(_ source: String) throws -> Formula {
            var scanner = Scanner(source: source)
            let root = try scanner.parse()
            return Formula(root: root, linearizedText: MathTypeset.Speech.Linearizer().linearize(root))
        }
    }
}
