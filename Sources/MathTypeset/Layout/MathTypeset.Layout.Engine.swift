import Foundation

public extension MathTypeset.Layout {
    /// Lays out a formula: turns a ``MathTypeset/Syntax/Node`` into a ``Box`` of positioned text and rules.
    ///
    /// Not `Sendable`, on purpose: it stores the caller's closures (``measureText`` and ``symbolCoverage``), which often
    /// read a font that belongs to one task. Make one engine for each formula, in the task that lays it out. The node,
    /// the ``Metrics`` and the ``Box`` are `Sendable` and may cross tasks.
    struct Engine {
        public var font: MathTypeset.Style.Font
        public var color: MathTypeset.Style.Color
        public var measureText: (Run) throws -> Double
        public var metrics: Metrics
        public var symbolStyle: SymbolStyle
        /// Answers, for a symbol's Unicode `display` string, whether the active font
        /// can draw it. Consulted only when ``symbolStyle`` is
        /// ``SymbolStyle/unicodeWhereCovered``. Like ``measureText``, the consumer
        /// supplies it; the engine never inspects the font program itself.
        public var symbolCoverage: ((String) -> Bool)?
        /// Where the ink of an accent character lies in the active face, from its baseline, in ems of the character's size,
        /// keyed by the character. An accent character sits well above its own baseline, by an amount the face decides, so
        /// the layout cannot place it close to its letter without this. A character that is not listed is placed with its
        /// baseline above the letter's box, higher than it need be. ``latinModernAccentInk`` is the table for Latin Modern
        /// Math.
        public var accentInk: [String: ClosedRange<Double>] = [:]

        /// The glyphs of the font, for brackets in its own tall forms. Without it a tall bracket is the enlarged character, whose
        /// strokes get thicker with its height.
        public var glyphs: GlyphSource?

        /// MEASURED from Latin Modern Math drawn at 720 dots an inch, to about a hundredth of an em.
        public static let latinModernAccentInk: [String: ClosedRange<Double>] = [
            "^": 0.57 ... 0.75,
            "~": 0.20 ... 0.31,
            "\u{2192}": -0.01 ... 0.50,
        ]

        public init(
            font: MathTypeset.Style.Font,
            color: MathTypeset.Style.Color,
            measureText: @escaping (Run) throws -> Double,
            metrics: Metrics = .default,
            symbolStyle: SymbolStyle = .unicode,
            symbolCoverage: ((String) -> Bool)? = nil,
        ) {
            self.font = font
            self.color = color
            self.measureText = measureText
            self.metrics = metrics
            self.symbolStyle = symbolStyle
            self.symbolCoverage = symbolCoverage
        }

        /// Lays out a formula whose text is `size` large, in TeX's display style or, for a formula in a line, its text style.
        public func layout(
            _ node: MathTypeset.Syntax.Node,
            size: Double,
            displayStyle: Bool,
        ) throws -> Box {
            try layout(node, at: Place(style: displayStyle ? .display : .text, textSize: size))
        }

        /// The size of a part follows from its style and the size of the text, never from the size of the part around it.
        func layout(_ node: MathTypeset.Syntax.Node, at place: Place) throws -> Box {
            let size = metrics.size(at: place)
            return switch node {
            case let .sequence(children):
                try layoutSequence(children, at: place)
            case let .text(text):
                try layoutText(drawnText(forTyped: text), size: size)
            case let .upright(text):
                try layoutText(text, size: size)
            case let .symbol(display, linearized, _):
                try layoutText(drawnText(forSymbol: display, linearized: linearized), size: size)
            case let .space(em):
                Box(width: em * size, height: 0, depth: 0, elements: [])
            case let .fraction(numerator, denominator):
                try layoutFraction(numerator: numerator, denominator: denominator, at: place)
            case let .radical(radicand):
                try layoutRadical(radicand, at: place)
            case let .scripts(base, subscriptNode, superscriptNode):
                try layoutScripts(
                    base: base,
                    subscriptNode: subscriptNode,
                    superscriptNode: superscriptNode,
                    at: place,
                )
            case let .accent(symbol, _, isOverline, base):
                try layoutAccent(
                    symbol: symbol,
                    isOverline: isOverline,
                    base: base,
                    at: place,
                )
            case let .wideAccent(symbol, _, base):
                try layoutWideAccent(symbol: symbol, base: base, at: place)
            case let .matrix(rows, open, close, leftAlign):
                try layoutMatrix(
                    rows: rows,
                    open: open,
                    close: close,
                    leftAlign: leftAlign,
                    size: size,
                )
            case let .scaledDelimiter(symbol, scale):
                // `plain.tex` gives \big to \Bigg boxes that reach half of scale times size from the axis.
                try bracket(symbol, covering: metrics.delimiterSize(covering: size * scale / 2, size: size), size: size)
                    ?? layoutText(symbol, size: size * scale)
            case let .delimited(pair):
                try layoutDelimited(pair, at: place)
            case let .boxed(body):
                try layoutBoxed(body, size: size)
            case let .colored(color, body):
                try colored(color).layout(body, at: place)
            }
        }

