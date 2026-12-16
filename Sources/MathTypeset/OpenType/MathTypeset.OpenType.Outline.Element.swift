public extension MathTypeset.OpenType.Outline {
    /// One step of an outline. Type 2 charstrings give cubic curves.
    enum Element: Equatable, Sendable {
        case move(Point)
        case line(Point)
        case curve(control1: Point, control2: Point, end: Point)
        /// Back to where the contour started.
        case close
    }
}
