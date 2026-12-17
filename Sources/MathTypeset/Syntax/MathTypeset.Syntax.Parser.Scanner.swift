import Foundation

extension MathTypeset.Syntax.Parser {
    /// Internal so that the grammar test can hold its command tables equal to `docs/grammar.md`.
    struct Scanner {
        var source: String
        var index: String.Index
        var depth = 0

        init(source: String) {
            self.source = source
            index = source.startIndex
        }

        mutating func parse() throws -> MathTypeset.Syntax.Node {
            let root = try parseSequence(until: nil)
            guard !root.isEmptyMathSequence else {
                throw Failure.emptyFormula
            }
            return root
        }

        private mutating func parseSequence(
            until terminator: Character?,
            stopAtRightDelimiter: Bool = false,
        ) throws -> MathTypeset.Syntax.Node {
            var nodes: [MathTypeset.Syntax.Node] = []

            while index < source.endIndex {
                let character = source[index]
                if stopAtRightDelimiter, let word = controlWord(at: index)?.command, word == "right" || word == "middle" {
                    return compactSequence(nodes)
                }
                if let terminator, character == terminator {
                    index = source.index(after: index)
                    return compactSequence(nodes)
                }
                if character == "}" {
                    throw Failure.unexpectedGroupClose
                }

                try nodes.append(parseAtomWithScripts())
            }

            if terminator != nil {
                throw Failure.unmatchedGroup
            }
            if stopAtRightDelimiter {
                throw Failure.missingRightDelimiter
            }

            return compactSequence(nodes)
        }

        private mutating func parseAtomWithScripts() throws -> MathTypeset.Syntax.Node {
            // Every way of nesting comes back through here, so this one count bounds the recursion.
            guard depth < MathTypeset.Syntax.Parser.maximumNesting else {
                throw Failure.nestingTooDeep
            }
            depth += 1
            defer { depth -= 1 }
            var base = try parseAtom()
            var subscriptNode: MathTypeset.Syntax.Node?
            var superscriptNode: MathTypeset.Syntax.Node?

            while index < source.endIndex {
                let marker = source[index]
                guard marker == "^" || marker == "_" else {
                    break
                }

                index = source.index(after: index)
                let script = try parseScriptBody(marker)
                if marker == "^" {
                    guard superscriptNode == nil else {
                        throw Failure.duplicateScript(marker)
                    }
                    superscriptNode = script
                } else {
                    guard subscriptNode == nil else {
                        throw Failure.duplicateScript(marker)
                    }
                    subscriptNode = script
                }
            }

            if subscriptNode != nil || superscriptNode != nil {
                base = .scripts(base: base, subscript: subscriptNode, superscript: superscriptNode)
            }
            return base
        }

        private mutating func parseAtom() throws -> MathTypeset.Syntax.Node {
            guard index < source.endIndex else {
                throw Failure.emptyFormula
            }

            let character = source[index]
            if character == "{" {
                index = source.index(after: index)
                return try Self.bracedAtom(parseSequence(until: "}"))
            }
            if character == "\\" {
                return try parseControlWord()
            }
            if character == "^" || character == "_" {
                throw Failure.missingScriptBody(character)
            }
            if character.isWhitespace {
                return parseWhitespace()
            }

            index = source.index(after: index)
            return .text(String(character))
        }

        private mutating func parseWhitespace() -> MathTypeset.Syntax.Node {
            while index < source.endIndex, source[index].isWhitespace {
                index = source.index(after: index)
            }
            return .text(" ")
        }

