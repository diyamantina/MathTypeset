import Foundation

/// Which glyph a character of a formula is drawn with, as plain TeX decides it (`plain.tex`; INITEX gives a letter the math code `"7100` plus the
/// letter, family 1, math italic, and `\mathcode` of `-` is `"2200`, the minus sign): a variable is math italic, `-` is the minus sign, lowercase
/// Greek is italic. Digits, uppercase Greek, function names and the content of `\text` stay as written.
///
/// The change is in the glyph only. The tree, the atom classes and the linearized text keep the typed characters, so a formula is spaced, spoken
/// and searched as before. A math italic letter's italic correction from the font's MATH table is not applied.
extension MathTypeset.Layout.Engine {
    /// The text a typed character (``MathTypeset/Syntax/Node/text(_:)``) is drawn with. A run of more than one character is a word and stays as it is. A consumer
    /// that draws part of a formula itself, as running text, asks here so that it draws what ``layout(_:size:displayStyle:)`` draws.
    public func drawnText(forTyped text: String) -> String {
        guard let scalar = text.unicodeScalars.first, text.unicodeScalars.count == 1 else {
            return text
        }
        if scalar == "-" {
            return covered("\u{2212}") ?? text
        }
        return Self.mathItalic(scalar).flatMap(covered) ?? text
    }

    /// The text a symbol command (``MathTypeset/Syntax/Node/symbol(display:linearized:isBigOperator:)``) is drawn with: its italic form for a lowercase Greek
    /// letter or the partial sign, else its glyph or its transliteration as the symbol style and the font allow.
    public func drawnText(forSymbol display: String, linearized: String) -> String {
        if let scalar = display.unicodeScalars.first, display.unicodeScalars.count == 1, !scalar.isASCII,
           let italic = Self.mathItalic(scalar).flatMap(covered)
        {
            return italic
        }
        return symbolText(display: display, linearized: linearized)
    }

    /// Drawn text with each math italic letter turned back into the character it stands for, so that a consumer can make a copy or a search of a
    /// formula give the typed letters. Every other character, the minus sign among them, stays.
    public static func readingText(ofDrawn text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.map { typedByItalic[$0] ?? $0 }))
    }

    /// The inverse of ``mathItalic(_:)`` over every character it accepts.
    private static let typedByItalic: [Unicode.Scalar: Unicode.Scalar] = {
        let ranges: [ClosedRange<UInt32>] = [0x41 ... 0x5A, 0x61 ... 0x7A, 0x3B1 ... 0x3C9]
        let singles: [UInt32] = [0x2202, 0x3F5, 0x3D1, 0x3F0, 0x3D5, 0x3F1, 0x3D6]
        let typed = (ranges.flatMap(Array.init) + singles).compactMap(Unicode.Scalar.init)
        return Dictionary(uniqueKeysWithValues: typed.compactMap { scalar in
            mathItalic(scalar)?.unicodeScalars.first.map { ($0, scalar) }
        })
    }()

    /// `glyph` when this layout may draw it: never in the ASCII fallback, and in a partial font only where the font has it.
    private func covered(_ glyph: String) -> String? {
        switch symbolStyle {
        case .unicode:
            glyph
        case .asciiFallback:
            nil
        case .unicodeWhereCovered:
            (symbolCoverage?(glyph) ?? false) ? glyph : nil
        }
    }

    /// The Mathematical Italic character of a Latin letter or a lowercase Greek letter, nil for anything else. The italic small h is the Planck
    /// constant U+210E: Unicode leaves its place in the italic alphabet empty.
    private static func mathItalic(_ scalar: Unicode.Scalar) -> String? {
        let value = scalar.value
        let italic: UInt32? = switch value {
        case 0x68: 0x210E
        case 0x41 ... 0x5A: 0x1D434 + (value - 0x41)
        case 0x61 ... 0x7A: 0x1D44E + (value - 0x61)
        case 0x3B1 ... 0x3C9: 0x1D6FC + (value - 0x3B1)
        case 0x2202: 0x1D715
        case 0x3F5: 0x1D716
        case 0x3D1: 0x1D717
        case 0x3F0: 0x1D718
        case 0x3D5: 0x1D719
        case 0x3F1: 0x1D71A
        case 0x3D6: 0x1D71B
        default: nil
        }
        return italic.flatMap(Unicode.Scalar.init).map { String(Character($0)) }
    }
}
