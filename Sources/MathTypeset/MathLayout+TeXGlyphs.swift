import Foundation

/// Which glyph a character of a formula is drawn with, as plain TeX decides it (`plain.tex`; INITEX gives a letter the math code `"7100` plus the
/// letter, family 1, math italic, and `\mathcode` of `-` is `"2200`, the minus sign): a variable is math italic, `-` is the minus sign, lowercase
/// Greek is italic. Digits, uppercase Greek, function names and the content of `\text` stay as written.
///
/// The change is in the glyph only. The tree, the atom classes and the linearized text keep the typed characters, so a formula is spaced, spoken
/// and searched as before. A math italic letter's italic correction from the font's MATH table is not applied.
extension MathLayout {
    /// The text a typed character is drawn with. A run of more than one character is a word and stays as it is.
    func mathGlyphs(forTyped text: String) -> String {
        guard let scalar = text.unicodeScalars.first, text.unicodeScalars.count == 1 else {
            return text
        }
        if scalar == "-" {
            return covered("\u{2212}") ?? text
        }
        return Self.mathItalic(scalar).flatMap(covered) ?? text
    }

    /// The italic form of a symbol command's glyph (a lowercase Greek letter, the partial sign), when the symbol style and the font allow it.
    func mathItalicSymbol(_ display: String) -> String? {
        guard let scalar = display.unicodeScalars.first, display.unicodeScalars.count == 1, !scalar.isASCII else {
            return nil
        }
        return Self.mathItalic(scalar).flatMap(covered)
    }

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