        private mutating func parseControlWord() throws -> MathTypeset.Syntax.Node {
            index = source.index(after: index)
            let commandStart = index
            while index < source.endIndex, source[index].isLetter {
                index = source.index(after: index)
            }

            let command = String(source[commandStart ..< index])
            if command.isEmpty {
                return try parseEscapedPunctuation()
            }

            switch command {
            case "frac":
                return try .fraction(
                    numerator: parseRequiredGroup(for: command),
                    denominator: parseRequiredGroup(for: command),
                )
            case "sqrt":
                return try .radical(radicand: parseRequiredGroup(for: command))
            case "left":
                return try parseDelimitedExpression()
            case "operatorname":
                let name = try MathTypeset.Speech.Linearizer().linearize(parseRequiredGroup(for: command))
                return .symbol(display: name, linearized: name, isBigOperator: false)
            case "begin":
                return try parseMatrixEnvironment()
            case "big", "Big", "bigg", "Bigg",
                 "bigl", "Bigl", "biggl", "Biggl",
                 "bigr", "Bigr", "biggr", "Biggr":
                return try parseScaledDelimiter(scale: Self.delimiterScales[command] ?? 1)
            case "quad":
                return .space(em: 1)
            case "qquad":
                return .space(em: 2)
            case "text":
                let text = try parseRawTextGroup(for: command)
                if !text.isEmpty, text.allSatisfy(\.isWhitespace) {
                    // A text of only spaces is the space of the control space, not a typed space (which math ignores).
                    return .space(em: 6.0 / 18.0)
                }
                return Self.bracedAtom(.upright(text))
            case "boxed":
                return try .boxed(parseRequiredGroup(for: command))
            case "textcolor":
                let name = try parseRawTextGroup(for: command)
                guard let color = Self.colors[name] else {
                    throw Failure.unknownColor(name)
                }
                return try .colored(color: color, body: parseRequiredGroup(for: command))
            case "right", "middle", "end", "newcommand":
                throw Failure.unsupportedControlWord(command)
            default:
                if let wide = Self.wideAccents[command] {
                    return try .wideAccent(symbol: wide.symbol, linearized: wide.linearized, base: parseRequiredGroup(for: command))
                }
                if let accent = Self.accents[command] {
                    return try .accent(
                        symbol: accent.symbol,
                        linearized: accent.linearized,
                        isOverline: accent.isOverline,
                        base: parseRequiredGroup(for: command),
                    )
                }
                guard let symbol = Self.symbols[command] else {
                    throw Failure.unsupportedControlWord(command)
                }
                return .symbol(
                    display: symbol.display,
                    linearized: symbol.linearized,
                    isBigOperator: symbol.isBigOperator,
                )
            }
        }

        private mutating func parseDelimitedExpression() throws -> MathTypeset.Syntax.Node {
            skipWhitespace()
            let opening = try parseDelimiter(for: "left")
            let body = try parseSequence(until: nil, stopAtRightDelimiter: true)
            var continuations: [MathTypeset.Syntax.Delimited.Continuation] = []
            while controlWord(at: index)?.command == "middle" {
                try consumeControlWord("middle")
                skipWhitespace()
                let bracket = try Self.bracket(parseDelimiter(for: "middle"))
                try continuations.append(.init(bracket: bracket, body: parseSequence(until: nil, stopAtRightDelimiter: true)))
            }
            guard controlWord(at: index)?.command == "right" else {
                throw Failure.missingRightDelimiter
            }

            try consumeControlWord("right")
            skipWhitespace()
            let closing = try parseDelimiter(for: "right")
            return .delimited(.init(open: Self.bracket(opening), body: body, continuations: continuations, close: Self.bracket(closing)))
        }

        private mutating func parseScaledDelimiter(scale: Double) throws -> MathTypeset.Syntax.Node {
            skipWhitespace()
            let delimiter = try parseDelimiter(for: "big")
            if case let .text(symbol) = delimiter {
                return .scaledDelimiter(symbol: symbol, scale: scale)
            }
            return delimiter
        }

        private mutating func parseMatrixEnvironment() throws -> MathTypeset.Syntax.Node {
            let name = try parseEnvironmentName()
            guard let env = Self.matrixEnvironments[name] else {
                throw Failure.unsupportedControlWord("begin{\(name)}")
            }

            var rows: [[MathTypeset.Syntax.Node]] = []
            var row: [MathTypeset.Syntax.Node] = []
            while true {
                try row.append(parseMatrixCell())
                guard index < source.endIndex else {
                    throw Failure.unmatchedGroup
                }
                if source[index] == "&" {
                    index = source.index(after: index)
                    continue
                }
                if isRowSeparator() {
                    index = source.index(index, offsetBy: 2)
                    rows.append(row)
                    row = []
                    continue
                }
                if controlWord(at: index)?.command == "end" {
                    try consumeControlWord("end")
                    guard try parseEnvironmentName() == name else {
                        throw Failure.unmatchedGroup
                    }
                    rows.append(row)
                    break
                }
                throw Failure.unmatchedGroup
            }

            if let last = rows.last, last.count == 1, last[0].isEmptyMathSequence {
                rows.removeLast()
            }
            return .matrix(rows: rows, open: env.open, close: env.close, leftAlign: env.leftAlign)
        }

