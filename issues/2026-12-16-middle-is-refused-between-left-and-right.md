---
title: "`\middle` between `\left` and `\right` is refused"
state: open
labels: ["gap", "enhancement"]
created: 2026-12-16
updated: 2026-12-16
---

## What happens

The parser does not know `\middle`, so a formula such as `\left( a \middle| b \right)` is refused by name and its user
prints the source. `tex.web` has no such command; it came with e-TeX.

## What it needs

`MathTypeset.Syntax.Delimited` takes a field for the parts, no new case in the tree. The bracket in the middle is as tall as
the outer two, and the spoken form names it.

## Acceptance

One and several `\middle` in a pair are laid out as tall as the pair, with a hand-computed example; outside a pair the command
is refused by name; `docs/grammar.md` lists it.
