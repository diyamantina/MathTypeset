---
title: "A wide hat and a wide tilde are no wider than the ordinary ones"
state: open
labels: ["gap", "enhancement"]
created: 2026-12-16
updated: 2026-12-16
---

## What happens

`\widehat` and `\widetilde` give the same node as `\hat` and `\tilde` (the table `accents` in
`MathTypeset.Syntax.Parser.Scanner`), so over two letters the sign has the width it has over one.

## What it needs

The MATH table has horizontal constructions, and `MathTypeset.OpenType.Table.Variants.horizontalConstructions` reads them.
Nothing chooses among them. The choice of a tall form (`verticalForm`) is the pattern, with the width in place of the height,
and `Element.glyph` can carry the result. The tree must keep wide and ordinary apart. Which forms Latin Modern Math has for
the two signs was not read yet.

## Acceptance

Over `AB` the sign is the widest form of the font that is no wider than the letters, compared with a hand-computed example;
over one letter, and for a font without such forms, it stays as it is; the spoken form is unchanged.
