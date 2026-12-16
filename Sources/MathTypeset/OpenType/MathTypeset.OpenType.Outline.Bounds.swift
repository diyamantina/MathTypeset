public extension MathTypeset.OpenType.Outline {
    /// The smallest box around the ink of a glyph, in font units.
    struct Bounds: Equatable, Sendable {
        public var minX: Double
        public var minY: Double
        public var maxX: Double
        public var maxY: Double

        public init(minX: Double, minY: Double, maxX: Double, maxY: Double) {
            self.minX = minX
            self.minY = minY
            self.maxX = maxX
            self.maxY = maxY
        }
    }

    /// The box around the curves themselves, not around their control points. Nil for a glyph without ink.
    var bounds: Bounds? {
        var xs: [Double] = []
        var ys: [Double] = []
        var pen = Point(x: 0, y: 0)
        for element in elements {
            switch element {
            case let .move(point):
                pen = point
            case let .line(end):
                xs += [pen.x, end.x]
                ys += [pen.y, end.y]
                pen = end
            case let .curve(control1, control2, end):
                xs += Self.extremes(pen.x, control1.x, control2.x, end.x)
                ys += Self.extremes(pen.y, control1.y, control2.y, end.y)
                pen = end
            case .close:
                break
            }
        }
        guard let minX = xs.min(), let minY = ys.min(), let maxX = xs.max(), let maxY = ys.max() else {
            return nil
        }
        return Bounds(minX: minX, minY: minY, maxX: maxX, maxY: maxY)
    }

    /// The ends of a cubic curve in one direction, and its values where it turns: the roots of its derivative between 0 and 1.
    private static func extremes(_ start: Double, _ control1: Double, _ control2: Double, _ end: Double) -> [Double] {
        let a = end - 3 * control2 + 3 * control1 - start
        let b = 2 * (control2 - 2 * control1 + start)
        let c = control1 - start
        var turns: [Double] = []
        if a == 0 {
            if b != 0 {
                turns = [-c / b]
            }
        } else {
            let discriminant = b * b - 4 * a * c
            if discriminant >= 0 {
                let root = discriminant.squareRoot()
                turns = [(-b + root) / (2 * a), (-b - root) / (2 * a)]
            }
        }
        return [start, end] + turns.filter { $0 > 0 && $0 < 1 }.map { t in
            let u = 1 - t
            return u * u * u * start + 3 * u * u * t * control1 + 3 * u * t * t * control2 + t * t * t * end
        }
    }
}
