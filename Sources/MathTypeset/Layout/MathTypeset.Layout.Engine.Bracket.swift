extension MathTypeset.Layout.Engine {
    /// A stretched sign of the font, ready to be placed: its shape with the origin of its lowest part as its own, in points.
    struct Stretched {
        var glyph: MathTypeset.Layout.Glyph
        /// The edges of the ink from the origin, and the width the sign takes.
        var bottom: Double
        var top: Double
        var right: Double
        var width: Double
        /// Whether it is the ordinary character.
        var isOrdinary: Bool
    }

    /// The form of `character` that is at least `height` tall, read as `symbol`. Nil when the font has no such form.
    func stretched(_ character: Character, readAs symbol: String, covering height: Double, size: Double) -> Stretched? {
        guard let glyphs, glyphs.unitsPerEm > 0, size > 0 else {
            return nil
        }
        let scale = size / glyphs.unitsPerEm
        guard let base = glyphs.glyphID(character),
              let form = glyphs.variants.verticalForm(of: base, covering: height / scale)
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
        // The origin of the shape is the origin of its lowest part.
        let origin = lowest.offset - lowest.bounds.minY
        let parts = pieces.map { piece in
            MathTypeset.Layout.Glyph.Part(glyphID: piece.glyphID, x: 0, y: (piece.offset - piece.bounds.minY - origin) * scale)
        }
        return Stretched(
            glyph: .init(text: symbol, parts: parts, size: size, color: color),
            bottom: -origin * scale,
            top: (length - origin) * scale,
            right: (pieces.last?.bounds.maxX ?? 0) * scale,
            width: width,
            isOrdinary: form.pieces.map(\.glyphID) == [base],
        )
    }

    /// A bracket in a form of the font that is at least `height` tall, with its middle on the axis. Nil when the font has no such
    /// form, or when the ordinary character is tall enough: both are then drawn as text.
    func bracket(_ symbol: String, covering height: Double, size: Double) -> MathTypeset.Layout.Box? {
        guard let character = symbol.first, symbol.count == 1 else {
            return nil
        }
        // The parser gives an angle bracket as the sign it is typed with. A font draws that one flat and has no tall form of it.
        let angles: [Character: Character] = ["<": "\u{27E8}", ">": "\u{27E9}"]
        guard let sign = stretched(angles[character] ?? character, readAs: symbol, covering: height, size: size),
              angles[character] != nil || !sign.isOrdinary
        else {
            return nil
        }

        let bottom = metrics.axisHeight(size: size) - (sign.top - sign.bottom) / 2
        return MathTypeset.Layout.Box(
            width: sign.width,
            height: bottom + sign.top - sign.bottom,
            depth: -bottom,
            elements: [.glyph(glyph: sign.glyph, x: 0, y: bottom - sign.bottom)],
        )
    }
}
