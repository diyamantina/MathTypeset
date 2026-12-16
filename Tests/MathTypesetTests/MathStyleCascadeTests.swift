@testable import MathTypeset
import Testing

/// The four styles of a formula and their cramped forms, against numbers worked out by hand from `tex.web`, the source of
/// TeX: the style of each part from section 702, the size of each style from section 703, the height of a superscript from
/// section 758. Written before the code.
///
/// The text is 10 units large and the font is the one of `MathTableFixture`: a script is 70 percent of the text and a
/// script of a script 50 percent, so every digit below is 10, 7 or 5 units large. A formula is written with digits, each
/// used once, so that a digit names its place.
@Suite("The four styles of a formula and their cramped forms")
struct MathStyleCascadeTests {
    struct Sizes: Sendable, CustomTestStringConvertible {
        let source: String
        /// The sizes of the digits 1, 2, 3 and so on, when the formula stands on a line of its own, and in a line of text.
        let display: [Double]
        let text: [Double]
        var testDescription: String {
            source
        }
    }

    static let sizes: [Sizes] = [
        // The parts of a displayed fraction are as large as the text; those of one in a line are scripts.
        Sizes(source: #"\frac{1}{2}"#, display: [10, 10], text: [7, 7]),
        Sizes(source: #"\frac{\frac{1}{2}}{3}"#, display: [7, 7, 10], text: [5, 5, 7]),
        Sizes(source: #"\frac{1}{\frac{2}{3}}"#, display: [10, 7, 7], text: [7, 5, 5]),
        Sizes(source: #"\frac{\frac{\frac{1}{2}}{3}}{4}"#, display: [5, 5, 7, 10], text: [5, 5, 5, 7]),
        // Scripts stop getting smaller at the second level.
        Sizes(source: "1^{2^{3^{4}}}", display: [10, 7, 5, 5], text: [10, 7, 5, 5]),
        Sizes(source: "1_{2_{3_{4}}}", display: [10, 7, 5, 5], text: [10, 7, 5, 5]),
        Sizes(source: #"1^{\frac{2}{3}}"#, display: [10, 5, 5], text: [10, 5, 5]),
        Sizes(source: #"\frac{1^{2}}{3}"#, display: [10, 7, 10], text: [7, 5, 7]),
        // A root and a line above cramp their content and keep its size.
        Sizes(source: #"\sqrt{1}"#, display: [10], text: [10]),
        Sizes(source: #"\sqrt{\sqrt{1}}"#, display: [10], text: [10]),
        Sizes(source: #"\sqrt{\frac{1}{2}}"#, display: [10, 10], text: [7, 7]),
        Sizes(source: #"\overline{\frac{1}{2}}"#, display: [10, 10], text: [7, 7]),
        Sizes(source: #"1^{\sqrt{2}}"#, display: [10, 7], text: [10, 7]),
        // The limits of an operator are scripts, above and below it or beside it.
        Sizes(source: #"\sum_{1^{2}}^{3}4"#, display: [7, 5, 7, 10], text: [7, 5, 7, 10]),
        Sizes(source: #"\lim_{\frac{1}{2}}3"#, display: [5, 5, 10], text: [5, 5, 10]),
        // The cells of a matrix are in the text style; a frame starts the display style again.
        Sizes(source: #"\begin{pmatrix}1&\frac{2}{3}\end{pmatrix}"#, display: [10, 7, 7], text: [10, 7, 7]),
        Sizes(source: #"\boxed{\frac{1}{2}}"#, display: [10, 10], text: [10, 10]),
        Sizes(source: #"\textcolor{red}{\frac{1}{2}}"#, display: [10, 10], text: [7, 7]),
    ]

    struct Digit {
        let size: Double
        let x: Double
        let y: Double
    }

    /// Each digit of the formula by its value, with the fixture's font.
    private func digits(_ source: String, display: Bool) throws -> [Int: Digit] {
        let metrics = MathTypeset.Layout.Metrics.openType(constants: MathMetricsOracleTests.constants(), unitsPerEm: 1000)
        let engine = MathTypeset.Layout.Engine(
            font: .regular,
            color: .black,
            measureText: { Double($0.text.count) * $0.size * 0.5 },
            metrics: metrics,
        )
        let box = try engine.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: display)
        var found: [Int: Digit] = [:]
        for case let .text(run, x, y) in box.elements {
            if let digit = Int(run.text) {
                #expect(found[digit] == nil, "\(digit) is drawn twice")
                found[digit] = Digit(size: run.size, x: x, y: y)
            }
        }
        return found
    }

    @Test("each part has the size of its style", arguments: sizes)
    func sizeOfEachPart(_ row: Sizes) throws {
        for (display, wanted) in [(true, row.display), (false, row.text)] {
            let found = try digits(row.source, display: display)
            let sizes = found.keys.sorted().compactMap { found[$0]?.size }
            #expect(sizes.count == wanted.count, "display \(display)")
            #expect(zip(sizes, wanted).allSatisfy { abs($0 - $1) < 1e-9 }, "display \(display): \(sizes), by hand \(wanted)")
        }
    }

    /// The superscript 2 stands on the base 1. The font raises it by 121 thousandths of the size of the base, and by 124 in
    /// a cramped style.
    @Test("a superscript stands lower where the style is cramped", arguments: [
        ("1^{2}", 1.21),
        (#"\frac{1^{2}}{3}"#, 1.21),
        (#"\frac{3}{1^{2}}"#, 1.24),
        (#"\sqrt{1^{2}}"#, 1.24),
        (#"\overline{1^{2}}"#, 1.24),
        (#"\sqrt{\frac{1^{2}}{3}}"#, 1.24),
        ("3^{1^{2}}", 0.847),
        ("3_{1^{2}}", 0.868),
        (#"\sqrt{3^{1^{2}}}"#, 0.868),
    ])
    func crampedSuperscript(source: String, rise: Double) throws {
        let found = try digits(source, display: true)
        let base = try #require(found[1])
        let script = try #require(found[2])
        #expect(abs(script.y - base.y - rise) < 1e-9, "\(script.y - base.y), by hand \(rise)")
    }

    /// From the left of 1 to the left of 2 in `1+2`: two characters of half their size, and two medium spaces of 4/18 of the
    /// size where the style is display or text.
    @Test("the spaces around a plus sign are there in the text style and not in the script styles", arguments: [
        (#"\frac{1+2}{3}"#, true, 10 + 2 * 40.0 / 18),
        (#"\frac{1+2}{3}"#, false, 7),
        (#"\frac{\frac{1+2}{3}}{4}"#, true, 7),
        ("3^{1+2}", true, 7),
    ])
    func spaces(source: String, display: Bool, distance: Double) throws {
        let found = try digits(source, display: display)
        let first = try #require(found[1])
        let second = try #require(found[2])
        #expect(abs(second.x - first.x - distance) < 1e-9, "\(second.x - first.x), by hand \(distance)")
    }
}

/// The five rules of section 702 of `tex.web`, worked out by hand for each of the eight styles. TeX numbers them: 0 display,
/// 2 text, 4 script, 6 script of a script, and one more for the cramped form. Written after the code, unlike the suite above,
/// and worked out from the five macros of that section (`cramped_style`, `sub_style`, `sup_style`, `num_style`, `denom_style`).
@Suite("The styles of the parts of a formula, for each of the eight styles")
struct MathStyleTableTests {
    private func number(_ style: MathTypeset.Layout.TeXStyle) -> Int {
        style.level.rawValue * 2 + (style.isCramped ? 1 : 0)
    }

    @Test("each rule gives the style of the table", arguments: [
        // style, cramped, superscript, subscript, numerator, denominator
        [0, 1, 4, 5, 2, 3],
        [1, 1, 5, 5, 3, 3],
        [2, 3, 4, 5, 4, 5],
        [3, 3, 5, 5, 5, 5],
        [4, 5, 6, 7, 6, 7],
        [5, 5, 7, 7, 7, 7],
        [6, 7, 6, 7, 6, 7],
        [7, 7, 7, 7, 7, 7],
    ])
    func rules(row: [Int]) throws {
        let level = try #require(MathTypeset.Layout.TeXStyle.Level(rawValue: row[0] / 2))
        let style = MathTypeset.Layout.TeXStyle(level: level, isCramped: row[0] % 2 == 1)
        let parts = [style, style.cramped, style.superscript, style.subscript, style.numerator, style.denominator]
        #expect(parts.map(number) == row)
    }
}
