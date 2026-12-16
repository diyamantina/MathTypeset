extension MathTypeset.Layout {
    /// The style a part of a formula is set in: one of TeX's four, each with a cramped form, in which superscripts are
    /// raised less.
    ///
    /// The five rules below are those of section 702 of `tex.web`, the source of TeX, which numbers the styles 0 to 7 and
    /// computes with the numbers.
    struct TeXStyle: Equatable {
        enum Level: Int, CaseIterable {
            case display, text, script, scriptScript
        }

        var level: Level
        var isCramped = false

        static let display = TeXStyle(level: .display)
        static let text = TeXStyle(level: .text)

        /// What stands under a root, a line or an accent: the same size, cramped.
        var cramped: TeXStyle {
            TeXStyle(level: level, isCramped: true)
        }

        /// One level smaller than a script style allows: a fraction in a displayed formula has parts as large as the text.
        var numerator: TeXStyle {
            TeXStyle(level: Level(rawValue: level.rawValue + 1) ?? .scriptScript, isCramped: isCramped)
        }

        var denominator: TeXStyle {
            numerator.cramped
        }

        /// A script of the display or the text style is in the script style; below that there is one smaller style only.
        var superscript: TeXStyle {
            TeXStyle(level: isLarge ? .script : .scriptScript, isCramped: isCramped)
        }

        var `subscript`: TeXStyle {
            superscript.cramped
        }

        /// The display and text styles, which have the size of the text and all the spaces between atoms.
        var isLarge: Bool {
            level == .display || level == .text
        }
    }

    /// Where a part is laid out: its style, and the size of the text the formula stands in.
    struct Place: Equatable {
        var style: TeXStyle
        var textSize: Double

        func with(_ style: TeXStyle) -> Place {
            Place(style: style, textSize: textSize)
        }
    }
}
