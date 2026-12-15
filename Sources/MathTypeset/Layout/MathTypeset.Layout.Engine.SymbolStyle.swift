import Foundation

public extension MathTypeset.Layout.Engine {
    /// How symbol commands are turned into drawable text.
    enum SymbolStyle: Sendable {
        /// Use the Unicode glyph (`\sum` -> ∑, `\sqrt` -> √). The default; correct
        /// for any font that covers math symbols (a real math font, DejaVu,
        /// Liberation, etc.).
        case unicode
        /// Use an ASCII transliteration (`\sum` -> "sum", `\sqrt` -> "sqrt") for
        /// consumers whose font cannot draw the Unicode math glyphs, such as a
        /// PDF base-14 profile.
        case asciiFallback
        /// Use the Unicode glyph per symbol when the consumer's font covers it,
        /// and the ASCII transliteration otherwise. The decision is delegated to
        /// the ``symbolCoverage`` closure, which answers, for a symbol's Unicode
        /// `display` string, whether the active font can draw it (no closure
        /// means "covers nothing", i.e. all fallback). This keeps the engine
        /// font-program-free: the consumer owns the `cmap` coverage lookup,
        /// exactly as it owns ``measureText``. A font with full math coverage
        /// then behaves like ``unicode``; a base-14 font like ``asciiFallback``;
        /// a partial font gets real glyphs where it can and a readable fallback
        /// where it cannot.
        case unicodeWhereCovered
    }
}