        private mutating func parseEnvironmentName() throws -> String {
            skipWhitespace()
            guard index < source.endIndex, source[index] == "{" else {
                throw Failure.missingRequiredGroup("begin")
            }
            index = source.index(after: index)
            let start = index
            while index < source.endIndex, source[index] != "}" {
                index = source.index(after: index)
            }
            guard index < source.endIndex else {
                throw Failure.unmatchedGroup
            }
            let name = String(source[start ..< index])
            index = source.index(after: index)
            return name.trimmingCharacters(in: .whitespaces)
        }

        private mutating func parseMatrixCell() throws -> MathTypeset.Syntax.Node {
            var nodes: [MathTypeset.Syntax.Node] = []
            while index < source.endIndex {
                let character = source[index]
                if character == "&" || isRowSeparator() {
                    break
                }
                if character == "\\", controlWord(at: index)?.command == "end" {
                    break
                }
                if character == "}" {
                    throw Failure.unexpectedGroupClose
                }
                try nodes.append(parseAtomWithScripts())
            }
            return compactSequence(nodes)
        }

        private func isRowSeparator() -> Bool {
            guard index < source.endIndex, source[index] == "\\" else {
                return false
            }
            let next = source.index(after: index)
            return next < source.endIndex && source[next] == "\\"
        }

        private mutating func skipWhitespace() {
            while index < source.endIndex, source[index].isWhitespace {
                index = source.index(after: index)
            }
        }

        private mutating func parseDelimiter(for command: String) throws -> MathTypeset.Syntax.Node {
            guard index < source.endIndex else {
                throw Failure.missingDelimiter(command)
            }

            if source[index] == "\\" {
                let slash = index
                index = source.index(after: index)
                let commandStart = index
                while index < source.endIndex, source[index].isLetter {
                    index = source.index(after: index)
                }

                if commandStart == index {
                    return try parseEscapedDelimiter(for: command)
                }

                let delimiterCommand = String(source[commandStart ..< index])
                guard let display = Self.namedDelimiters[delimiterCommand] else {
                    index = slash
                    throw Failure.missingDelimiter(command)
                }
                return display.map(MathTypeset.Syntax.Node.text) ?? .sequence([])
            }

            let character = source[index]
            index = source.index(after: index)
            guard let display = Self.characterDelimiters[character] else {
                throw Failure.missingDelimiter(command)
            }
            return display.map(MathTypeset.Syntax.Node.text) ?? .sequence([])
        }

        private mutating func parseEscapedDelimiter(for command: String) throws -> MathTypeset.Syntax.Node {
            guard index < source.endIndex else {
                throw Failure.missingDelimiter(command)
            }

            let character = source[index]
            index = source.index(after: index)
            guard let display = Self.characterDelimiters[character] else {
                throw Failure.missingDelimiter(command)
            }
            return display.map(MathTypeset.Syntax.Node.text) ?? .sequence([])
        }

        private func controlWord(at start: String.Index) -> (command: String, end: String.Index)? {
            guard start < source.endIndex, source[start] == "\\" else {
                return nil
            }

            var cursor = source.index(after: start)
            let commandStart = cursor
            while cursor < source.endIndex, source[cursor].isLetter {
                cursor = source.index(after: cursor)
            }
            guard commandStart < cursor else {
                return nil
            }

            return (String(source[commandStart ..< cursor]), cursor)
        }

        private mutating func consumeControlWord(_ expected: String) throws {
            guard let word = controlWord(at: index),
                  word.command == expected
            else {
                throw Failure.unsupportedControlWord(expected)
            }

            index = word.end
        }

        private mutating func parseEscapedPunctuation() throws -> MathTypeset.Syntax.Node {
            guard index < source.endIndex else {
                throw Failure.unsupportedControlWord("")
            }

            let character = source[index]
            index = source.index(after: index)
            switch character {
            case "{", "}", "_", "^", "\\", "$":
                return .text(String(character))
            case ",": // thin space
                return .space(em: 3.0 / 18.0)
            case ":": // medium space
                return .space(em: 4.0 / 18.0)
            case ";": // thick space
                return .space(em: 5.0 / 18.0)
            case "!": // negative thin space
                return .space(em: -3.0 / 18.0)
            case " ": // control space, a normal interword gap
                return .space(em: 6.0 / 18.0)
            default:
                throw Failure.unsupportedControlWord(String(character))
            }
        }

