import MathTypeset
import Testing

/// Nesting is bounded: the parser, the linearizer and the layout all recurse, so a formula nested deeper than the limit
/// is refused by name instead of overflowing the stack (issue 9). Every way of nesting is a case.
@Suite("Math parser: nesting is bounded, by name")
struct MathNestingTests {
    static let ways: [(name: String, open: String, close: String)] = [
        ("braces", "{", "}"),
        ("fractions", "\\frac{1}{", "}"),
        ("radicals", "\\sqrt{", "}"),
        ("superscripts", "x^{", "}"),
        ("accents", "\\hat{", "}"),
        ("delimiters", "\\left(", "\\right)"),
        ("matrices", "\\begin{pmatrix}", "\\end{pmatrix}"),
    ]

    static func formula(_ way: Int, depth: Int) -> String {
        String(repeating: ways[way].open, count: depth) + "y" + String(repeating: ways[way].close, count: depth)
    }

    @Test("the deepest formula allowed is parsed, linearized and laid out", arguments: ways.indices)
    func atTheLimit(way: Int) throws {
        let parsed = try MathTypeset.Syntax.Parser().parse(Self.formula(way, depth: MathTypeset.Syntax.Parser.maximumNesting - 1))
        #expect(!parsed.linearizedText.isEmpty)
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
        #expect(try layout.layout(parsed.root, size: 10, displayStyle: true).width > 0)
    }

    @Test("one level more is refused by name", arguments: ways.indices)
    func overTheLimit(way: Int) {
        #expect(throws: MathTypeset.Syntax.Parser.Failure.nestingTooDeep) {
            try MathTypeset.Syntax.Parser().parse(Self.formula(way, depth: MathTypeset.Syntax.Parser.maximumNesting))
        }
    }

    @Test("a hundred thousand open braces are refused, not a crash")
    func veryDeep() {
        #expect(throws: MathTypeset.Syntax.Parser.Failure.nestingTooDeep) {
            try MathTypeset.Syntax.Parser().parse(String(repeating: "{", count: 100_000))
        }
    }
}
