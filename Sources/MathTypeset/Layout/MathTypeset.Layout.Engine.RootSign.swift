extension MathTypeset.Layout.Engine {
    /// A root with the sign of the font (`tex.web`, section 737): the smallest form that covers the content, the gap and the bar. What the form is
    /// taller is shared, one half above the content and one below it. Nil when the font has no form of the sign.
    func rootWithSign(of content: MathTypeset.Layout.Box, size: Double, displayStyle: Bool) -> MathTypeset.Layout.Box? {
        let gap = metrics.radicalVerticalGap(size: size, displayStyle: displayStyle)
        let thickness = metrics.radicalRuleThickness(size: size)
        let wanted = content.height + content.depth + gap + thickness
        guard let sign = stretched("\u{221A}", readAs: "\u{221A}", covering: wanted, size: size) else {
            return nil
        }

        let excess = max(0, sign.top - sign.bottom - wanted)
        let barY = content.height + gap + excess / 2
        let y = barY + thickness - sign.top
        // The stroke of the sign ends round, as wide as the bar. The bar begins in the middle of that end, so that no notch shows.
        let barX = sign.right - thickness / 2
        return MathTypeset.Layout.Box(
            width: sign.width + content.width,
            height: barY + thickness + metrics.radicalExtraAscender(size: size),
            depth: max(content.depth, -(y + sign.bottom)),
            elements: [
                .glyph(glyph: sign.glyph, x: 0, y: y),
                .rule(x: barX, y: barY, width: sign.width + content.width - barX, height: thickness, color: color),
            ] + content.elements.map { $0.offsetBy(x: sign.width, y: 0) },
        )
    }
}