        private mutating func parseRequiredGroup(for command: String) throws -> MathTypeset.Syntax.Node {
            guard index < source.endIndex, source[index] == "{" else {
                throw Failure.missingRequiredGroup(command)
            }

            index = source.index(after: index)
            return try parseSequence(until: "}")
        }

        /// Reads the literal characters of a `\text{...}` group without parsing
        /// them as math, so the content stays upright text rather than italic
        /// variables. The closing brace is consumed.
        private mutating func parseRawTextGroup(for command: String) throws -> String {
            guard index < source.endIndex, source[index] == "{" else {
                throw Failure.missingRequiredGroup(command)
            }
            index = source.index(after: index)
            var text = ""
            // Braces group as in TeX: they nest and are not drawn. An escaped brace is the brace; any other backslash is
            // kept as typed.
            var open = 1
            while index < source.endIndex {
                let character = source[index]
                index = source.index(after: index)
                if character == "\\", index < source.endIndex, source[index] == "{" || source[index] == "}" {
                    text.append(source[index])
                    index = source.index(after: index)
                } else if character == "{" {
                    open += 1
                } else if character == "}" {
                    open -= 1
                    if open == 0 {
                        return text
                    }
                } else {
                    text.append(character)
                }
            }
            throw Failure.unmatchedGroup
        }

        private mutating func parseScriptBody(_ marker: Character) throws -> MathTypeset.Syntax.Node {
            guard index < source.endIndex else {
                throw Failure.missingScriptBody(marker)
            }

            if source[index] == "{" {
                index = source.index(after: index)
                return try parseSequence(until: "}")
            }
            return try parseAtom()
        }

        /// The text of a delimiter, or nil for the empty one (`.`).
        private static func bracket(_ node: MathTypeset.Syntax.Node) -> String? {
            if case let .text(symbol) = node {
                return symbol
            }
            return nil
        }

        /// The node of a braced group or of a `\text` group. TeX makes a group one ordinary atom whatever it holds, so `1{,}5` has no
        /// space at the comma and `{-}` is not a binary operator; the compact form of a group of one atom would lose that, so a
        /// single character or symbol that is not ordinary keeps its group as a one-element sequence (which is an ordinary atom).
        private static func bracedAtom(_ node: MathTypeset.Syntax.Node) -> MathTypeset.Syntax.Node {
            switch node {
            case let .text(text), let .upright(text):
                if text.count == 1, let character = text.first, MathTypeset.Layout.AtomClass.ofCharacter(character) != .ord {
                    return .sequence([node])
                }
            case let .symbol(display, _, isBigOperator):
                if MathTypeset.Layout.AtomClass.ofSymbol(display: display, isBigOperator: isBigOperator) != .ord {
                    return .sequence([node])
                }
            default:
                break
            }
            return node
        }

        private func compactSequence(_ nodes: [MathTypeset.Syntax.Node]) -> MathTypeset.Syntax.Node {
            let nonEmpty = nodes.filter { !$0.isEmptyMathSequence }
            if nonEmpty.count == 1, let first = nonEmpty.first {
                return first
            }
            return .sequence(nonEmpty)
        }

        static let delimiterScales: [String: Double] = [
            "big": 1.2, "bigl": 1.2, "bigr": 1.2,
            "Big": 1.8, "Bigl": 1.8, "Bigr": 1.8,
            "bigg": 2.4, "biggl": 2.4, "biggr": 2.4,
            "Bigg": 3.0, "Biggl": 3.0, "Biggr": 3.0,
        ]

        static let matrixEnvironments: [String: (open: String, close: String, leftAlign: Bool)] = [
            "matrix": ("", "", false),
            "pmatrix": ("(", ")", false),
            "bmatrix": ("[", "]", false),
            "Bmatrix": ("{", "}", false),
            "vmatrix": ("|", "|", false),
            "Vmatrix": ("||", "||", false),
            "cases": ("{", "", true),
        ]

