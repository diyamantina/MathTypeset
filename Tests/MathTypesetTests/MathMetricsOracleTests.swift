@testable import MathTypeset
import Testing

/// The layout metrics against closed forms (`docs/oracle.md`, section 7). The font constants are those of
/// `MathTableFixture`: constant number `i` is `100 + 3 * i` design units, so with 1000 units per em and size 1000 a scaled
/// constant is the constant itself.
@Suite("Math layout metrics: closed forms with and without the font's constants")
struct MathMetricsOracleTests {
    static func constants(overriding: [MathTypeset.OpenType.Table.Constants.ValueName: Int16] = [:]) -> MathTypeset.OpenType.Table.Constants {
        var values: [MathTypeset.OpenType.Table.Constants.ValueName: MathTypeset.OpenType.Table.ValueRecord] = [:]
        for (index, name) in MathTypeset.OpenType.Table.Constants.ValueName.allCases.enumerated() {
            values[name] = .init(value: overriding[name] ?? MathTableFixture.constantValue(index: index), deviceOffset: 0)
        }
        return .init(
            scriptPercentScaleDown: 70,
            scriptScriptPercentScaleDown: 50,
            delimitedSubFormulaMinHeight: 1300,
            displayOperatorMinHeight: 1500,
            values: values,
            radicalDegreeBottomRaisePercent: 60,
        )
    }

    static let box = MathTypeset.Layout.Box(width: 10, height: 100, depth: 20, elements: [])

    /// Every metric at size 1000, in one order.
    static func measured(_ m: MathTypeset.Layout.Metrics) -> [Double] {
        [
            m.textHeight(size: 1000), m.textDepth(size: 1000), m.fractionPadding(size: 1000),
            m.fractionNumeratorGap(size: 1000, displayStyle: false), m.fractionNumeratorGap(size: 1000, displayStyle: true),
            m.fractionDenominatorGap(size: 1000, displayStyle: false), m.fractionDenominatorGap(size: 1000, displayStyle: true),
            m.fractionRuleThickness(size: 1000), m.radicalSignSize(size: 1000),
            m.radicalHorizontalGap(size: 1000), m.radicalVerticalGap(size: 1000, displayStyle: false),
            m.radicalVerticalGap(size: 1000, displayStyle: true), m.radicalRuleThickness(size: 1000),
            m.radicalExtraAscender(size: 1000), m.scriptSize(size: 1000), m.spaceAfterScript(size: 1000),
            m.superscriptShiftUp(size: 1000, baseBox: box, isCramped: false),
            m.superscriptShiftUp(size: 1000, baseBox: box, isCramped: true), m.subscriptShiftDown(size: 1000, baseBox: box, scriptSize: 500),
            m.displayOperatorSize(size: 1000), m.upperLimitGap(size: 1000), m.lowerLimitGap(size: 1000), m.axisHeight(size: 1000),
        ]
    }

    /// The fractions of the size the code uses when the font gives nothing.
    static let fallback: [Double] = [
        720, 220, 220, 240, 240, 240, 240, 45, 820, 200, 80, 80, 45, 0, 680, 80, 58, 58, 160, 1150, 160, 160, 0,
    ]

    /// With the fixture's constants: a place `i` gives `100 + 3 i`; 70 percent for scripts; the big operator is
    /// `1500 / 0.72`.
    static let fromFont: [Double] = [
        720, 220, 220, 196, 199, 205, 208, 202, 820, 200, 235, 238, 241, 244, 700, 139, 121, 124, 112,
        1500 / 0.72, 142, 148, 103,
    ]

    static func agree(_ left: [Double], _ right: [Double]) -> Bool {
        left.count == right.count && zip(left, right).allSatisfy { abs($0 - $1) < 1e-9 }
    }

    @Test("without a font every metric is its fraction of the size")
    func defaults() {
        #expect(Self.agree(Self.measured(.default), Self.fallback), "\(Self.measured(.default))")
    }

    @Test("with the fixture's constants every metric that has one takes it")
    func openType() {
        let metrics = MathTypeset.Layout.Metrics.openType(constants: Self.constants(), unitsPerEm: 1000)
        #expect(Self.agree(Self.measured(metrics), Self.fromFont), "\(Self.measured(metrics))")
    }

    @Test("zero units per em gives the metrics without a font")
    func zeroUnitsPerEm() {
        #expect(MathTypeset.Layout.Metrics.openType(constants: Self.constants(), unitsPerEm: 0) == .default)
    }

    @Test("a constant of zero is the font's value; a negative one is read as absent")
    func zeroConstant() {
        let constants = Self.constants(overriding: [.spaceAfterScript: 0, .fractionNumeratorGapMin: -5])
        let metrics = MathTypeset.Layout.Metrics.openType(constants: constants, unitsPerEm: 1000)
        #expect(metrics.spaceAfterScript(size: 1000) == 0)
        #expect(metrics.fractionNumeratorGap(size: 1000, displayStyle: false) == 240)
    }

    @Test("a rule thickness of zero keeps the bar")
    func zeroRuleThickness() {
        let constants = Self.constants(overriding: [.fractionRuleThickness: 0, .radicalRuleThickness: 0])
        let metrics = MathTypeset.Layout.Metrics.openType(constants: constants, unitsPerEm: 1000)
        #expect(metrics.fractionRuleThickness(size: 1000) == 45)
        #expect(metrics.radicalRuleThickness(size: 1000) == 45)
    }
}
