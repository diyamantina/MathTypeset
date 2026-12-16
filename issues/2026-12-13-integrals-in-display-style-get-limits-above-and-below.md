---
title: "In display style the limits of an integral are set above and below, not beside"
state: closed
labels: ["before-1.0", "bug"]
created: 2026-12-13T00:00:00+01:00
updated: 2026-12-13T00:00:00+01:00
---

## What

In display style `\int_0^1` and `\oint` place their limits above and below the sign. In TeX the two integrals are
`\nolimits` operators: the limits stay beside the sign in both styles. `\sum`, `\prod`, `\lim`, `\max` are right.

## How seen

The torture output (`Tests/Torture/expected.txt`), the `\sum ... \inf` line: in the `display` box the `0` and `1` of
the integral are centred below and above it.

## Acceptance

A display integral has its scripts beside it, a test says so by coordinates, and the expected file is updated with a
reviewed diff.

## Comments

2026-12-13: fixed. `\int` and `\oint` keep their scripts beside the sign; `MathIntegralLimitsTests` holds it and the
torture answer changed only on the lines with an integral's scripts.

2026-12-16: overturned by the owner after seeing the page: the limits are above and below again. See
`2026-12-16-the-limits-beside-a-display-integral-look-wrong.md`.
