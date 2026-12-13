---
title: "A font constant of zero is replaced by a guessed fraction of the size"
state: closed
labels: ["bug"]
created: 2026-12-13
updated: 2026-12-13
---

## What

`MathLayoutMetrics` reads a MATH constant only when it is greater than zero. A font that says zero, or a negative number, gets the fallback fraction of the size instead. For `spaceAfterScript` a font value of 0 gives 0.08 of the size; for `fractionNumeratorGapMin` 0 gives 0.24.

Seen: in the code (`Sources/MathTypeset/MathLayoutMetrics.swift`, `scaledConstant`), and held as it is by `MathMetricsOracleTests.zeroConstant`.

Not seen: a real font with such a value, or a formula that looks wrong because of it.

## To do

Decide with issue 7 which constants may be zero or negative according to the OpenType specification, read those as the font gives them, and change the test.

## Decided and fixed (2026-12-13)

The OpenType MATH page (version 1.9.1) types the value records as design units, says the constants are in most cases
assumed to be positive, and gives zero no meaning of "not set". So zero is the font's value and is used, a negative
value is still read as absent, and a rule thickness of zero keeps the fallback bar. Proof: `MathMetricsOracleTests`,
`zeroConstant` and `zeroRuleThickness`. Not seen: a real font with such a value.
