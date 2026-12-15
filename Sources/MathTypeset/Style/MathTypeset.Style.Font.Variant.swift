import Foundation

public extension MathTypeset.Style.Font {
    /// The math alphabet variant. Kept extensible: full TeX math has further
    /// alphabets (script, double-struck, sans-serif, fraktur) that map to extra
    /// MathML `mathvariant` values; adding cases here is non-breaking.
    enum Variant: String, Equatable, Sendable, CaseIterable {
        case regular
        case bold
        case italic
        case boldItalic
        case monospace
    }
}
