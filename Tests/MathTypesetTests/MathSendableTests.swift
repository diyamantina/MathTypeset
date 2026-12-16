import Foundation
import MathTypeset
import Testing

/// Every public type has a decision about `Sendable`, written in `Knowledge/public-names.md`. The compiler checks the
/// yes: the list below does not build unless each type conforms. The sources give the list of public types, so a new one
/// without a decision fails here.
@Suite("Each public type is Sendable, or the reviewed list says why not")
struct MathSendableTests {
    /// The compiler is the oracle: a type that is not `Sendable` cannot stand in this array.
    static let sendable: [any Sendable.Type] = [
        MathTypeset.Syntax.Node.self,
        MathTypeset.Syntax.Delimited.self,
        MathTypeset.Syntax.Parser.self,
        MathTypeset.Syntax.Parser.Formula.self,
        MathTypeset.Syntax.Parser.Failure.self,
        MathTypeset.Layout.Box.self,
        MathTypeset.Layout.Run.self,
        MathTypeset.Layout.Glyph.self,
        MathTypeset.Layout.Glyph.Part.self,
        MathTypeset.Layout.Element.self,
        MathTypeset.Layout.Metrics.self,
        MathTypeset.Layout.Engine.SymbolStyle.self,
        MathTypeset.Layout.Engine.Failure.self,
        MathTypeset.Style.Color.self,
        MathTypeset.Style.Font.self,
        MathTypeset.Style.Font.Variant.self,
        MathTypeset.Speech.Linearizer.self,
        MathTypeset.OpenType.ByteReader.self,
        MathTypeset.OpenType.Failure.self,
        MathTypeset.OpenType.Table.self,
        MathTypeset.OpenType.Table.Parser.self,
        MathTypeset.OpenType.Table.Constants.self,
        MathTypeset.OpenType.Table.Constants.ValueName.self,
        MathTypeset.OpenType.Table.ValueRecord.self,
        MathTypeset.OpenType.Table.GlyphValueRecord.self,
        MathTypeset.OpenType.Table.GlyphInfo.self,
        MathTypeset.OpenType.Table.KernRecord.self,
        MathTypeset.OpenType.Table.Kern.self,
        MathTypeset.OpenType.Table.Variants.self,
        MathTypeset.OpenType.Table.GlyphConstruction.self,
        MathTypeset.OpenType.Table.GlyphVariant.self,
        MathTypeset.OpenType.Table.GlyphAssembly.self,
        MathTypeset.OpenType.Table.GlyphPart.self,
        MathTypeset.OpenType.Outlines.self,
        MathTypeset.OpenType.Outline.self,
        MathTypeset.OpenType.Outline.Element.self,
        MathTypeset.OpenType.Outline.Point.self,
        MathTypeset.OpenType.Outline.Bounds.self,
    ]

    /// The rows of the table under the heading "Sendable": the type's name and its decision.
    static func decisions() throws -> [String: String] {
        let text = try String(contentsOf: MathTortureTests.root.appendingPathComponent("Knowledge/public-names.md"), encoding: .utf8)
        let section = try #require(text.components(separatedBy: "\n## Sendable\n").dropFirst().first)
        var rows: [String: String] = [:]
        for line in section.components(separatedBy: "\n## ")[0].split(separator: "\n") where line.hasPrefix("| `") {
            let cells = line.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            rows[cells[0].replacingOccurrences(of: "`", with: "")] = cells[1]
        }
        return rows
    }

    /// One type to a file, named after it: the files that extend publicly and hold more than an empty namespace.
    static func publicTypes() throws -> Set<String> {
        let sources = MathTortureTests.root.appendingPathComponent("Sources/MathTypeset")
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var names: Set<String> = []
        for case let file as URL in files where file.pathExtension == "swift" {
            let text = try String(contentsOf: file, encoding: .utf8)
            let name = file.deletingPathExtension().lastPathComponent
            if text.contains("public extension"), !text.contains("enum \(name.components(separatedBy: ".").last ?? "") {}") {
                names.insert(name)
            }
        }
        return names
    }

    @Test("every public type has a decision, and the list names no other type")
    func everyTypeIsDecided() throws {
        let types = try Self.publicTypes()
        #expect(types.count > 30, "found only \(types.count): the reading of the sources is broken")
        let decisions = try Self.decisions()
        #expect(Set(decisions.keys) == types)
        let refused = decisions.filter { $0.value != "yes" }.map { "\($0.key), \($0.value)" }.sorted()
        print("Sendable: \(decisions.count) public types, \(decisions.count - refused.count) yes, \(refused.count) no")
        refused.forEach { print("  \($0)") }
    }

    @Test("the types marked yes are the ones the compiler accepts")
    func yesIsCompiled() throws {
        let compiled = Set(Self.sendable.map { String(String(reflecting: $0).dropFirst("MathTypeset.".count)) })
        #expect(try Set(Self.decisions().filter { $0.value == "yes" }.keys) == compiled)
    }

    @Test("a type marked no gives its reason")
    func noHasAReason() throws {
        #expect(try Self.decisions().values.allSatisfy { $0 == "yes" || $0.hasPrefix("no: ") })
    }
}