        /// The base colour names of the LaTeX package `xcolor`, with its values (its `green` is the pure one).
        static let colors: [String: MathTypeset.Style.Color] = [
            "black": .black,
            "white": MathTypeset.Style.Color(red: 1, green: 1, blue: 1),
            "red": MathTypeset.Style.Color(red: 1, green: 0, blue: 0),
            "green": MathTypeset.Style.Color(red: 0, green: 1, blue: 0),
            "blue": MathTypeset.Style.Color(red: 0, green: 0, blue: 1),
            "cyan": MathTypeset.Style.Color(red: 0, green: 1, blue: 1),
            "magenta": MathTypeset.Style.Color(red: 1, green: 0, blue: 1),
            "yellow": MathTypeset.Style.Color(red: 1, green: 1, blue: 0),
            "gray": MathTypeset.Style.Color(red: 0.5, green: 0.5, blue: 0.5),
            "darkgray": MathTypeset.Style.Color(red: 0.25, green: 0.25, blue: 0.25),
            "lightgray": MathTypeset.Style.Color(red: 0.75, green: 0.75, blue: 0.75),
            "brown": MathTypeset.Style.Color(red: 0.75, green: 0.5, blue: 0.25),
            "lime": MathTypeset.Style.Color(red: 0.75, green: 1, blue: 0),
            "olive": MathTypeset.Style.Color(red: 0.5, green: 0.5, blue: 0),
            "orange": MathTypeset.Style.Color(red: 1, green: 0.5, blue: 0),
            "pink": MathTypeset.Style.Color(red: 1, green: 0.75, blue: 0.75),
            "purple": MathTypeset.Style.Color(red: 0.75, green: 0, blue: 0.25),
            "teal": MathTypeset.Style.Color(red: 0, green: 0.5, blue: 0.5),
            "violet": MathTypeset.Style.Color(red: 0.5, green: 0, blue: 0.5),
        ]

        static let accents: [String: (symbol: String, linearized: String, isOverline: Bool)] = [
            "hat": ("^", "hat", false),
            "tilde": ("~", "tilde", false),
            "vec": ("\u{2192}", "vec", false),
            "dot": (".", "dot", false),
            "ddot": ("..", "ddot", false),
            "check": ("v", "check", false),
            "acute": ("'", "acute", false),
            "grave": ("`", "grave", false),
            "bar": ("", "bar", true),
            "overline": ("", "overline", true),
        ]

        static let wideAccents: [String: (symbol: String, linearized: String)] = [
            "widehat": ("^", "hat"),
            "widetilde": ("~", "tilde"),
        ]

