import MathTypeset

/// The canonical text of a parsed formula and its layout (issues 9 and 10). Every value is written: a number as Swift
/// writes a `Double`, which is the shortest text that reads back as the same bits and does not depend on the locale.
enum MathTortureSerialization {
    static func report(_ source: String) -> String {
        var lines = ["formula \(source)"]
        do {
            let parsed = try MathTypeset.Syntax.Parser().parse(source)
            lines.append("  text \(quoted(parsed.linearizedText))")
            lines.append("  tree \(tree(parsed.root))")
            var layout = MathTypeset.Layout.Engine(font: .regular, color: .black) { Double($0.text.count) * $0.size * 0.5 }
            for displayStyle in [false, true] {
                let box = try layout.layout(parsed.root, size: 10, displayStyle: displayStyle)
                lines.append("  \(displayStyle ? "display" : "inline") \(box.width) \(box.height) \(box.depth)")
                lines += box.elements.map { "    " + element($0) }
            }
            // The other options, written only where they change something: ASCII symbols and the accent ink of a face.
            let plain = try layout.layout(parsed.root, size: 10, displayStyle: true)
            layout.symbolStyle = .asciiFallback
            layout.accentInk = MathTypeset.Layout.Engine.latinModernAccentInk
            let other = try layout.layout(parsed.root, size: 10, displayStyle: true)
            if other != plain {
                lines.append("  ascii, accent ink \(other.width) \(other.height) \(other.depth)")
                lines += other.elements.map { "    " + element($0) }
            }
        } catch {
            lines.append("  error \(error)")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    static func quoted(_ text: String) -> String {
        "\"" + text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }

    static func tree(_ node: MathTypeset.Syntax.Node) -> String {
        switch node {
        case let .sequence(children): "(sequence\(children.map { " " + tree($0) }.joined()))"
        case let .text(text): "(text \(quoted(text)))"
        case let .upright(text): "(upright \(quoted(text)))"
        case let .symbol(display, linearized, big): "(symbol \(quoted(display)) \(quoted(linearized)) \(big))"
        case let .fraction(numerator, denominator): "(fraction \(tree(numerator)) \(tree(denominator)))"
        case let .radical(radicand): "(radical \(tree(radicand)))"
        case let .scripts(base, low, high): "(scripts \(tree(base)) \(low.map(tree) ?? "-") \(high.map(tree) ?? "-"))"
        case let .wideAccent(symbol, linearized, base): "(wide-accent \(quoted(symbol)) \(quoted(linearized)) \(tree(base)))"
        case let .accent(symbol, linearized, over, base): "(accent \(quoted(symbol)) \(quoted(linearized)) \(over) \(tree(base)))"
        case let .matrix(rows, open, close, left):
            "(matrix \(quoted(open)) \(quoted(close)) \(left)\(rows.map { " [" + $0.map(tree).joined(separator: " ") + "]" }.joined()))"
        case let .delimited(pair): "(delimited \(pair.open.map(quoted) ?? "-") \(tree(pair.body))"
            + pair.continuations.map { " \($0.bracket.map(quoted) ?? "-") \(tree($0.body))" }.joined() + " \(pair.close.map(quoted) ?? "-"))"
        case let .scaledDelimiter(symbol, scale): "(delimiter \(quoted(symbol)) \(scale))"
        case let .space(em): "(space \(em))"
        case let .boxed(body): "(boxed \(tree(body)))"
        case let .colored(ink, body): "(colored \(color(ink)) \(tree(body)))"
        }
    }

    static func element(_ element: MathTypeset.Layout.Element) -> String {
        switch element {
        case let .text(run, x, y):
            "text \(x) \(y) \(run.size) \(run.font.variant.rawValue) \(run.baselineOffset) \(color(run.color)) \(quoted(run.text))"
        case let .glyph(glyph, x, y): "glyph \(x) \(y) \(glyph.size) \(glyph.parts.map { "\($0.glyphID)@\($0.x),\($0.y)" }.joined(separator: " ")) \(color(glyph.color)) \(quoted(glyph.text))"
        case let .rule(x, y, width, height, ink): "rule \(x) \(y) \(width) \(height) \(color(ink))"
        case let .line(x1, y1, x2, y2, thickness, ink): "line \(x1) \(y1) \(x2) \(y2) \(thickness) \(color(ink))"
        }
    }

    static func color(_ color: MathTypeset.Style.Color) -> String {
        "\(color.red),\(color.green),\(color.blue)"
    }
}
