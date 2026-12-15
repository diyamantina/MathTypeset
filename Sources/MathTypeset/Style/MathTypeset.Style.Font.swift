import Foundation

public extension MathTypeset.Style {
    /// A neutral font identity for a math run. The layout treats it as an opaque
    /// token: it never reads metrics from it, it only carries it on each run so the
    /// consumer's `measureText` closure and emitter can resolve a concrete font.
    ///
    /// `fontID` lets a consumer pin the exact font artifact so the font it measures
    /// against and the font it renders with are the same file (important for SVG
    /// glyph-outline emitters, where on-screen geometry must match the layout).
    struct Font: Equatable, Sendable {
        public var variant: Variant

        /// Opaque consumer-defined font identifier. `nil` means the consumer's
        /// default font for the variant.
        public var fontID: String?

        public init(variant: Variant, fontID: String? = nil) {
            self.variant = variant
            self.fontID = fontID
        }

        public static let regular = Font(variant: .regular)
        public static let bold = Font(variant: .bold)
        public static let italic = Font(variant: .italic)
        public static let boldItalic = Font(variant: .boldItalic)
        public static let monospace = Font(variant: .monospace)
    }
}