        /// A copy of this layout that draws in `color`.
        private func colored(_ color: MathTypeset.Style.Color) -> Engine {
            var copy = self
            copy.color = color
            return copy
        }

        /// The frame of `\boxed`: LaTeX's `\fbox` around the content in the display style, with a rule of 0.4 pt and a
        /// separation of 3 pt at a size of 10 pt. The frame stands on the baseline of the content.
        private func layoutBoxed(
            _ body: MathTypeset.Syntax.Node,
            size: Double,
        ) throws -> Box {
            let content = try layout(body, size: size, displayStyle: true)
            let thickness = size * 0.04
            let inset = size * 0.3 + thickness
            let width = content.width + inset * 2
            let height = content.height + inset
            let depth = content.depth + inset

            var elements: [Element] = [
                .rule(x: 0, y: height - thickness, width: width, height: thickness, color: color),
                .rule(x: 0, y: -depth, width: width, height: thickness, color: color),
                .rule(x: 0, y: -depth, width: thickness, height: height + depth, color: color),
                .rule(x: width - thickness, y: -depth, width: thickness, height: height + depth, color: color),
            ]
            elements += content.elements.map { $0.offsetBy(x: inset, y: 0) }
            return Box(width: width, height: height, depth: depth, elements: elements)
        }

        /// The brackets of `\left` and `\right` (`tex.web`, section 762): both as tall as the content asks, with their middle on
        /// the axis. The content is a subformula in the style around it. A bracket of `\middle` is as tall as the two and has no space beside it: it
        /// closes what stands before and opens what follows (`etex.ch`, the changes to sections 727 and 760).
        private func layoutDelimited(_ pair: MathTypeset.Syntax.Delimited, at place: Place) throws -> Box {
            let size = metrics.size(at: place)
            let bodies = try ([pair.body] + pair.continuations.map(\.body)).map { try layout($0, at: place) }
            let height = bodies.map(\.height).max() ?? 0
            let depth = bodies.map(\.depth).max() ?? 0
            let axisY = metrics.axisHeight(size: size)
            // The box of a character is a whole line high, not its ink, so a line of text has brackets of its own size.
            let isOneLine = height <= metrics.textHeight(size: size) && depth <= metrics.textDepth(size: size)
            let reach = max(height - axisY, depth + axisY)
            let bracketSize = isOneLine ? size : max(size, metrics.delimiterSize(covering: reach, size: size))

            func bracket(_ symbol: String?) throws -> Box {
                guard let symbol else {
                    return Box(width: metrics.nullDelimiterSpace(size: size), height: 0, depth: 0, elements: [])
                }
                if let drawn = self.bracket(symbol, covering: isOneLine ? 0 : bracketSize, size: size) {
                    return drawn
                }
                let text = try layoutText(symbol, size: bracketSize)
                guard !isOneLine else {
                    return text
                }
                let middle = metrics.delimiterMiddle(size: bracketSize)
                let baseline = axisY - middle
                return Box(
                    width: text.width,
                    height: axisY + bracketSize / 2,
                    depth: bracketSize / 2 - axisY,
                    elements: text.elements.map { $0.offsetBy(x: 0, y: baseline) },
                )
            }

            let brackets = try ([pair.open] + pair.continuations.map(\.bracket) + [pair.close]).map(bracket)
            var whole = brackets[0]
            for (body, bracket) in zip(bodies, brackets.dropFirst()) {
                for box in [body, bracket] {
                    whole = Box(
                        width: whole.width + box.width,
                        height: max(whole.height, box.height),
                        depth: max(whole.depth, box.depth),
                        elements: whole.elements + box.elements.map { $0.offsetBy(x: whole.width, y: 0) },
                    )
                }
            }
            return whole
        }

