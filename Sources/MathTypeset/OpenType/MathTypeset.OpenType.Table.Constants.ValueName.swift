import Foundation

public extension MathTypeset.OpenType.Table.Constants {
    enum ValueName: String, CaseIterable, Sendable {
        case mathLeading
        case axisHeight
        case accentBaseHeight
        case flattenedAccentBaseHeight
        case subscriptShiftDown
        case subscriptTopMax
        case subscriptBaselineDropMin
        case superscriptShiftUp
        case superscriptShiftUpCramped
        case superscriptBottomMin
        case superscriptBaselineDropMax
        case subSuperscriptGapMin
        case superscriptBottomMaxWithSubscript
        case spaceAfterScript
        case upperLimitGapMin
        case upperLimitBaselineRiseMin
        case lowerLimitGapMin
        case lowerLimitBaselineDropMin
        case stackTopShiftUp
        case stackTopDisplayStyleShiftUp
        case stackBottomShiftDown
        case stackBottomDisplayStyleShiftDown
        case stackGapMin
        case stackDisplayStyleGapMin
        case stretchStackTopShiftUp
        case stretchStackBottomShiftDown
        case stretchStackGapAboveMin
        case stretchStackGapBelowMin
        case fractionNumeratorShiftUp
        case fractionNumeratorDisplayStyleShiftUp
        case fractionDenominatorShiftDown
        case fractionDenominatorDisplayStyleShiftDown
        case fractionNumeratorGapMin
        case fractionNumDisplayStyleGapMin
        case fractionRuleThickness
        case fractionDenominatorGapMin
        case fractionDenomDisplayStyleGapMin
        case skewedFractionHorizontalGap
        case skewedFractionVerticalGap
        case overbarVerticalGap
        case overbarRuleThickness
        case overbarExtraAscender
        case underbarVerticalGap
        case underbarRuleThickness
        case underbarExtraDescender
        case radicalVerticalGap
        case radicalDisplayStyleVerticalGap
        case radicalRuleThickness
        case radicalExtraAscender
        case radicalKernBeforeDegree
        case radicalKernAfterDegree
    }
}
