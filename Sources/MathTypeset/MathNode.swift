import Foundation

public indirect enum MathNode: Equatable, Sendable {
    case sequence([MathNode])
    case text(String)
    /// The content of `\text`: drawn exactly as written, upright, with its hyphens. A typed character is ``text(_:)``.
    case upright(String)
    case symbol(display: String, linearized: String, isBigOperator: Bool)
    case fraction(numerator: MathNode, denominator: MathNode)
    case radical(radicand: MathNode)
    case scripts(base: MathNode, subscript: MathNode?, superscript: MathNode?)
    case accent(symbol: String, linearized: String, isOverline: Bool, base: MathNode)
    case matrix(rows: [[MathNode]], open: String, close: String, leftAlign: Bool)
    case scaledDelimiter(symbol: String, scale: Double)
    /// Horizontal spacing in multiples of the current font size (em), e.g.
    /// `\quad` (1 em), `\qquad` (2 em), or the thin/medium/thick/negative
    /// spaces. Draws nothing; it only advances (or, when negative, retreats)
    /// the cursor.
    case space(em: Double)
    /// `\boxed`: the content in the display style inside a frame.
    case boxed(MathNode)
    /// `\textcolor`: the content drawn in a named colour.
    case colored(color: MathColor, body: MathNode)
}