        private func layoutMatrix(
            rows: [[MathTypeset.Syntax.Node]],
            open: String,
            close: String,
            leftAlign: Bool,
            size: Double,
        ) throws -> Box {
            let cellBoxes = try rows.map { try $0.map { try layout($0, size: size, displayStyle: false) } }
            guard let columnCount = cellBoxes.map(\.count).max(), columnCount > 0 else {
                return Box(width: 0, height: 0, depth: 0, elements: [])
            }

            var columnWidths = [Double](repeating: 0, count: columnCount)
            for row in cellBoxes {
                for (column, box) in row.enumerated() {
                    columnWidths[column] = max(columnWidths[column], box.width)
                }
            }
            let columnGap = size * 0.6
            let rowGap = size * 0.3
            let rowHeights = cellBoxes.map { $0.map(\.height).max() ?? metrics.textHeight(size: size) }
            let rowDepths = cellBoxes.map { $0.map(\.depth).max() ?? metrics.textDepth(size: size) }
            let stackHeight = zip(rowHeights, rowDepths).reduce(0) { $0 + $1.0 + $1.1 }
                + rowGap * Double(max(0, cellBoxes.count - 1))
            let axisY = metrics.axisHeight(size: size)
            let topY = axisY + stackHeight / 2
            let gridWidth = columnWidths.reduce(0, +) + columnGap * Double(max(0, columnCount - 1))
            let delimiterSize = min(max(stackHeight, size), size * 3)
            let delimiterY = axisY - delimiterSize * 0.3

            func fence(_ symbol: String) throws -> Box {
                if let drawn = bracket(symbol, covering: metrics.delimiterSize(covering: stackHeight / 2, size: size), size: size) {
                    return drawn
                }
                let text = try layoutText(symbol, size: delimiterSize)
                return Box(
                    width: text.width,
                    height: 0,
                    depth: 0,
                    elements: text.elements.map { $0.offsetBy(x: 0, y: delimiterY) },
                )
            }

            var elements: [Element] = []
            var xOrigin = 0.0
            var fenceHeight = 0.0
            var fenceDepth = 0.0
            if !open.isEmpty {
                let openBox = try fence(open)
                (fenceHeight, fenceDepth) = (openBox.height, openBox.depth)
                elements += openBox.elements
                xOrigin = openBox.width + columnGap * 0.5
            }

            var cursorY = topY
            for (rowIndex, row) in cellBoxes.enumerated() {
                let rowBaseline = cursorY - rowHeights[rowIndex]
                var columnX = xOrigin
                for column in 0 ..< columnCount {
                    if column < row.count {
                        let box = row[column]
                        let cellX = columnX + (leftAlign ? 0 : (columnWidths[column] - box.width) / 2)
                        elements += box.elements.map { $0.offsetBy(x: cellX, y: rowBaseline) }
                    }
                    columnX += columnWidths[column] + columnGap
                }
                cursorY = rowBaseline - rowDepths[rowIndex] - rowGap
            }

            var totalWidth = xOrigin + gridWidth
            if !close.isEmpty {
                let closeBox = try fence(close)
                (fenceHeight, fenceDepth) = (max(fenceHeight, closeBox.height), max(fenceDepth, closeBox.depth))
                elements += closeBox.elements.map { $0.offsetBy(x: totalWidth + columnGap * 0.5, y: 0) }
                totalWidth += columnGap * 0.5 + closeBox.width
            }

            return Box(
                width: totalWidth,
                height: max(topY, fenceHeight),
                depth: max(0, stackHeight / 2 - axisY, fenceDepth),
                elements: elements,
            )
        }

