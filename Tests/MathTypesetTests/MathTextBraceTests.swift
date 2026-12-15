import MathTypeset
import Testing

/// Braces in `\text{...}` group, as in TeX: they are not drawn, they nest, and an escaped brace is the brace itself.
@Suite("Math parser: braces inside a text group")
struct MathTextBraceTests {
    static let read: [(source: String, text: String)] = [
        ("\\text{a {b} c}", "a b c"),
        ("\\text{{a}{{b}}}", "ab"),
        ("\\text{\\{x\\}}", "{x}"),
        ("\\text{a\\b}", "a\\b"),
        ("\\text{{}}x", "x"),
    ]

    @Test("braces group and are not drawn", arguments: read.indices)
    func grouped(row: Int) throws {
        #expect(try MathTypeset.Syntax.Parser().parse(Self.read[row].source).linearizedText == Self.read[row].text)
    }

    @Test("a group left open is refused", arguments: ["\\text{a {b}", "\\text{{{a}}", "\\text{a\\}"])
    func open(source: String) {
        #expect(throws: MathTypeset.Syntax.Parser.Failure.unmatchedGroup) {
            try MathTypeset.Syntax.Parser().parse(source)
        }
    }
}
