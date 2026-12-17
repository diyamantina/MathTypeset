extension MathTypeset.Layout.Engine {
    /// The wide hat and the wide tilde: the widest form of the font that is no wider than the base (`tex.web`, section 740), in the middle over it
    /// (section 738). Over a base narrower than the first wide form, and without the glyphs of the font, it is the ordinary sign.
    func layoutWideAccent(symbol: String, base: MathTypeset.Syntax.Node, at place: MathTypeset.Layout.Place) throws -> MathTypeset.Layout.Box {
        let size = metrics.size(at: place)
        let baseBox = try layout(base, at: place.with(place.style.cramped))
        guard let (glyphID, ink) = wideForm(of: symbol, width: baseBox.width, size: size), let glyphs else {
            return try layoutAccent(symbol: symbol, isOverline: false, base: base, at: place)
        }

        let scale = size / glyphs.unitsPerEm
        // The same height over the base as the ordinary sign has.
        let baseTop = Self.isShortLetter(base) ? size * 0.45 : baseBox.height
        let y = baseTop + size * 0.08 - ink.minY * scale
        let x = (baseBox.width - (ink.maxX - ink.minX) * scale) / 2 - ink.minX * scale
        let glyph = MathTypeset.Layout.Glyph(text: symbol, parts: [.init(glyphID: glyphID, x: 0, y: 0)], size: size, color: color)
        return MathTypeset.Layout.Box(
            width: baseBox.width,
            height: max(baseBox.height, y + ink.maxY * scale),
            depth: baseBox.depth,
            elements: baseBox.elements + [.glyph(glyph: glyph, x: x, y: y)],
        )
    }

    /// The widest form whose ink is no wider than `width`, or nil when only the ordinary sign is that narrow.
    private func wideForm(
        of symbol: String,
        width: Double,
        size: Double,
    ) -> (glyphID: UInt16, ink: MathTypeset.OpenType.Outline.Bounds)? {
        // A font keeps the wide forms with the combining sign, not with the one that is typed.
        let combining: [String: Character] = ["^": "\u{302}", "~": "\u{303}"]
        guard let glyphs, glyphs.unitsPerEm > 0, size > 0,
              let first = combining[symbol].flatMap(glyphs.glyphID),
              let forms = glyphs.variants.horizontalConstructions.first(where: { $0.glyphID == first })?.variants
        else {
            return nil
        }
        return forms
            .filter { $0.glyphID != first }
            .compactMap { form in glyphs.bounds(form.glyphID).map { (glyphID: form.glyphID, ink: $0) } }
            .filter { ($0.ink.maxX - $0.ink.minX) * size / glyphs.unitsPerEm <= width }
            .max { $0.ink.maxX - $0.ink.minX < $1.ink.maxX - $1.ink.minX }
    }
}