        func layoutAccent(
            symbol: String,
            isOverline: Bool,
            base: MathTypeset.Syntax.Node,
            at place: Place,
        ) throws -> Box {
            let size = metrics.size(at: place)
            let baseBox = try layout(base, at: place.with(place.style.cramped))
            let gap = size * 0.12
            let ruleThickness = metrics.radicalRuleThickness(size: size)
            var elements = baseBox.elements

            // With the face's ink known, the mark clears the top of the ink of the letter, which is lower for a small letter
            // than the box of a line of text.
            let inkGap = size * 0.08
            let baseTop = Self.isShortLetter(base) ? size * 0.45 : baseBox.height

            if isOverline {
                let ruleY = accentInk.isEmpty ? baseBox.height + gap : baseTop + inkGap
                elements.append(.rule(
                    x: 0,
                    y: ruleY,
                    width: baseBox.width,
                    height: ruleThickness,
                    color: color,
                ))
                return Box(
                    width: baseBox.width,
                    height: max(baseBox.height, ruleY + ruleThickness),
                    depth: baseBox.depth,
                    elements: elements,
                )
            }

            // The vector arrow is the one accent outside ASCII, so a layout that cannot draw it writes `>`. Its glyph is the arrow of running text, a
            // full em wide, so it is set smaller to sit over one letter, near the width of TeX's own accent (`plain.tex`: `\vec` is a math accent of
            // the math italic family).
            let arrow = "\u{2192}"
            let drawn = symbol == arrow ? symbolText(display: arrow, linearized: ">") : symbol
            let accentSize = size * (drawn == arrow ? 0.6 : 0.9)
            let accent = try layoutText(drawn, size: accentSize)
            let accentX = max(0, (baseBox.width - accent.width) / 2)
            let ink = accentInk[drawn]
            let accentY = ink.map { baseTop + inkGap - $0.lowerBound * accentSize } ?? baseBox.height + gap
            elements += accent.elements.map { $0.offsetBy(x: accentX, y: accentY) }
            return Box(
                width: max(baseBox.width, accentX + accent.width),
                height: ink.map { max(baseBox.height, accentY + $0.upperBound * accentSize) } ?? accentY + accent.height,
                depth: baseBox.depth,
                elements: elements,
            )
        }

        /// A single letter that stands no taller than an x: Latin and Greek lower case without an ascender.
        static func isShortLetter(_ node: MathTypeset.Syntax.Node) -> Bool {
            let short = "acegmnopqrsuvwxyzαγεηικμνοπρστυχω"
            return switch node {
            case let .text(text):
                text.count == 1 && short.contains(text)
            case let .symbol(display, _, _):
                display.count == 1 && short.contains(display)
            case let .sequence(children):
                children.count == 1 && isShortLetter(children[0])
            default:
                false
            }
        }

        private func layoutSequence(
            _ children: [MathTypeset.Syntax.Node],
            at place: Place,
        ) throws -> Box {
            let size = metrics.size(at: place)
            var cursor = 0.0
            var elements: [Element] = []
            var height = 0.0
            var depth = 0.0

            // The classes of the atoms, after the two rules that turn a binary operator without two operands into an ordinary atom;
            // nil for a child that is not an atom (a typed space, an explicit space): it has no space of its own by class.
            let classes = try Self.cancelledClasses(of: children)
            var previous: AtomClass?
            var previousDrawn: (text: String, isSymbol: Bool)?
            var typedSpace: Box?

            for (child, atom) in zip(children, classes) {
                let drawn = drawnText(of: child)
                if let atom {
                    var glue = 0
                    if let previous, let mu = Spacing.mu(between: previous, and: atom, largeStyle: place.style.isLarge) {
                        glue = mu
                        cursor += Double(mu) * size / 18
                    }
                    // A typed space is ignored in math, as in TeX, except where two words drawn from symbols would run together
                    // (`\alpha \beta` drawn as "alpha" and "beta" in the ASCII fallback) and the classes give no space between them.
                    if let typedSpace, glue == 0, let previousDrawn, let drawn, previousDrawn.isSymbol || drawn.isSymbol,
                       previousDrawn.text.last?.isASCIIWordCharacter == true, drawn.text.first?.isASCIIWordCharacter == true
                    {
                        cursor += typedSpace.width
                    }
                    previous = atom
                    typedSpace = nil
                } else if case let .text(text) = child, text.allSatisfy(\.isWhitespace) {
                    // A typed space is ignored in math: the space between atoms comes from their classes.
                    typedSpace = try layout(child, at: place)
                    continue
                } else {
                    typedSpace = nil
                }
                previousDrawn = drawn
                let box = try layout(child, at: place)
                elements += box.elements.map { $0.offsetBy(x: cursor, y: 0) }
                cursor += box.width
                height = max(height, box.height)
                depth = max(depth, box.depth)
            }

            return Box(width: cursor, height: height, depth: depth, elements: elements)
        }

