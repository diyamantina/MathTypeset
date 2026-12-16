extension MathTypeset.OpenType.Table {
    /// A stretched glyph as the font draws it, in font units: one ready glyph, or several joined from the bottom up.
    struct Form: Equatable {
        struct Piece: Equatable {
            var glyphID: UInt16
            /// The distance from the bottom of the form to the bottom of this piece.
            var offset: Double
        }

        var pieces: [Piece]
        var length: Double
    }
}

extension MathTypeset.OpenType.Table.Variants {
    /// More pieces than any readable formula needs. A font whose extender hardly grows the bracket stops here.
    private static let mostPieces = 256

    /// The form of a glyph that is at least `height` tall: the smallest ready one, else an assembly, else the tallest ready
    /// one although it is too short. Nil when the font has neither for this glyph.
    func verticalForm(of glyphID: UInt16, covering height: Double) -> MathTypeset.OpenType.Table.Form? {
        guard let construction = verticalConstructions.first(where: { $0.glyphID == glyphID }) else {
            return nil
        }

        let ready = construction.variants.sorted { $0.advanceMeasurement < $1.advanceMeasurement }
        let tallEnough = ready.first { Double($0.advanceMeasurement) >= height }
        if tallEnough == nil, let parts = construction.assembly?.parts, let joined = assembled(parts, covering: height) {
            return joined
        }
        return (tallEnough ?? ready.last).map {
            .init(pieces: [.init(glyphID: $0.glyphID, offset: 0)], length: Double($0.advanceMeasurement))
        }
    }

    /// The parts joined to at least `height`, with every extender used equally often, or nil when they cannot reach it.
    private func assembled(
        _ parts: [MathTypeset.OpenType.Table.GlyphPart],
        covering height: Double,
    ) -> MathTypeset.OpenType.Table.Form? {
        var previousLength = -Double.infinity
        for repeats in 0 ... Self.mostPieces {
            let row = parts.flatMap { Array(repeating: $0, count: $0.isExtender ? repeats : 1) }
            guard row.count <= Self.mostPieces else {
                return nil
            }
            guard !row.isEmpty else {
                continue
            }

            let joints = zip(row, row.dropFirst()).map { lower, upper in
                Double(min(lower.endConnectorLength, upper.startConnectorLength, lower.fullAdvance, upper.fullAdvance))
            }
            let least = joints.map { min($0, Double(minConnectorOverlap)) }
            let sum = row.reduce(0) { $0 + Double($1.fullAdvance) }
            let longest = sum - least.reduce(0, +)
            if longest >= height {
                return joined(row, joints: joints, least: least, excess: longest - height)
            }
            guard longest > previousLength else {
                return nil
            }
            previousLength = longest
        }
        return nil
    }

    /// Takes the excess away in equal shares at the joints, as far as the connectors allow.
    private func joined(
        _ row: [MathTypeset.OpenType.Table.GlyphPart],
        joints: [Double],
        least: [Double],
        excess: Double,
    ) -> MathTypeset.OpenType.Table.Form {
        let share = joints.isEmpty ? 0 : excess / Double(joints.count)
        var offset = 0.0
        var pieces: [MathTypeset.OpenType.Table.Form.Piece] = []
        for (index, part) in row.enumerated() {
            if index > 0 {
                offset += Double(row[index - 1].fullAdvance) - min(joints[index - 1], least[index - 1] + share)
            }
            pieces.append(.init(glyphID: part.glyphID, offset: offset))
        }
        return .init(pieces: pieces, length: offset + Double(row.last?.fullAdvance ?? 0))
    }
}
