import Foundation

public extension MathTypeset.OpenType {
    /// Parsed OpenType `MATH` table. `constants` drives ``MathTypeset/Layout/Metrics``; the
    /// glyph info and variants are exposed for consumers that build stretchy
    /// delimiters or glyph assemblies. All members are public so a consumer that
    /// parses fonts itself can construct and inspect the table.
    struct Table: Equatable, Sendable {
        public var majorVersion: UInt16
        public var minorVersion: UInt16
        public var constants: Constants
        public var glyphInfo: GlyphInfo
        public var variants: Variants

        public init(
            majorVersion: UInt16,
            minorVersion: UInt16,
            constants: Constants,
            glyphInfo: GlyphInfo,
            variants: Variants,
        ) {
            self.majorVersion = majorVersion
            self.minorVersion = minorVersion
            self.constants = constants
            self.glyphInfo = glyphInfo
            self.variants = variants
        }
    }
}