        /// The text a child draws when it is a character or a symbol, and whether it is a symbol; nil for any other node.
        private func drawnText(of node: MathTypeset.Syntax.Node) -> (text: String, isSymbol: Bool)? {
            switch node {
            case let .text(text), let .upright(text):
                (text, false)
            case let .symbol(display, linearized, _):
                (symbolText(display: display, linearized: linearized), true)
            default:
                nil
            }
        }

        /// The class of each child, or nil for a child that is not an atom, after the cancellation of the binary operators.
        private static func cancelledClasses(of children: [MathTypeset.Syntax.Node]) throws -> [AtomClass?] {
            var classes: [AtomClass?] = try children.map(atomClass(of:))
            var lastIndex: Int?
            for index in classes.indices {
                guard let current = classes[index] else {
                    continue
                }
                if let last = lastIndex, let before = classes[last] {
                    if current == .bin, [.bin, .op, .rel, .open, .punct].contains(before) {
                        classes[index] = .ord
                    } else if before == .bin, [.rel, .close, .punct].contains(current) {
                        classes[last] = .ord
                    }
                } else if current == .bin {
                    classes[index] = .ord
                }
                lastIndex = index
            }
            if let last = lastIndex, classes[last] == .bin {
                classes[last] = .ord
            }
            return classes
        }

        /// The class of one node: a character or a symbol by its table, a fraction inner, a scripted atom the class of its base, a
        /// space no atom, anything else ordinary.
        private static func atomClass(of node: MathTypeset.Syntax.Node) throws -> AtomClass? {
            switch node {
            case let .text(text), let .upright(text):
                if text.allSatisfy(\.isWhitespace) {
                    return nil
                }
                return text.count == 1 ? text.first.map(AtomClass.ofCharacter) : .ord
            case let .symbol(display, _, isBigOperator):
                guard let atom = AtomClass.ofSymbol(display: display, isBigOperator: isBigOperator) else {
                    throw Failure.unclassifiedSymbol(display)
                }
                return atom
            case .fraction:
                // `\frac` is a group in LaTeX (`{...\over...}`), hence one ordinary atom; only a bare `\over` would be inner.
                return .ord
            case let .scripts(base, _, _):
                return try atomClass(of: base) ?? .ord
            case let .scaledDelimiter(symbol, _):
                return AtomClass.ofDelimiter(symbol)
            case .delimited:
                return .inner
            case .space:
                return nil
            default:
                return .ord
            }
        }

        /// Picks the drawable string for a symbol command according to
        /// ``symbolStyle``: the Unicode `display` glyph, the ASCII `linearized`
        /// transliteration, or a per-symbol choice driven by a font-coverage
        /// closure.
        func symbolText(display: String, linearized: String) -> String {
            switch symbolStyle {
            case .unicode:
                display
            case .asciiFallback:
                linearized
            case .unicodeWhereCovered:
                (symbolCoverage?(display) ?? false) ? display : linearized
            }
        }

        private func layoutText(_ text: String, size: Double) throws -> Box {
            guard !text.isEmpty else {
                return Box(width: 0, height: 0, depth: 0, elements: [])
            }

            let run = Run(text: text, font: font, size: size, color: color)
            return try Box(
                width: measureText(run),
                height: metrics.textHeight(size: size),
                depth: metrics.textDepth(size: size),
                elements: [.text(run: run, x: 0, y: 0)],
            )
        }

