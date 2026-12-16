import MathTypeset
import Testing

/// An operator written as a word (`\lim`) takes its limits above and below in display style, as a sum does, but the word
/// keeps the size of the text. Only the signs grow.
@Suite("Display style: an operator written as a word keeps the size of the text")
struct MathWordOperatorSizeTests {
    private func operatorSize(_ command: String) throws -> Double {
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
        let node = try MathTypeset.Syntax.Parser().parse(command + "_0").root
        let box = try layout.layout(node, size: 10, displayStyle: true)
        return try #require(box.elements.compactMap { element -> Double? in
            if case let .text(run, _, _) = element {
                run.size
            } else {
                nil
            }
        }.first)
    }

    @Test("a word is as large as the text", arguments: ["\\lim", "\\max", "\\min", "\\sup", "\\inf"])
    func word(command: String) throws {
        #expect(try operatorSize(command) == 10)
    }

    @Test(
        "a sign is drawn at the display size",
        arguments: ["\\sum", "\\prod", "\\coprod", "\\int", "\\oint", "\\bigcup", "\\bigcap"],
    )
    func sign(command: String) throws {
        #expect(try operatorSize(command) == 11.5)
    }
}
