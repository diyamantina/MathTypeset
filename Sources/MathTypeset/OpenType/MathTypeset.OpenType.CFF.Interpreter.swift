extension MathTypeset.OpenType.CFF {
    /// Interprets a CFF Type2 charstring into a glyph outline. Type2 is a
    /// stack-based language of relative move/line/curve operators with calls into
    /// global and local subroutines; this evaluates one glyph's program (following
    /// subroutine calls) into absolute cubic-curve path elements in font units.
    final class Interpreter {
        let reader: MathTypeset.OpenType.ByteReader
        let cff: MathTypeset.OpenType.CFF
        let globalBias: Int
        let localBias: Int

        var stack: [Double] = []
        var penX = 0.0
        var penY = 0.0
        var stemCount = 0
        var haveWidth = false
        var isOpen = false
        var finished = false
        /// How many subroutines are open. The format allows ten.
        var depth = 0
        /// The steps left. A real glyph takes some hundreds; subroutines that call each other could take billions.
        private var stepsLeft = 200_000
        var elements: [MathTypeset.OpenType.Outline.Element] = []

        init(
            reader: MathTypeset.OpenType.ByteReader,
            cff: MathTypeset.OpenType.CFF,
        ) {
            self.reader = reader
            self.cff = cff
            globalBias = Self.bias(cff.globalSubrs.count)
            localBias = Self.bias(cff.localSubrs.count)
        }

        /// The outline for a glyph id, or `nil` if the glyph is out of range.
        func outline(
            forGlyph glyph: Int,
        ) throws -> MathTypeset.OpenType.Outline? {
            guard let object = cff.charStrings.object(glyph) else {
                return nil
            }
            try run(reader.bytes(at: object.offset, count: object.count))
            closeContour()
            return MathTypeset.OpenType.Outline(elements: elements)
        }

        private static func bias(
            _ count: Int,
        ) -> Int {
            count < 1240 ? 107 : (count < 33900 ? 1131 : 32768)
        }

        static func malformed(_ reason: String) -> MathTypeset.OpenType.Failure {
            .malformedTable(tag: "CFF ", reason: reason)
        }

        func run(
            _ bytes: [UInt8],
        ) throws {
            var index = 0
            while index < bytes.count, !finished {
                stepsLeft -= 1
                guard stepsLeft > 0 else {
                    throw Self.malformed("a glyph takes too many steps")
                }
                let byte = Int(bytes[index])
                if byte >= 32 || byte == 28 {
                    index = try readOperand(bytes, byte: byte, at: index)
                } else if byte == 11 {
                    return
                } else {
                    index = try execute(bytes, operator: byte, at: index)
                }
            }
        }

        private func readOperand(
            _ bytes: [UInt8],
            byte: Int,
            at index: Int,
        ) throws -> Int {
            let length = byte == 28 ? 3 : (byte == 255 ? 5 : (byte >= 247 ? 2 : 1))
            guard index + length <= bytes.count else {
                throw Self.malformed("a number of a glyph is cut off")
            }
            switch byte {
            case 28:
                stack.append(Double(Int16(bitPattern: UInt16(bytes[index + 1]) << 8 | UInt16(bytes[index + 2]))))
                return index + 3
            case 255:
                let raw = UInt32(bytes[index + 1]) << 24 | UInt32(bytes[index + 2]) << 16
                    | UInt32(bytes[index + 3]) << 8 | UInt32(bytes[index + 4])
                stack.append(Double(Int32(bitPattern: raw)) / 65536)
                return index + 5
            case 247 ... 250:
                stack.append(Double((byte - 247) * 256 + Int(bytes[index + 1]) + 108))
                return index + 2
            case 251 ... 254:
                stack.append(Double(-(byte - 251) * 256 - Int(bytes[index + 1]) - 108))
                return index + 2
            default:
                stack.append(Double(byte - 139))
                return index + 1
            }
        }
    }
}
