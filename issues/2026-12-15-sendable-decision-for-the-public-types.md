---
title: "Decide Sendable for the public types that are not"
state: closed
labels: ["before-1.0"]
created: 2026-12-15
---

## What

Issue 3 nested every type under `MathTypeset.<Area>.<Name>` and left the concurrency decision of each public type as it was. Most public types are not `Sendable`: the parser (`MathTypeset.Syntax.Parser`), the linearizer (`MathTypeset.Speech.Linearizer`), the layout (`MathTypeset.Layout.Engine`, which holds closures), the byte reader (`MathTypeset.OpenType.ByteReader`) and the MATH table and its parser (`MathTypeset.OpenType.Table`, `.Table.Parser`). Decide each one: make it `Sendable` where its stored properties allow it, or say why it is not.

## Why

After 1.0 adding `Sendable` to a type is source compatible, but removing it, or changing a closure property to `@Sendable`, is not. A consumer that renders on several tasks needs to know which values it may share.

## Oracle first

The reference is the compiler: a list of every public type with its conformance, produced by building the target with strict concurrency checking, compared with the reviewed list in `Knowledge/public-names.md`. A type that cannot be `Sendable` names the property that prevents it.

## Acceptance

Every public type of `Knowledge/public-names.md` is marked Sendable or not Sendable with the reason, the strict-concurrency build of the package shows no warning, and the CHANGELOG names every change that is source breaking.

## Found

2026-12-15, while closing issue 3. Not started.

## Comments

### 2026-12-16

Decided and done. The plain values are `Sendable`, 14 of them newly so. `MathTypeset.Layout.Engine` is not, on purpose: it
stores the caller's closures, and with those `@Sendable` MarkdownPDF stops compiling at three places. The reasons are in
`Knowledge/public-names.md`, section "Sendable", and in the engine's documentation. `MathSendableTests` holds the list: the
compiler checks each yes, and a public type without a decision fails.
