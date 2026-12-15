import Foundation

public extension MathTypeset.OpenType.Table {
    struct Constants: Equatable, Sendable {
        public var scriptPercentScaleDown: Int16
        public var scriptScriptPercentScaleDown: Int16
        public var delimitedSubFormulaMinHeight: UInt16
        public var displayOperatorMinHeight: UInt16
        public var values: [ValueName: ValueRecord]
        public var radicalDegreeBottomRaisePercent: Int16

        public init(
            scriptPercentScaleDown: Int16,
            scriptScriptPercentScaleDown: Int16,
            delimitedSubFormulaMinHeight: UInt16,
            displayOperatorMinHeight: UInt16,
            values: [ValueName: ValueRecord],
            radicalDegreeBottomRaisePercent: Int16,
        ) {
            self.scriptPercentScaleDown = scriptPercentScaleDown
            self.scriptScriptPercentScaleDown = scriptScriptPercentScaleDown
            self.delimitedSubFormulaMinHeight = delimitedSubFormulaMinHeight
            self.displayOperatorMinHeight = displayOperatorMinHeight
            self.values = values
            self.radicalDegreeBottomRaisePercent = radicalDegreeBottomRaisePercent
        }

        public func value(_ name: ValueName) -> ValueRecord? {
            values[name]
        }
    }
}
