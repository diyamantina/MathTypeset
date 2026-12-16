import MathTypeset
import Testing

/// `\boxed` and `\textcolor`: the frame is a closed form of the content's box, the colour that of the named table.
@Suite("Math boxed and textcolor")
struct MathBoxedColorTests {
    static let size = 10.0
    static let red = MathTypeset.Style.Color(red: 1, green: 0, blue: 0)

    static func box(_ source: String, displayStyle: Bool = false) throws -> MathTypeset.Layout.Box {
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
        return try layout.layout(MathTypeset.Syntax.Parser().parse(source).root, size: size, displayStyle: displayStyle)
    }

    static func inks(_ box: MathTypeset.Layout.Box) -> [MathTypeset.Style.Color] {
        box.elements.map { element in
            switch element {
            case let .text(run, _, _): run.color
            case let .glyph(glyph, _, _): glyph.color
            case let .rule(_, _, _, _, color): color
            case let .line(_, _, _, _, _, color): color
            }
        }
    }

    @Test(
        "the frame stands 0.34 of the size outside the content on every side",
        arguments: ["x", "a+b", "\\frac{a}{b}", "\\sqrt{x}", "x_i^2", "\\sum_i"],
    )
    func frame(content: String) throws {
        let inner = try Self.box(content, displayStyle: true)
        let framed = try Self.box("\\boxed{\(content)}")
        let thickness = 0.4
        let inset = 3.4

        #expect(framed.width == inner.width + inset * 2)
        #expect(framed.height == inner.height + inset)
        #expect(framed.depth == inner.depth + inset)
        let rules = Array(framed.elements.prefix(4))
        #expect(rules == [
            .rule(x: 0, y: framed.height - thickness, width: framed.width, height: thickness, color: .black),
            .rule(x: 0, y: -framed.depth, width: framed.width, height: thickness, color: .black),
            .rule(x: 0, y: -framed.depth, width: thickness, height: framed.height + framed.depth, color: .black),
            .rule(x: framed.width - thickness, y: -framed.depth, width: thickness, height: framed.height + framed.depth, color: .black),
        ])
        #expect(framed.elements.count == inner.elements.count + 4)
    }

    @Test("textcolor colours the text and the rules of its group and nothing else")
    func colour() throws {
        #expect(try Self.inks(Self.box("\\textcolor{red}{\\boxed{x}}")) == Array(repeating: Self.red, count: 5))
        #expect(try Self.inks(Self.box("\\textcolor{red}{\\sqrt{x}} y")) == Array(repeating: Self.red, count: 4) + [.black])
        #expect(try Self.inks(Self.box("\\textcolor{red}{a \\textcolor{blue}{b} c}"))
            == [Self.red, MathTypeset.Style.Color(red: 0, green: 0, blue: 1), Self.red])
    }

    @Test("colour moves nothing")
    func geometry() throws {
        let plain = try Self.box("\\frac{a}{b}")
        let coloured = try Self.box("\\textcolor{red}{\\frac{a}{b}}")
        #expect(plain.width == coloured.width)
        #expect(plain.height == coloured.height)
        #expect(plain.depth == coloured.depth)
    }

    @Test(
        "the text of a box names it, and a colour is not spoken",
        arguments: [
            ("\\boxed{x}", "boxed(x)"),
            ("\\textcolor{red}{c}\\boxed{x}", "cboxed(x)"),
            ("\\boxed{x}^2", "boxed(x)^{2}"),
            ("\\textcolor{red}{ab}^2", "(ab)^{2}"),
        ],
    )
    func spoken(source: String, text: String) throws {
        #expect(try MathTypeset.Syntax.Parser().parse(source).linearizedText == text)
    }
}
