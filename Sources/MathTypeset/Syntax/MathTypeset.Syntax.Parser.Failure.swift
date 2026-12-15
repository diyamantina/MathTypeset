import Foundation

public extension MathTypeset.Syntax.Parser {
    enum Failure: Error, Equatable, Sendable {
        case emptyFormula
        case duplicateScript(Character)
        case missingScriptBody(Character)
        case missingRequiredGroup(String)
        case missingRightDelimiter
        case missingDelimiter(String)
        case unmatchedGroup
        case unexpectedGroupClose
        case unsupportedControlWord(String)
        /// The formula nests deeper than ``MathTypeset/Syntax/Parser/maximumNesting``.
        case nestingTooDeep
        /// `\textcolor` names a colour that is not in the table.
        case unknownColor(String)
    }
}
