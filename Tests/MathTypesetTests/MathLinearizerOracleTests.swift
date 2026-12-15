@testable import MathTypeset
import Testing

/// The linearizer against hand-written text (`docs/oracle.md`, section 6): one row for every kind of node. The expected
/// text of a row follows from the rule written next to the kind, not from a run of the code.
@Suite("Math linearizer: hand-written text for every kind of node")
struct MathLinearizerOracleTests {
    static let x = MathTypeset.Syntax.Node.text("x")
    static let two = MathTypeset.Syntax.Node.text("2")

    static let rows: [(name: String, node: MathTypeset.Syntax.Node, expected: String)] = [
        ("sequence", .sequence([x, two]), "x2"),
        ("empty sequence", .sequence([]), ""),
        ("text", x, "x"),
        ("upright", .upright("max error"), "max error"),
        ("symbol", .symbol(display: "≤", linearized: "<=", isBigOperator: false), "<="),
        ("fraction", .fraction(numerator: x, denominator: two), "frac(x, 2)"),
        ("radical", .radical(radicand: x), "sqrt(x)"),
        ("subscript then superscript", .scripts(base: x, subscript: two, superscript: two), "x_{2}^{2}"),
        ("no scripts", .scripts(base: x, subscript: nil, superscript: nil), "x"),
        // A base of several atoms is bracketed, so that `{ab}^2` does not read as `ab^2`.
        ("base of two atoms", .scripts(base: .sequence([x, x]), subscript: nil, superscript: two), "(xx)^{2}"),
        ("base of one atom", .scripts(base: .sequence([x]), subscript: nil, superscript: two), "x^{2}"),
        ("one atom and a space", .scripts(base: .sequence([x, .space(em: 1)]), subscript: nil, superscript: two), "x^{2}"),
        ("nested group", .scripts(base: .sequence([.sequence([x, two])]), subscript: two, superscript: nil), "(x2)_{2}"),
        (
            "base inside its own fences",
            .scripts(base: .sequence([.text("("), x, two, .text(")")]), subscript: nil, superscript: two),
            "(x2)^{2}"
        ),
        (
            "two fenced parts are not one fence",
            .scripts(base: .sequence([.text("("), x, .text(")"), .text("("), x, .text(")")]), subscript: nil, superscript: two),
            "((x)(x))^{2}"
        ),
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
        #expect(MathTypeset.Speech.Linearizer().linearize(row.node) == row.expected, "\(row.name)")
    }
}
