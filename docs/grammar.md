# The grammar of the TeX subset

What `MathTypeset.Syntax.Parser` reads. A formula outside this grammar is refused with a `MathTypeset.Syntax.Parser.Failure`; the few places where
something is accepted and not drawn as TeX would draw it are listed under "Limits".

`MathGrammarTests` holds the name lists below equal to the parser's tables, in both directions.

## Productions

```text
formula     = sequence                      (not empty)
sequence    = { scripted }
scripted    = atom [ "^" body ] [ "_" body ]   (either order, each at most once)
body        = "{" sequence "}" | atom
atom        = "{" sequence "}" | character | whitespace | command
command     = symbol
            | accent group
            | "\frac" group group
            | "\sqrt" group
            | "\operatorname" group
            | "\text" "{" text "}"
            | "\boxed" group
            | "\textcolor" "{" colour "}" group
            | "\quad" | "\qquad"
            | scale delimiter
            | "\left" delimiter sequence { "\middle" delimiter sequence } "\right" delimiter
            | "\begin" "{" name "}" row { "\\" row } "\end" "{" name "}"
            | escape
group       = "{" sequence "}"
row         = sequence { "&" sequence }
```

A run of whitespace is one space. A command name is a backslash and letters; it ends at the first other character.
In `\text`, braces group and are not drawn, `\{` and `\}` are the braces, and everything else is kept as typed. The two
names of `\begin` and `\end` must be the same. Nesting deeper than 50 levels is refused.

## Names

Symbols:

```text symbols
alpha beta gamma delta epsilon theta lambda mu pi sigma phi omega Gamma Delta Theta Lambda Pi Sigma Phi Omega
zeta eta iota kappa nu xi rho tau upsilon chi psi varepsilon varphi vartheta varpi varrho varsigma Xi Psi Upsilon
leq le geq ge neq times cdot pm infty rightarrow to approx equiv sim propto ll gg subset supset subseteq supseteq
in notin ni mid parallel leftarrow gets leftrightarrow Rightarrow Leftarrow Leftrightarrow mapsto div ast star circ
bullet oplus ominus otimes cup cap wedge vee emptyset forall exists nabla partial angle ldots cdots dots prime hbar
ell aleph sin cos tan cot sec csc log ln exp deg gcd
sum prod int oint coprod bigcup bigcap lim max min sup inf
```

Colours of `\textcolor`, the base names of the LaTeX package `xcolor`; any other name is refused:

```text colors
black white red green blue cyan magenta yellow gray darkgray lightgray brown lime olive orange pink purple teal violet
```

Accents:

```text accents
hat tilde vec dot ddot check acute grave bar overline
```

Accents as wide as what they stand over:

```text wide accents
widehat widetilde
```

Scales, each followed by a delimiter:

```text scales
big bigl bigr Big Bigl Bigr bigg biggl biggr Bigg Biggl Biggr
```

Environments:

```text environments
matrix pmatrix bmatrix Bmatrix vmatrix Vmatrix cases
```

Delimiters written as one character, bare or after a backslash (`.` draws nothing):

```text delimiters
( ) [ ] { } | / < > .
```

Delimiters written as a name:

```text named-delimiters
langle rangle vert lvert rvert backslash
```

Escapes: `\{` `\}` `\_` `\^` `\\` `\$` are the character; `\,` `\:` `\;` `\!` and a backslash before a space are
spaces of 3, 4, 5, -3 and 6 eighteenths of an em.

## Limits

- An error says what is wrong and, for a command, its name. It does not say where in the formula.
- Outside a matrix `&` is drawn as typed, and so are `~`, `%` and `#`, which TeX reads as something else.
- `\sqrt` takes no index: `\sqrt[3]{x}` is refused.
- `\right` and `\middle` without `\left`, `\end` without `\begin` and `\newcommand` are refused by name.
- Every other command is refused by name. Some common ones: `\binom`, `\dfrac`, `\mathbf`, `\mathbb`, `\mathrm`,
  `\overset`, `\underline`, `\lfloor`, `\lceil`, `\vdots`, `\color`.
