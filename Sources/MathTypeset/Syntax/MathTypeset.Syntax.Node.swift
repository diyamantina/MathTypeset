import Foundation

public extension MathTypeset.Syntax {
    indirect enum Node: Equatable, Sendable {
        case sequence([Node])
        case text(String)
        /// The content of `\text`: drawn exactly as written, upright, with its hyphens. A typed character is ``text(_:)``.
        case upright(String)
        case symbol(display: String, linearized: String, isBigOperator: Bool)
        case fraction(numerator: Node, denominator: Node)
        case radical(radicand: Node)
        case scripts(base: Node, subscript: Node?, superscript: Node?)
        case accent(symbol: String, linearized: String, isOverline: Bool, base: Node)
        /// `\widehat` and `\widetilde`: the sign is as wide as its base where the font has such a form.
        case wideAccent(symbol: String, linearized: String, base: Node)
        case matrix(rows: [[Node]], open: String, close: String, leftAlign: Bool)
        case scaledDelimiter(symbol: String, scale: Double)
        /// `\left` and `\right`: two brackets as tall as what stands between them.
        case delimited(Delimited)
        /// Horizontal spacing in multiples of the current font size (em), e.g.
        /// `\quad` (1 em), `\qquad` (2 em), or the thin/medium/thick/negative
        /// spaces. Draws nothing; it only advances (or, when negative, retreats)
        /// the cursor.
        case space(em: Double)
        /// `\boxed`: the content in the display style inside a frame.
        case boxed(Node)
        /// `\textcolor`: the content drawn in a named colour.
        case colored(color: MathTypeset.Style.Color, body: Node)
    }
}
