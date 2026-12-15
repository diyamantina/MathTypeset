import MathTypeset
import Testing

/// Which glyph a typed character of a formula is drawn with, as plain TeX decides it. DOCUMENTED (`plain.tex` and its note on INITEX): a letter's
/// math code is `"7100` plus the letter, family 1, math italic; a digit's is `"7000` plus the digit, family 0, upright; `\mathcode` of `-` is
/// `"2200`, the minus sign of the symbol family, as a binary operator. The lowercase Greek letters are `\mathchardef`s in family 1 (italic), the
/// uppercase ones in family 0 (upright).
///
/// The answer key for the italic code points is the Unicode character names, read from the standard library, and not a table typed here.
@Suite("Math glyphs: italic variables and the minus sign")
struct MathGlyphStyleTests {
    private func drawn(
        _ source: String,
        symbolStyle: MathTypeset.Layout.Engine.SymbolStyle = .unicode,
        covers: ((String) -> Bool)? = nil,
    ) throws -> [String] {
        let layout = MathTypeset.Layout.Engine(
            font: .regular,
            color: .black,
            measureText: { Double($0.text.unicodeScalars.count) * $0.size * 0.5 },
            symbolStyle: symbolStyle,
            symbolCoverage: covers,
        )
        let box = try layout.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: true)
        return box.elements.compactMap { element in
            if case let .text(run, _, _) = element {
                return run.text
            }
            return nil
        }
    }

    private func names(_ text: String) -> [String] {
        text.unicodeScalars.map { $0.properties.name ?? "unnamed" }
    }

    private static let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz").map(String.init)

    @Test("every letter of the alphabet is drawn as its math italic letter", arguments: letters)
    func italicLetter(_ letter: String) throws {
        let text = try #require(drawn(letter).first)
        let size = letter == letter.uppercased() ? "CAPITAL" : "SMALL"
        // Unicode has the italic small h only as the Planck constant: its place in the italic alphabet is left empty.
        let expected = letter == "h" ? "PLANCK CONSTANT" : "MATHEMATICAL ITALIC \(size) \(letter.uppercased())"
        #expect(names(text) == [expected])
    }

    @Test("lowercase Greek is italic, each in its own shape", arguments: [
        "alpha", "beta", "gamma", "delta", "epsilon", "varepsilon", "zeta", "eta", "theta", "vartheta", "iota", "kappa", "lambda", "mu", "nu",
        "xi", "pi", "varpi", "rho", "varrho", "sigma", "varsigma", "tau", "upsilon", "phi", "varphi", "chi", "psi", "omega", "partial",
    ])
    func italicGreek(_ command: String) throws {
        let upright = try #require(drawn("\\" + command, symbolStyle: .unicodeWhereCovered, covers: { $0.unicodeScalars.allSatisfy { $0.value < 0x1D400 } }).first)
        let italic = try #require(drawn("\\" + command).first)
        let name = try #require(names(upright).first)
        let expected = name == "PARTIAL DIFFERENTIAL"
            ? "MATHEMATICAL ITALIC PARTIAL DIFFERENTIAL"
            : name.replacingOccurrences(of: "GREEK LUNATE", with: "MATHEMATICAL ITALIC").replacingOccurrences(of: " LETTER", with: "")
            .replacingOccurrences(of: "GREEK SMALL", with: "MATHEMATICAL ITALIC SMALL").replacingOccurrences(of: "GREEK", with: "MATHEMATICAL ITALIC")
        #expect(names(italic) == [expected])
    }

    @Test("a typed minus is the minus sign, as a binary operator and as a sign")
    func minus() throws {
        let texts = try drawn("-b - 4")
        #expect(texts.map(names) == [["MINUS SIGN"], ["MATHEMATICAL ITALIC SMALL B"], ["MINUS SIGN"], ["DIGIT FOUR"]])
    }

    @Test("digits, uppercase Greek, function names, operator names and text stay upright, with their hyphens")
    func upright() throws {
        #expect(try drawn("123") == ["1", "2", "3"])
        #expect(try drawn(#"\Gamma \Omega"#) == ["Γ", "Ω"])
        #expect(try drawn(#"\sin"#) == ["sin"])
        #expect(try drawn(#"\operatorname{max}"#) == ["max"])
        #expect(try drawn(#"\text{e-mail}"#) == ["e-mail"])
        #expect(try drawn(#"\text{a}"#) == ["a"])
        #expect(try drawn(#"\text{-}"#) == ["-"])
    }

    @Test("a font that does not cover the new glyph keeps the typed character, and the ASCII fallback changes nothing")
    func notCovered() throws {
        #expect(try drawn("x - y", symbolStyle: .unicodeWhereCovered, covers: { _ in false }) == ["x", "-", "y"])
        #expect(try drawn("x - y", symbolStyle: .asciiFallback) == ["x", "-", "y"])
        #expect(try drawn("x - y", symbolStyle: .unicodeWhereCovered, covers: { $0 == "\u{2212}" }) == ["x", "\u{2212}", "y"])
    }

    @Test("the reading text of every drawn italic letter is the typed letter, and nothing else changes")
    func readingText() throws {
        for letter in Self.letters {
            #expect(try MathTypeset.Layout.Engine.readingText(ofDrawn: #require(drawn(letter).first)) == letter)
        }
        for command in ["alpha", "omega", "partial", "epsilon", "varepsilon", "vartheta", "phi", "varphi", "varpi", "varrho", "varkappa"] {
            guard let italic = try? drawn("\\" + command).first, let upright = try? drawn(
                "\\" + command,
                symbolStyle: .unicodeWhereCovered,
                covers: { $0.unicodeScalars.allSatisfy { $0.value < 0x1D400 } },
            ).first else {
                continue
            }
            #expect(MathTypeset.Layout.Engine.readingText(ofDrawn: italic) == upright)
        }
        #expect(MathTypeset.Layout.Engine.readingText(ofDrawn: "\u{2212}12 sin \u{1D400}") == "\u{2212}12 sin \u{1D400}")
    }

    @Test("the vector accent is an arrow, smaller than the letter, and a greater-than sign only where no arrow can be drawn")
    func vectorAccent() throws {
        let arrow = try drawn(#"\vec{v}"#)
        #expect(arrow.map(names) == [["MATHEMATICAL ITALIC SMALL V"], ["RIGHTWARDS ARROW"]])
        #expect(try drawn(#"\vec{v}"#, symbolStyle: .asciiFallback) == ["v", ">"])
        #expect(try drawn(#"\vec{v}"#, symbolStyle: .unicodeWhereCovered, covers: { _ in false }) == ["v", ">"])
        #expect(try MathTypeset.Syntax.Parser().parse(#"\vec{v}"#).linearizedText == MathTypeset.Syntax.Parser().parse(#"\hat{v}"#).linearizedText.replacingOccurrences(
            of: "hat",
            with: "vec",
        ))
        #expect(try accentSize(#"\vec{v}"#) == 6)
        #expect(try accentSize(#"\hat{v}"#) == 9)
    }

    private func accentSize(_ source: String) throws -> Double {
        let layout = MathTypeset.Layout.Engine(font: .regular, color: .black, measureText: { Double($0.text.unicodeScalars.count) * $0.size * 0.5 })
        let sizes = try layout.layout(MathTypeset.Syntax.Parser().parse(source).root, size: 10, displayStyle: true).elements.compactMap { element in
            if case let .text(run, _, _) = element {
                return run.size
            }
            return nil
        }
        return try #require(sizes.last)
    }

    @Test("the spoken and extracted text keeps the typed characters")
    func linearized() throws {
        #expect(try MathTypeset.Syntax.Parser().parse("x - y").linearizedText == MathTypeset.Syntax.Parser().parse("x - y").linearizedText.filter(\.isASCII))
        #expect(try MathTypeset.Syntax.Parser().parse(#"\text{e-mail}"#).linearizedText == "e-mail")
    }
}
