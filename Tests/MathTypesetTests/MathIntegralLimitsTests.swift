import MathTypeset
import Testing

/// The integrals are `\nolimits` operators of TeX: their scripts stand beside the sign in display style too, while the
/// sum, the product and `\lim` take theirs above and below.
@Suite("Display style: an integral's limits are beside it")
struct MathIntegralLimitsTests {
    private func runs(_ source: String) throws -> [(text: String, x: Double, y: Double, size: Double)] {
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
        let box = try layout.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: true)
        return box.elements.compactMap { element in
            if case let .text(run, x, y) = element {
                (run.text, x, y, run.size)
            } else {
                nil
            }
        }
    }

    @Test("both scripts of an integral start right of the sign, which keeps its display size", arguments: ["\\int", "\\oint"])
    func beside(command: String) throws {
        let parts = try runs(command + "_0^1")
        #expect(parts.count == 3)
        let sign = parts[0]
        #expect(sign.x == 0)
        #expect(sign.size > 10)
        let signEnd = sign.size * 0.5
        #expect(parts.dropFirst().allSatisfy { $0.x >= signEnd })
        #expect(parts.first { $0.text == "1" }?.y ?? 0 > 0)
        #expect(parts.first { $0.text == "0" }?.y ?? 0 < 0)
    }

    @Test("the other big operators keep their limits above and below", arguments: ["\\sum", "\\prod", "\\bigcup", "\\lim"])
    func aboveAndBelow(command: String) throws {
        let parts = try runs(command + "_0^1")
        let sign = parts[0]
        let signEnd = sign.x + Double(sign.text.count) * sign.size * 0.5
        #expect(parts.dropFirst().allSatisfy { $0.x < signEnd })
    }
}