        private func layoutFraction(
            numerator: MathTypeset.Syntax.Node,
            denominator: MathTypeset.Syntax.Node,
            at place: Place,
        ) throws -> Box {
            let size = metrics.size(at: place)
            let displayStyle = place.style.level == .display
            let numeratorBox = try layout(numerator, at: place.with(place.style.numerator))
            let denominatorBox = try layout(denominator, at: place.with(place.style.denominator))
            let padding = metrics.fractionPadding(size: size)
            let numeratorGap = metrics.fractionNumeratorGap(size: size, displayStyle: displayStyle)
            let denominatorGap = metrics.fractionDenominatorGap(size: size, displayStyle: displayStyle)
            let ruleThickness = metrics.fractionRuleThickness(size: size)
            let axisY = metrics.axisHeight(size: size)
            let ruleY = axisY - ruleThickness / 2
            let width = max(numeratorBox.width, denominatorBox.width) + padding * 2
            let numeratorBaseline = axisY + ruleThickness / 2 + numeratorGap + numeratorBox.depth
            let denominatorBaseline = axisY - ruleThickness / 2 - denominatorGap - denominatorBox.height
            let numeratorX = (width - numeratorBox.width) / 2
            let denominatorX = (width - denominatorBox.width) / 2

            var elements: [Element] = [
                .rule(x: 0, y: ruleY, width: width, height: ruleThickness, color: color),
            ]
            elements += numeratorBox.elements.map { $0.offsetBy(x: numeratorX, y: numeratorBaseline) }
            elements += denominatorBox.elements.map { $0.offsetBy(x: denominatorX, y: denominatorBaseline) }
            let ruleHeight = max(axisY + ruleThickness / 2, 0)
            let ruleDepth = max(-(axisY - ruleThickness / 2), 0)

            return Box(
                width: width,
                height: max(ruleHeight, numeratorBaseline + numeratorBox.height),
                depth: max(ruleDepth, abs(denominatorBaseline) + denominatorBox.depth),
                elements: elements,
            )
        }

        private func layoutRadical(
            _ radicand: MathTypeset.Syntax.Node,
            at place: Place,
        ) throws -> Box {
            let size = metrics.size(at: place)
            let displayStyle = place.style.level == .display
            let radicandBox = try layout(radicand, at: place.with(place.style.cramped))
            if let drawn = rootWithSign(of: radicandBox, size: size, displayStyle: displayStyle) {
                return drawn
            }
            let gap = metrics.radicalHorizontalGap(size: size)
            let verticalGap = metrics.radicalVerticalGap(size: size, displayStyle: displayStyle)
            let ruleThickness = metrics.radicalRuleThickness(size: size)
            let extraAscender = metrics.radicalExtraAscender(size: size)

            // The vinculum (overbar) sits above the radicand; the radical sign is two
            // strokes drawn as vectors so it scales with the radicand height instead
            // of being a fixed glyph. The up-stroke meets the left end of the vinculum.
            let overbarY = radicandBox.height + verticalGap
            let signWidth = max(size * 0.55, (overbarY + radicandBox.depth) * 0.42)
            let radicandX = signWidth + gap
            let valleyX = signWidth * 0.4
            let bottomY = -radicandBox.depth
            let leftY = overbarY * 0.45

            var elements: [Element] = [
                .line(x1: 0, y1: leftY, x2: valleyX, y2: bottomY, thickness: ruleThickness, color: color),
                .line(x1: valleyX, y1: bottomY, x2: signWidth, y2: overbarY, thickness: ruleThickness, color: color),
                // Over the gap and the radicand: the radicand starts one gap after the sign.
                .rule(x: signWidth, y: overbarY, width: gap + radicandBox.width, height: ruleThickness, color: color),
            ]
            elements += radicandBox.elements.map { $0.offsetBy(x: radicandX, y: 0) }

            return Box(
                width: signWidth + gap + radicandBox.width,
                height: overbarY + ruleThickness + extraAscender,
                depth: radicandBox.depth,
                elements: elements,
            )
        }

