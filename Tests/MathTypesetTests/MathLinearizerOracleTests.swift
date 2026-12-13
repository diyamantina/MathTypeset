@testable import MathTypeset
import Testing

/// The linearizer against hand-written text (`docs/oracle.md`, section 6): one row for every kind of node. The expected
/// text of a row follows from the rule written next to the kind, not from a run of the code.
@Suite("Math linearizer: hand-written text for every kind of node")
struct MathLinearizerOracleTests {
    static let x = MathNode.text("x")
    static let two = MathNode.text("2")

    static let rows: [(name: String, node: MathNode, expected: String)] = [
        ("sequence", .sequence([x, two]), "x2"),
        ("empty sequence", .sequence([]), ""),
        ("text", x, "x"),
        ("upright", .upright("max error"), "max error"),
        ("symbol", .symbol(display: "≤", linearized: "<=", isBigOperator: false), "<="),
        ("fraction", .fraction(numerator: x, denominator: two), "frac(x, 2)"),
        ("radical", .radical(radicand: x), "sqrt(x)"),
        ("subscript then superscript", .scripts(base: x, subscript: two, superscript: two), "x_{2}^{2}"),
        ("no scripts", .scripts(base: x, subscript: nil, superscript: nil), "x"),
        ("base of one word", .scripts(base: .sequence([x, x]), subscript: nil, superscript: two), "xx^{2}"),
        ("base with a space", .scripts(base: .sequence([x, .space(em: 1), x]), subscript: nil, superscript: two), "(x x)^{2}"),
        ("accent", .accent(symbol: "^", linearized: "hat", isOverline: false, base: x), "hat(x)"),
        ("matrix without fences", .matrix(rows: [[x, two], [two, x]], open: "", close: "", leftAlign: false), "matrix(x, 2; 2, x)"),
        ("matrix with fences", .matrix(rows: [[x]], open: "[", close: "]", leftAlign: false), "[x]"),
        ("cases: one fence", .matrix(rows: [[x]], open: "{", close: "", leftAlign: true), "{x"),
        ("scaled delimiter", .scaledDelimiter(symbol: "(", scale: 2), "("),
        ("spaces collapse and are trimmed", .sequence([.space(em: 1), x, .space(em: 1), .space(em: -0.2), x, .space(em: 1)]), "x x"),
    ]

    @Test("every row gives its hand-written text", arguments: rows.indices)
    func row(index: Int) {
        let row = Self.rows[index]
        #expect(MathLinearizer().linearize(row.node) == row.expected, "\(row.name)")
    }
}
