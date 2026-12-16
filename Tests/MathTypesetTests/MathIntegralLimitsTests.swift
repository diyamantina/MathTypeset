import MathTypeset
import Testing

/// In display style every operator with limits, the integrals included, has them centred above and below its sign. TeX
/// sets an integral's limits beside it; the owner compared both on the page on 2026-12-16 and chose this look.
@Suite("Display style: the limits of an operator are above and below it")
struct MathIntegralLimitsTests {
    private func runs(_ source: String, displayStyle: Bool) throws -> [(text: String, x: Double, y: Double, size: Double)] {
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
        let box = try layout.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: displayStyle)
        return box.elements.compactMap { element in
            if case let .text(run, x, y) = element {
                (run.text, x, y, run.size)
            } else {
                nil
            }
        }
    }

    @Test(
        "both limits are centred on the sign, one above it and one below it",
        arguments: ["\\int", "\\oint", "\\sum", "\\prod", "\\bigcup", "\\lim"],
    )
    func aboveAndBelow(command: String) throws {
        let parts = try runs(command + "_0^1", displayStyle: true)
        #expect(parts.count == 3)
        let sign = try #require(parts.first)
        let upper = try #require(parts.first { $0.text == "1" })
        let lower = try #require(parts.first { $0.text == "0" })
        #expect(sign.size > 10)
        let middle = sign.x + Double(sign.text.count) * sign.size * 0.5 / 2
        for limit in [upper, lower] {
            #expect(abs(limit.x + limit.size * 0.5 / 2 - middle) < 1e-9)
        }
        // Clear of the sign's line, not squeezed beside its middle: the sign's own size is the least distance between them.
        #expect(upper.y > 0)
        #expect(lower.y < 0)
        #expect(upper.y - lower.y > sign.size)
    }

    @Test("in a line of text the limits of an integral stay beside it", arguments: ["\\int", "\\oint"])
    func besideInText(command: String) throws {
        let parts = try runs(command + "_0^1", displayStyle: false)
        let sign = try #require(parts.first)
        #expect(parts.count == 3)
        #expect(parts.dropFirst().allSatisfy { $0.x >= sign.x + sign.size * 0.5 })
    }
}
