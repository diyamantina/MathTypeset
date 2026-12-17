import Foundation
@testable import MathTypeset
import Testing

/// Issue 4: `docs/grammar.md` is the answer key. Its name lists are the parser's tables, its productions parse, and what
/// it says is refused is refused.
@Suite("Math grammar")
struct MathGrammarTests {
    /// The words of the fenced block ```` ```text <label> ```` of the grammar.
    static func listed(_ label: String) throws -> Set<String> {
        let path = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("docs/grammar.md")
        let text = try String(contentsOf: path, encoding: .utf8)
        let parts = text.components(separatedBy: "```text \(label)\n")
        try #require(parts.count == 2, "no block \(label)")
        let block = parts[1].components(separatedBy: "```")[0]
        return Set(block.split { $0 == " " || $0 == "\n" }.map(String.init))
    }

    @Test("the lists of the grammar are the tables of the parser")
    func tables() throws {
        typealias Scanner = MathTypeset.Syntax.Parser.Scanner
        #expect(try Self.listed("symbols") == Set(Scanner.symbols.keys))
        #expect(try Self.listed("accents") == Set(Scanner.accents.keys))
        #expect(try Self.listed("wide accents") == Set(Scanner.wideAccents.keys))
        #expect(try Self.listed("colors") == Set(Scanner.colors.keys))
        #expect(try Self.listed("scales") == Set(Scanner.delimiterScales.keys))
        #expect(try Self.listed("environments") == Set(Scanner.matrixEnvironments.keys))
        #expect(try Self.listed("delimiters") == Set(Scanner.characterDelimiters.keys.map(String.init)))
        #expect(try Self.listed("named-delimiters") == Set(Scanner.namedDelimiters.keys))
    }

    @Test("every listed name parses")
    func names() throws {
        var formulas = try Self.listed("symbols").map { "\\\($0)" }
        formulas += try Self.listed("accents").union(Self.listed("wide accents")).map { "\\\($0){x}" }
        formulas += try Self.listed("colors").map { "\\textcolor{\($0)}{x}" }
        formulas += try Self.listed("scales").map { "\\\($0)( x" }
        formulas += try Self.listed("environments").map { "\\begin{\($0)} a & b \\\\ c & d \\end{\($0)}" }
        formulas += try Self.listed("delimiters").map { "\\left\($0) x \\right\($0)" }
        formulas += try Self.listed("named-delimiters").map { "\\left\\\($0) x \\right\\\($0)" }
        for formula in formulas {
            #expect(throws: Never.self, "\(formula)") {
                _ = try MathTypeset.Syntax.Parser().parse(formula)
            }
        }
    }

    @Test(
        "every production parses",
        arguments: [
            "x", "x y", "x^2", "x_i", "x_i^2", "x^2_i", "x^{a b}", "{a b}", "\\frac{a}{b}", "\\sqrt{x}",
            "\\operatorname{rank} A", "\\text{if } x", "a \\quad b \\qquad c", "\\{ \\} \\_ \\^ \\\\ \\$",
            "a\\,b\\:c\\;d\\!e\\ f", "\\begin{matrix} a \\end{matrix}", "\\boxed{x}", "\\textcolor{red}{x}",
        ],
    )
    func productions(formula: String) {
        #expect(throws: Never.self) {
            _ = try MathTypeset.Syntax.Parser().parse(formula)
        }
    }

    @Test(
        "what the grammar refuses is refused",
        arguments: [
            ("", MathTypeset.Syntax.Parser.Failure.emptyFormula),
            ("x^1^2", .duplicateScript("^")),
            ("x^", .missingScriptBody("^")),
            ("\\sqrt[3]{x}", .missingRequiredGroup("sqrt")),
            ("\\left( x", .missingRightDelimiter),
            ("\\left x", .missingDelimiter("left")),
            ("{x", .unmatchedGroup),
            ("x}", .unexpectedGroupClose),
            ("\\begin{matrix} a \\end{pmatrix}", .unmatchedGroup),
            ("\\begin{align} a \\end{align}", .unsupportedControlWord("begin{align}")),
            ("\\right)", .unsupportedControlWord("right")),
            ("\\end{matrix}", .unsupportedControlWord("end")),
            ("\\newcommand", .unsupportedControlWord("newcommand")),
            ("\\boxed x", .missingRequiredGroup("boxed")),
            ("\\textcolor{red} x", .missingRequiredGroup("textcolor")),
            ("\\textcolor{rouge}{x}", .unknownColor("rouge")),
        ],
    )
    func refused(
        formula: String,
        error: MathTypeset.Syntax.Parser.Failure,
    ) {
        #expect(throws: error) {
            _ = try MathTypeset.Syntax.Parser().parse(formula)
        }
    }

    @Test(
        "a common command outside the subset is refused by name",
        arguments: [
            "binom", "dfrac", "tfrac", "mathbf", "mathbb", "mathrm", "mathcal", "overset", "underset", "underline",
            "overbrace", "lfloor", "rfloor", "lceil", "rceil", "vdots", "ddots", "color", "setminus", "cong",
            "perp", "neg", "implies", "iff", "sinh", "cosh", "det", "arg", "dim", "limits", "displaystyle",
        ],
    )
    func unsupported(name: String) {
        #expect(throws: MathTypeset.Syntax.Parser.Failure.unsupportedControlWord(name)) {
            _ = try MathTypeset.Syntax.Parser().parse("\\\(name)")
        }
    }
}