        static let symbols: [String: (display: String, linearized: String, isBigOperator: Bool)] = [
            "alpha": ("α", "alpha", false),
            "beta": ("β", "beta", false),
            "gamma": ("γ", "gamma", false),
            "delta": ("δ", "delta", false),
            "epsilon": ("ε", "epsilon", false),
            "theta": ("θ", "theta", false),
            "lambda": ("λ", "lambda", false),
            "mu": ("μ", "mu", false),
            "pi": ("π", "pi", false),
            "sigma": ("σ", "sigma", false),
            "phi": ("φ", "phi", false),
            "omega": ("ω", "omega", false),
            "Gamma": ("Γ", "Gamma", false),
            "Delta": ("Δ", "Delta", false),
            "Theta": ("Θ", "Theta", false),
            "Lambda": ("Λ", "Lambda", false),
            "Pi": ("Π", "Pi", false),
            "Sigma": ("Σ", "Sigma", false),
            "Phi": ("Φ", "Phi", false),
            "Omega": ("Ω", "Omega", false),
            "leq": ("≤", "<=", false),
            "le": ("≤", "<=", false),
            "geq": ("≥", ">=", false),
            "ge": ("≥", ">=", false),
            "neq": ("≠", "!=", false),
            "times": ("×", "x", false),
            "cdot": ("⋅", "*", false),
            "pm": ("±", "+/-", false),
            "infty": ("∞", "infinity", false),
            "rightarrow": ("→", "->", false),
            "to": ("→", "->", false),
            "zeta": ("ζ", "zeta", false),
            "eta": ("η", "eta", false),
            "iota": ("ι", "iota", false),
            "kappa": ("κ", "kappa", false),
            "nu": ("ν", "nu", false),
            "xi": ("ξ", "xi", false),
            "rho": ("ρ", "rho", false),
            "tau": ("τ", "tau", false),
            "upsilon": ("υ", "upsilon", false),
            "chi": ("χ", "chi", false),
            "psi": ("ψ", "psi", false),
            "varepsilon": ("ε", "epsilon", false),
            "varphi": ("ϕ", "phi", false),
            "vartheta": ("ϑ", "theta", false),
            "varpi": ("ϖ", "pi", false),
            "varrho": ("ϱ", "rho", false),
            "varsigma": ("ς", "sigma", false),
            "Xi": ("Ξ", "Xi", false),
            "Psi": ("Ψ", "Psi", false),
            "Upsilon": ("Υ", "Upsilon", false),
            "approx": ("≈", "~=", false),
            "equiv": ("≡", "equiv", false),
            "sim": ("∼", "~", false),
            "propto": ("∝", "propto", false),
            "ll": ("≪", "<<", false),
            "gg": ("≫", ">>", false),
            "subset": ("⊂", "subset", false),
            "supset": ("⊃", "supset", false),
            "subseteq": ("⊆", "subseteq", false),
            "supseteq": ("⊇", "supseteq", false),
            "in": ("∈", "in", false),
            "notin": ("∉", "notin", false),
            "ni": ("∋", "ni", false),
            "mid": ("∣", "|", false),
            "parallel": ("∥", "||", false),
            "leftarrow": ("←", "<-", false),
            "gets": ("←", "<-", false),
            "leftrightarrow": ("↔", "<->", false),
            "Rightarrow": ("⇒", "=>", false),
            "Leftarrow": ("⇐", "<==", false),
            "Leftrightarrow": ("⇔", "<=>", false),
            "mapsto": ("↦", "|->", false),
            "div": ("÷", "/", false),
            "ast": ("∗", "*", false),
            "star": ("⋆", "*", false),
            "circ": ("∘", "circ", false),
            "bullet": ("∙", "*", false),
            "oplus": ("⊕", "(+)", false),
            "ominus": ("⊖", "(-)", false),
            "otimes": ("⊗", "(x)", false),
            "cup": ("∪", "cup", false),
            "cap": ("∩", "cap", false),
            "wedge": ("∧", "wedge", false),
            "vee": ("∨", "vee", false),
            "emptyset": ("∅", "empty", false),
            "forall": ("∀", "forall", false),
            "exists": ("∃", "exists", false),
            "nabla": ("∇", "nabla", false),
            "partial": ("∂", "partial", false),
            "angle": ("∠", "angle", false),
            "ldots": ("…", "...", false),
            "cdots": ("⋯", "...", false),
            "dots": ("…", "...", false),
            "prime": ("′", "'", false),
            "hbar": ("ℏ", "hbar", false),
            "ell": ("ℓ", "l", false),
            "aleph": ("ℵ", "aleph", false),
            "sin": ("sin", "sin", false),
            "cos": ("cos", "cos", false),
            "tan": ("tan", "tan", false),
            "cot": ("cot", "cot", false),
            "sec": ("sec", "sec", false),
            "csc": ("csc", "csc", false),
            "log": ("log", "log", false),
            "ln": ("ln", "ln", false),
            "exp": ("exp", "exp", false),
            "deg": ("deg", "deg", false),
            "gcd": ("gcd", "gcd", false),
            "sum": ("∑", "sum", true),
            "prod": ("∏", "prod", true),
            "int": ("∫", "int", true),
            "oint": ("∮", "oint", true),
            "coprod": ("∐", "coprod", true),
            "bigcup": ("⋃", "bigcup", true),
            "bigcap": ("⋂", "bigcap", true),
            "lim": ("lim", "lim", true),
            "max": ("max", "max", true),
            "min": ("min", "min", true),
            "sup": ("sup", "sup", true),
            "inf": ("inf", "inf", true),
        ]

        static let characterDelimiters: [Character: String?] = [
            "(": "(",
            ")": ")",
            "[": "[",
            "]": "]",
            "{": "{",
            "}": "}",
            "|": "|",
            "/": "/",
            "<": "<",
            ">": ">",
            ".": nil,
        ]

        static let namedDelimiters: [String: String?] = [
            "langle": "<",
            "rangle": ">",
            "vert": "|",
            "lvert": "|",
            "rvert": "|",
            "backslash": "\\",
        ]
    }
}

private extension MathTypeset.Syntax.Node {
    var isEmptyMathSequence: Bool {
        if case let .sequence(children) = self {
            children.isEmpty
        } else {
            false
        }
    }
}
