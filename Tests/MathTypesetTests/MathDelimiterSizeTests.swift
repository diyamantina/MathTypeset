@testable import MathTypeset
import Testing

/// The size of the brackets of `\left` and `\right`, against numbers worked out by hand from `tex.web`, section 762. Written
/// before the code.
///
/// TeX takes the longer of the two distances from the axis to the top and to the bottom of the content. The bracket has to
/// cover 901 thousandths of twice that distance (`\delimiterfactor`), and may miss at most 5 points of it at a size of 10
/// (`\delimitershortfall`); both numbers are those of `plain.tex`. The text is 10 units large and the font is the one of
/// `MathTableFixture`: the axis is at 1.03, a fraction bar is 2.02 thick, and the gaps of a displayed fraction are 1.99
/// above and 2.08 below. A line of text is 7.2 high and 2.2 deep.
@Suite("The brackets of left and right grow with their content")
struct MathDelimiterSizeTests {
    private func runs(_ source: String, display: Bool = true) throws -> [(text: String, size: Double, x: Double, y: Double)] {
        let metrics = MathTypeset.Layout.Metrics.openType(constants: MathMetricsOracleTests.constants(), unitsPerEm: 1000)
        let engine = MathTypeset.Layout.Engine(
            font: .regular,
            color: .black,
            measureText: { Double($0.text.count) * $0.size * 0.5 },
            metrics: metrics,
        )
        let box = try engine.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: display)
        return box.elements.compactMap { element in
            if case let .text(run, x, y) = element {
                (run.text, run.size, x, y)
            } else {
                nil
            }
        }
    }

    /// The fraction reaches 1.03 + 1.01 + 1.99 + 2.2 + 7.2 = 13.43 above the baseline and
    /// -(1.03 - 1.01 - 2.08 - 7.2) + 2.2 = 11.46 below it. From the axis that is 12.40 up and 12.49 down. The bracket covers
    /// 12.49 * 901 / 500 = 22.50698, which is more than 2 * 12.49 - 5 = 19.98. An ordinary bracket is as tall as its size
    /// and has its middle at a quarter of it, so its baseline is at 1.03 - 22.50698 / 4.
    @Test("around a displayed fraction both brackets have the size of the rule, with their middle on the axis", arguments: [
        (#"\left(\frac{1}{2}\right)"#, "(", ")"),
        (#"\left[\frac{1}{2}\right]"#, "[", "]"),
    ])
    func fraction(source: String, open: String, close: String) throws {
        let found = try runs(source)
        for bracket in [open, close] {
            let run = try #require(found.first { $0.text == bracket })
            #expect(abs(run.size - 22.50698) < 1e-9, "\(run.size)")
            #expect(abs(run.y - (1.03 - 22.50698 / 4)) < 1e-9, "\(run.y)")
        }
    }

    /// Four times the height: the shortfall decides once 2 * d - 5 is more than 1.802 * d, from d = 25.25 on. Two fractions
    /// in each other's numerators are not that tall, so the rule is asked directly.
    @Test("far from the axis the shortfall decides", arguments: [(12.49, 22.50698), (25, 45.05), (30, 55), (100, 195)])
    func rule(distance: Double, wanted: Double) {
        let size = MathTypeset.Layout.Metrics.default.delimiterSize(covering: distance, size: 10)
        #expect(abs(size - wanted) < 1e-9, "\(size)")
    }

    /// The fraction stands after the bracket in the middle and decides for all three. Each is half as wide as its size, 11.25349, and the digit is 5 wide.
    @Test("a bracket in the middle is as tall as the outer two, whichever part is the tall one")
    func middle() throws {
        let found = try runs(#"\left(1\middle|\frac{1}{2}\right)"#)
        #expect(found.map(\.text) == ["(", "1", "|", "1", "2", ")"])
        for run in [found[0], found[2], found[5]] {
            #expect(abs(run.size - 22.50698) < 1e-9 && abs(run.y - (1.03 - 22.50698 / 4)) < 1e-9, "\(run)")
        }
        #expect(abs(found[2].x - 16.25349) < 1e-9, "\(found[2].x)")
    }

    @Test("several in one pair, a missing one, and one line of text")
    func middles() throws {
        let tree = try MathTypeset.Syntax.Parser().parse(#"\left(a\middle|b\middle.c\right]"#)
        #expect(tree.root == .delimited(.init(
            open: "(",
            body: .text("a"),
            continuations: [.init(bracket: "|", body: .text("b")), .init(bracket: nil, body: .text("c"))],
            close: "]",
        )))
        #expect(tree.linearizedText == "(a|bc]")
        #expect(try runs(#"\left(a\middle|b\right)"#).allSatisfy { $0.size == 10 && $0.y == 0 })
    }

    @Test("outside a pair, in a group inside it and without its bracket it is refused by name", arguments: [
        #"a \middle| b"#, #"\left( {a \middle| b} \right)"#, #"\left( a \middle"#,
    ])
    func refusedMiddle(source: String) {
        let failure = #expect(throws: MathTypeset.Syntax.Parser.Failure.self) { try MathTypeset.Syntax.Parser().parse(source) }
        #expect(failure.map { String(describing: $0).contains("middle") } == true, "\(String(describing: failure))")
    }

    @Test("around a line of text a bracket stays as it is", arguments: [#"\left(1\right)"#, #"\left(1+2\right)"#])
    func line(source: String) throws {
        for run in try runs(source) {
            #expect(run.size == 10 && run.y == 0, "\(run)")
        }
    }

    @Test("a missing side is missing in the tree, and the other side grows")
    func missingSide() throws {
        let tree = try MathTypeset.Syntax.Parser().parse(#"\left.1\right)"#).root
        #expect(tree == .delimited(.init(open: nil, body: .text("1"), close: ")")))
        let found = try runs(#"\left.\frac{1}{2}\right)"#)
        #expect(found.map(\.text) == ["1", "2", ")"])
        #expect(abs((found.last?.size ?? 0) - 22.50698) < 1e-9)
    }

    /// Section 706: a missing side still takes `\nulldelimiterspace`, 1.2 points at a size of 10. Section 1191: the pair is
    /// one inner atom, so a digit before it stands a thin space of 3/18 of the size away.
    @Test("the spaces around the pair")
    func spaces() throws {
        let missing = try runs(#"\left.1\right)"#)
        #expect(abs((missing.first?.x ?? 0) - 1.2) < 1e-9)
        let after = try runs(#"1\left(2\right)"#)
        #expect(abs(after[1].x - (5 + 30.0 / 18)) < 1e-9, "\(after[1].x)")
    }

    /// Section 756: a script of a tall base is placed by the height of the base, less a drop that the font gives. The
    /// fixture's drop is 100 + 3 * 10 = 130 thousandths, of the size of the base's text.
    @Test("an exponent stands at the top of a tall pair")
    func exponent() throws {
        let found = try runs(#"\left(\frac{1}{2}\right)^3"#)
        let three = try #require(found.first { $0.text == "3" })
        #expect(abs(three.y - (13.43 - 1.3)) < 1e-9, "\(three.y)")
    }
}
