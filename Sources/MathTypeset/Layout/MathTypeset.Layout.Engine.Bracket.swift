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
        // The table rounds the height of a ready form up, so its ink decides; joined pieces decide by their joints.
        let length = pieces.count == 1 ? pieces[0].bounds.maxY - pieces[0].bounds.minY : form.length
        let axisY = metrics.axisHeight(size: size)
        let bottom = axisY - length * scale / 2

        return MathTypeset.Layout.Box(
            width: width,
            height: bottom + length * scale,
            depth: -bottom,
            elements: pieces.enumerated().map { index, piece in
                .glyph(
                    glyph: .init(glyphID: piece.glyphID, text: index == 0 ? symbol : "", size: size, color: color),
                    x: 0,
                    y: bottom + (piece.offset - piece.bounds.minY) * scale,
                )
            },
        )
    }
}
