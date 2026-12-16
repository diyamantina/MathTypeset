extension MathTypeset.Layout.Engine {
    /// A bracket in a form of the font that is at least `height` tall, with its middle on the axis. Nil when the font has no such
    /// form, or when the ordinary character is tall enough: both are then drawn as text.
    func bracket(_ symbol: String, covering height: Double, size: Double) -> MathTypeset.Layout.Box? {
        guard let glyphs, glyphs.unitsPerEm > 0, size > 0, let character = symbol.first, symbol.count == 1 else {
            return nil
        }
        // The parser gives an angle bracket as the sign it is typed with. A font draws that one flat and has no tall form of it.
        let angles: [Character: Character] = ["<": "\u{27E8}", ">": "\u{27E9}"]
        let scale = size / glyphs.unitsPerEm
        guard let base = glyphs.glyphID(angles[character] ?? character),
              let form = glyphs.variants.verticalForm(of: base, covering: height / scale),
              angles[character] != nil || form.pieces.map(\.glyphID) != [base]
        else {
            return nil
        }

        var pieces: [(glyphID: UInt16, offset: Double, bounds: MathTypeset.OpenType.Outline.Bounds)] = []
        var width = 0.0
        for piece in form.pieces {
            guard let bounds = glyphs.bounds(piece.glyphID), let advance = glyphs.advance(piece.glyphID) else {
                return nil
            }
            pieces.append((piece.glyphID, piece.offset, bounds))
            width = max(width, advance * scale)
        }
        guard let lowest = pieces.first else {
            return nil
        }
        // The table rounds the height of a ready form up, so its ink decides; joined pieces decide by their joints.
        let length = pieces.count == 1 ? lowest.bounds.maxY - lowest.bounds.minY : form.length
        let axisY = metrics.axisHeight(size: size)
        let bottom = axisY - length * scale / 2

        // The origin of the shape is the origin of its lowest part.
        let origin = lowest.offset - lowest.bounds.minY
        let parts = pieces.map { piece in
            MathTypeset.Layout.Glyph.Part(glyphID: piece.glyphID, x: 0, y: (piece.offset - piece.bounds.minY - origin) * scale)
        }
        return MathTypeset.Layout.Box(
            width: width,
            height: bottom + length * scale,
            depth: -bottom,
            elements: [
                .glyph(glyph: .init(text: symbol, parts: parts, size: size, color: color), x: 0, y: bottom + origin * scale),
            ],
        )
    }
}
