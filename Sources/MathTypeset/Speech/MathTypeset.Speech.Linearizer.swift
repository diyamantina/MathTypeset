import Foundation

public extension MathTypeset.Speech {
    struct Linearizer: Sendable {
        public init() {}

        public func linearize(_ node: MathTypeset.Syntax.Node) -> String {
            collapseSpaces(rawLinearization(for: node))
        }

        private func rawLinearization(for node: MathTypeset.Syntax.Node) -> String {
            switch node {
            case let .sequence(children):
                return children.map(rawLinearization).joined()
            case let .text(text), let .upright(text):
                return text
            case let .symbol(_, linearized, _):
                return linearized
            case let .fraction(numerator, denominator):
                return "frac(\(linearize(numerator)), \(linearize(denominator)))"
            case let .radical(radicand):
                return "sqrt(\(linearize(radicand)))"
            case let .scripts(base, subscriptNode, superscriptNode):
                var result = parenthesizedIfNeeded(base)
                if let subscriptNode {
                    result += "_{\(linearize(subscriptNode))}"
                }
                if let superscriptNode {
                    result += "^{\(linearize(superscriptNode))}"
                }
                return result
            case let .accent(_, linearized, _, base), let .wideAccent(_, linearized, base):
                return "\(linearized)(\(linearize(base)))"
            case let .matrix(rows, open, close, _):
                let body = rows
                    .map { row in row.map { linearize($0) }.joined(separator: ", ") }
                    .joined(separator: "; ")
                if open.isEmpty, close.isEmpty {
                    return "matrix(\(body))"
                }
                return "\(open)\(body)\(close)"
            case let .scaledDelimiter(symbol, _):
                return symbol
            case let .delimited(pair):
                return (pair.open ?? "") + rawLinearization(for: pair.body)
                    + pair.continuations.map { ($0.bracket ?? "") + rawLinearization(for: $0.body) }.joined() + (pair.close ?? "")
            case .space:
                return " "
            case let .boxed(body):
                return "boxed(\(linearize(body)))"
            // The colour is not part of the text.
            case let .colored(_, body):
                return rawLinearization(for: body)
            }
        }

        /// The base of a script. A base of several atoms is bracketed, so that `{ab}^2` does not read as `ab^2`; one that
        /// already stands inside its own fences is left as it is.
        private func parenthesizedIfNeeded(_ node: MathTypeset.Syntax.Node) -> String {
            let text = linearize(node)
            guard atomCount(of: node) > 1, !isFenced(text) else {
                return text
            }
            return "(\(text))"
        }

        /// How many drawn atoms `node` holds: the children of a sequence, through nested sequences, spaces not counted.
        private func atomCount(of node: MathTypeset.Syntax.Node) -> Int {
            switch node {
            case let .sequence(children):
                children.reduce(0) { $0 + atomCount(of: $1) }
            case let .delimited(pair):
                atomCount(of: pair.body) + pair.continuations.reduce(0) { $0 + atomCount(of: $1.body) + ($1.bracket == nil ? 0 : 1) }
                    + (pair.open == nil ? 0 : 1) + (pair.close == nil ? 0 : 1)
            case .space:
                0
            case let .colored(_, body):
                atomCount(of: body)
            default:
                1
            }
        }

        /// Whether the first character of `text` is an opening bracket that the last character closes.
        private func isFenced(_ text: String) -> Bool {
            let closers: [Character: Character] = ["(": ")", "[": "]", "{": "}"]
            guard let open = text.first, let close = closers[open], text.last == close else {
                return false
            }
            var depth = 0
            for (offset, character) in text.enumerated() {
                if character == open {
                    depth += 1
                } else if character == close {
                    depth -= 1
                    if depth == 0 {
                        return offset == text.count - 1
                    }
                }
            }
            return false
        }

        private func collapseSpaces(_ text: String) -> String {
            var result = ""
            var previousWasSpace = false

            for character in text {
                if character.isWhitespace {
                    if !previousWasSpace {
                        result.append(" ")
                    }
                    previousWasSpace = true
                } else {
                    result.append(character)
                    previousWasSpace = false
                }
            }

            return result.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
}