        private func layoutScripts(
            base: MathTypeset.Syntax.Node,
            subscriptNode: MathTypeset.Syntax.Node?,
            superscriptNode: MathTypeset.Syntax.Node?,
            at place: Place,
        ) throws -> Box {
            // The integrals too, where TeX sets their limits beside the sign: a choice of look, not an oversight.
            if place.style.level == .display, base.isBigOperator {
                return try layoutLimits(
                    base: base,
                    lower: subscriptNode,
                    upper: superscriptNode,
                    at: place,
                )
            }

            let size = metrics.size(at: place)
            let baseBox = try layout(base, at: place)
            let scriptSize = metrics.size(at: place.with(place.style.subscript))
            let subscriptBox = try subscriptNode.map { try layout($0, at: place.with(place.style.subscript)) }
            let superscriptBox = try superscriptNode.map { try layout($0, at: place.with(place.style.superscript)) }
            let scriptGap = metrics.spaceAfterScript(size: size)
            let scriptX = baseBox.width + scriptGap
            let superscriptY = metrics.superscriptShiftUp(size: size, baseBox: baseBox, isCramped: place.style.isCramped)
            let subscriptY = -metrics.subscriptShiftDown(size: size, baseBox: baseBox, scriptSize: scriptSize)

            var elements = baseBox.elements
            var scriptWidth = 0.0
            var height = baseBox.height
            var depth = baseBox.depth

            if let superscriptBox {
                elements += superscriptBox.elements.map { $0.offsetBy(x: scriptX, y: superscriptY) }
                scriptWidth = max(scriptWidth, superscriptBox.width)
                height = max(height, superscriptY + superscriptBox.height)
            }

            if let subscriptBox {
                elements += subscriptBox.elements.map { $0.offsetBy(x: scriptX, y: subscriptY) }
                scriptWidth = max(scriptWidth, subscriptBox.width)
                depth = max(depth, abs(subscriptY) + subscriptBox.depth)
            }

            return Box(
                width: baseBox.width + scriptGap + scriptWidth,
                height: height,
                depth: depth,
                elements: elements,
            )
        }

        private func layoutLimits(
            base: MathTypeset.Syntax.Node,
            lower: MathTypeset.Syntax.Node?,
            upper: MathTypeset.Syntax.Node?,
            at place: Place,
        ) throws -> Box {
            let size = metrics.size(at: place)
            // A sign grows in display style; an operator written as a word (`\lim`) keeps the size of the text.
            let baseSize = base.isWordOperator ? size : metrics.displayOperatorSize(size: size)
            let baseBox = try layout(base, size: baseSize, displayStyle: false)
            let lowerBox = try lower.map { try layout($0, at: place.with(place.style.subscript)) }
            let upperBox = try upper.map { try layout($0, at: place.with(place.style.superscript)) }
            let upperGap = metrics.upperLimitGap(size: size)
            let lowerGap = metrics.lowerLimitGap(size: size)
            let width = max(baseBox.width, lowerBox?.width ?? 0, upperBox?.width ?? 0)
            let baseX = (width - baseBox.width) / 2

            var elements = baseBox.elements.map { $0.offsetBy(x: baseX, y: 0) }
            var height = baseBox.height
            var depth = baseBox.depth

            if let upperBox {
                let upperY = baseBox.height + upperGap + upperBox.depth
                elements += upperBox.elements.map { $0.offsetBy(x: (width - upperBox.width) / 2, y: upperY) }
                height = upperY + upperBox.height
            }

            if let lowerBox {
                let lowerY = -baseBox.depth - lowerGap - lowerBox.height
                elements += lowerBox.elements.map { $0.offsetBy(x: (width - lowerBox.width) / 2, y: lowerY) }
                depth = abs(lowerY) + lowerBox.depth
            }

            return Box(width: width, height: height, depth: depth, elements: elements)
        }
    }
}

private extension Character {
    /// An ASCII letter or digit: what runs together with a neighbour of the same kind when the two are drawn side by side.
    var isASCIIWordCharacter: Bool {
        isASCII && (isLetter || isNumber)
    }
}

private extension MathTypeset.Syntax.Node {
    /// An operator whose name is written out, such as `\lim` and `\max`: its display text is ASCII, where a sign's is not.
    /// Read from the node and not from what is drawn, so a sum spelled out for want of its glyph is still a sign.
    var isWordOperator: Bool {
        if case let .symbol(display, _, isBigOperator) = self {
            return isBigOperator && display.allSatisfy(\.isASCII)
        }
        return false
    }

    var isBigOperator: Bool {
        if case let .symbol(_, _, isBigOperator) = self {
            return isBigOperator
        }
        return false
    }
}
