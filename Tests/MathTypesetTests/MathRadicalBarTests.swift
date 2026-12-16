import MathTypeset
import Testing

/// The bar of a root covers the whole of what is under it: it starts where the sign ends and ends where the content ends,
/// which is the right edge of the box.
@Suite("The bar of a root reaches the end of its content")
struct MathRadicalBarTests {
    private func box(_ source: String, displayStyle: Bool) throws -> MathTypeset.Layout.Box {
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
        return try layout.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: displayStyle)
    }

    @Test(
        "the bar runs from the end of the sign to the right edge of the box",
        arguments: ["\\sqrt{x}", "\\sqrt{\\pi}", "\\sqrt{x^2 + y^2}", "\\sqrt{\\frac{a}{b}}", "\\sqrt{\\sqrt{x}}", "\\sqrt{}"],
        [true, false],
    )
    func barCoversTheContent(source: String, displayStyle: Bool) throws {
        let box = try box(source, displayStyle: displayStyle)
        // The outer root comes first: the two strokes of its sign, then its bar.
        let signEnd = try #require(box.elements.compactMap { element -> Double? in
            if case let .line(_, _, x2, _, _, _) = element {
                x2
            } else {
                nil
            }
        }.dropFirst().first)
        let bar = try #require(box.elements.compactMap { element -> (start: Double, end: Double)? in
            if case let .rule(x, _, width, _, _) = element {
                (x, x + width)
            } else {
                nil
            }
        }.first)
        #expect(bar.start == signEnd)
        #expect(abs(bar.end - box.width) < 1e-9)
    }
}
