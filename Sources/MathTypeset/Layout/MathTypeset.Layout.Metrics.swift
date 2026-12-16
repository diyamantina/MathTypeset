import Foundation

public extension MathTypeset.Layout {
    struct Metrics: Equatable, Sendable {
        public static let `default` = Metrics()

        private var unitsPerEm: Double?
        private var constants: MathTypeset.OpenType.Table.Constants?

        public static func openType(
            constants: MathTypeset.OpenType.Table.Constants,
            unitsPerEm: UInt16,
        ) -> Metrics {
            guard unitsPerEm > 0 else {
                return .default
            }

            return Metrics(
                unitsPerEm: Double(unitsPerEm),
                constants: constants,
            )
        }

        func textHeight(size: Double) -> Double {
            size * 0.72
        }

        func textDepth(size: Double) -> Double {
            size * 0.22
        }

        /// The size of a style (`tex.web`, section 703): the display and text styles have the size of the text, and a script and
        /// a script of a script each have one size, whatever they stand in.
        func size(at place: Place) -> Double {
            switch place.style.level {
            case .display, .text:
                return place.textSize
            case .script:
                return scriptSize(size: place.textSize)
            case .scriptScript:
                guard let constants, constants.scriptScriptPercentScaleDown > 0 else {
                    return scriptSize(size: scriptSize(size: place.textSize))
                }

                return place.textSize * Double(constants.scriptScriptPercentScaleDown) / 100
            }
        }

        func fractionPadding(size: Double) -> Double {
            size * 0.22
        }

        func fractionNumeratorGap(size: Double, displayStyle: Bool) -> Double {
            let name: MathTypeset.OpenType.Table.Constants.ValueName = displayStyle
                ? .fractionNumDisplayStyleGapMin
                : .fractionNumeratorGapMin
            return scaledConstant(name, size: size) ?? size * 0.24
        }

        func fractionDenominatorGap(size: Double, displayStyle: Bool) -> Double {
            let name: MathTypeset.OpenType.Table.Constants.ValueName = displayStyle
                ? .fractionDenomDisplayStyleGapMin
                : .fractionDenominatorGapMin
            return scaledConstant(name, size: size) ?? size * 0.24
        }

        func fractionRuleThickness(size: Double) -> Double {
            ruleThickness(.fractionRuleThickness, size: size)
        }

        func radicalSignSize(size: Double) -> Double {
            size * 0.82
        }

        func radicalHorizontalGap(size: Double) -> Double {
            size * 0.2
        }

        func radicalVerticalGap(size: Double, displayStyle: Bool) -> Double {
            let name: MathTypeset.OpenType.Table.Constants.ValueName = displayStyle
                ? .radicalDisplayStyleVerticalGap
                : .radicalVerticalGap
            return scaledConstant(name, size: size) ?? size * 0.08
        }

        func radicalRuleThickness(size: Double) -> Double {
            ruleThickness(.radicalRuleThickness, size: size)
        }

        func radicalExtraAscender(size: Double) -> Double {
            scaledConstant(.radicalExtraAscender, size: size) ?? 0
        }

        func scriptSize(size: Double) -> Double {
            guard let constants, constants.scriptPercentScaleDown > 0 else {
                return size * 0.68
            }

            return size * Double(constants.scriptPercentScaleDown) / 100
        }

        /// How tall a bracket has to be for content that reaches `distance` from the axis (`tex.web`, section 762), with the
        /// `\delimiterfactor` of 901 and the `\delimitershortfall` of 5 pt at 10 pt of `plain.tex`.
        func delimiterSize(covering distance: Double, size: Double) -> Double {
            max(distance * 901 / 500, distance * 2 - size * 0.5)
        }

        /// The middle of an ordinary bracket above its baseline: it is as tall as its size, three quarters of it above.
        func delimiterMiddle(size: Double) -> Double {
            size / 4
        }

        /// The room a missing bracket takes: `\nulldelimiterspace` of `plain.tex`, 1.2 pt at 10 pt.
        func nullDelimiterSpace(size: Double) -> Double {
            size * 0.12
        }

        func spaceAfterScript(size: Double) -> Double {
            scaledConstant(.spaceAfterScript, size: size) ?? size * 0.08
        }

        func superscriptShiftUp(size: Double, baseBox: Box, isCramped: Bool) -> Double {
            guard let shift = scaledConstant(isCramped ? .superscriptShiftUpCramped : .superscriptShiftUp, size: size) else {
                return baseBox.height * 0.58
            }
            // On a base taller than a line the script stands near its top (`tex.web`, sections 756 and 758).
            guard baseBox.height > textHeight(size: size) else {
                return shift
            }
            return max(shift, baseBox.height - (scaledConstant(.superscriptBaselineDropMax, size: size) ?? 0))
        }

        func subscriptShiftDown(size: Double, baseBox: Box, scriptSize: Double) -> Double {
            guard let shift = scaledConstant(.subscriptShiftDown, size: size) else {
                return baseBox.depth + scriptSize * 0.28
            }
            guard baseBox.depth > textDepth(size: size) else {
                return shift
            }
            return max(shift, baseBox.depth + (scaledConstant(.subscriptBaselineDropMin, size: size) ?? 0))
        }

        func displayOperatorSize(size: Double) -> Double {
            guard let constants, constants.displayOperatorMinHeight > 0, let unitsPerEm else {
                return size * 1.15
            }

            let minimumHeight = Double(constants.displayOperatorMinHeight) * size / unitsPerEm
            return max(size * 1.15, minimumHeight / 0.72)
        }

        func upperLimitGap(size: Double) -> Double {
            scaledConstant(.upperLimitGapMin, size: size) ?? size * 0.16
        }

        func lowerLimitGap(size: Double) -> Double {
            scaledConstant(.lowerLimitGapMin, size: size) ?? size * 0.16
        }

        func axisHeight(size: Double) -> Double {
            scaledConstant(.axisHeight, size: size) ?? 0
        }

        /// The font's value, zero included. The specification assumes these constants are positive and gives zero no
        /// meaning of "not set", so only a negative value is read as absent.
        private func scaledConstant(_ name: MathTypeset.OpenType.Table.Constants.ValueName, size: Double) -> Double? {
            guard let constants,
                  let unitsPerEm,
                  let value = constants.value(name)?.value,
                  value >= 0
            else {
                return nil
            }

            return Double(value) * size / unitsPerEm
        }

        /// A rule of no thickness would leave a fraction without its bar, which reads as another formula, so zero is
        /// replaced here too.
        private func ruleThickness(_ name: MathTypeset.OpenType.Table.Constants.ValueName, size: Double) -> Double {
            if let thickness = scaledConstant(name, size: size), thickness > 0 {
                return thickness
            }
            return max(0.45, size * 0.045)
        }
    }
}
