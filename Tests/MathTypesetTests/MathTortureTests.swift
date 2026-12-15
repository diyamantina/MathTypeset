import Foundation
import MathTypeset
import Testing

/// The torture test (issue 9) and the determinism check on one machine (issue 10): `Tests/Torture/formulas.tex` is
/// laid out and written as text, and compared byte for byte with `Tests/Torture/expected.txt`. A change of behaviour
/// changes that file, and the change is reviewed as a diff.
@Suite("Torture: every command and every edge, byte for byte against the committed answer")
struct MathTortureTests {
    static var root: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }

    static func formulas() throws -> [String] {
        let text = try String(contentsOf: root.appendingPathComponent("Tests/Torture/formulas.tex"), encoding: .utf8)
        return text.split(separator: "\n").map(String.init).filter { !$0.hasPrefix("%") }
    }

    static func output() throws -> String {
        try formulas().map(MathTortureSerialization.report).joined()
    }

    @Test("the output of the torture formulas is the committed one")
    func committedAnswer() throws {
        let actual = try Self.output()
        let expectedURL = Self.root.appendingPathComponent("Tests/Torture/expected.txt")
        let expected = (try? String(contentsOf: expectedURL, encoding: .utf8)) ?? ""
        if actual != expected {
            // Left for the review of the diff, under the test's temporary folder.
            let folder = ProcessInfo.processInfo.environment["TMPDIR"] ?? NSTemporaryDirectory()
            try actual.write(toFile: folder + "/mathtypeset-torture-actual.txt", atomically: true, encoding: .utf8)
        }
        let first = zip(actual.split(separator: "\n"), expected.split(separator: "\n")).first { $0 != $1 }
        #expect(actual == expected, "first differing line: \(String(describing: first))")
    }

    @Test("a second run in the same process gives the same bytes")
    func twice() throws {
        #expect(try Self.output() == Self.output())
    }

    /// The command names the parser knows, read from its source: the keys of its tables and the cases of its switch.
    static func commandsOfTheParser() throws -> Set<String> {
        let source = try String(contentsOf: root.appendingPathComponent("Sources/MathTypeset/Syntax/MathTypeset.Syntax.Parser.Scanner.swift"), encoding: .utf8)
        var names: Set<String> = []
        for line in source.split(separator: "\n") {
            let code = line.trimmingCharacters(in: .whitespaces)
            let isEntry = code.hasPrefix("\"") || code.hasPrefix("case \"")
            guard isEntry else { continue }
            // Each quoted word followed by a colon or a comma on an entry line.
            let parts = code.components(separatedBy: "\"")
            for index in stride(from: 1, to: parts.count, by: 2) {
                let word = parts[index]
                let after = index + 1 < parts.count ? parts[index + 1] : ""
                if !word.isEmpty, word.allSatisfy(\.isLetter), after.hasPrefix(":") || after.hasPrefix(",") {
                    // The linearized text of a table row is not a command: a row starts with its command.
                    if code.hasPrefix("case ") || code.hasPrefix("\"\(word)\":") || code.contains("\"\(word)\": 1.")
                        || code.contains("\"\(word)\": 2.") || code.contains("\"\(word)\": 3.")
                    {
                        names.insert(word)
                    }
                }
            }
        }
        return names
    }

    @Test("every command the parser knows is in the torture formulas")
    func everyCommand() throws {
        let formulas = try Self.formulas().joined(separator: "\n")
        let commands = try Self.commandsOfTheParser()
        #expect(commands.count > 150, "found only \(commands.count): the reading of the parser's source is broken")
        // Whole control words only: `\big` is not found inside `\bigg`.
        let used = Set(formulas.components(separatedBy: "\\").dropFirst().map { String($0.prefix(while: \.isLetter)) })
        let missing = commands.filter { name in
            !used.contains(name) && !formulas.contains("{\(name)}")
        }
        #expect(missing.isEmpty, "not in the torture formulas: \(missing.sorted())")
    }
}
