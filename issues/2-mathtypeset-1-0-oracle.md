---
number: 2
title: "MathTypeset 1.0 oracle"
state: closed
labels: ["before-1.0", "enhancement"]
assignees: []
created: 2026-11-24T09:55:10+01:00
updated: 2026-12-13
host: https://codeberg.org/MarkdownPDFHQ/MathTypeset/issues/2
synced: 2026-11-26T03:39:10+01:00 9c7ef028eccd
neutralized: 2
---

## What

State, before any production work of the 1.0 series, the answer key of every correctness surface of the package. The surfaces, read from the code: (1) the parser, which turns a TeX math subset into a MathNode tree; (2) the linearizer, which turns the tree into plain text; (3) the layout, which turns the tree into a positioned MathBox with the box-and-glue rules; (4) the OpenType MATH table parser, which reads constants from font bytes; (5) the metrics, which turn those constants into layout parameters. For each surface write: the correctness question; the input domain; the authority (a closed form, a slow reference, a differential path, a live platform witness, an evidence ledger); the equivalence relation (exact by default, a derived or measured and named tolerance only); the failure report; the classification of every case (handled, failed, unsupported, intentionally divergent, ineligible, blocked, with no silent skip); the negative controls (a planted fault that must turn the check red); and the parity of any optimized path with the slow path. List which 1.0 items are blocked until their oracle exists.

## Why

Without an answer key, a passing test only says the code agrees with itself. Every item below that makes a correctness claim needs this first.

## Oracle first

This issue is the oracle: the reference is the oracle-first rule applied surface by surface, and the check is a document in the repository with one section per surface and a test that fails when a surface has no section.

## Acceptance

A document in the repository names the five surfaces above (and any the code review adds) with every field listed, a test fails when a section is missing or empty, and the issues blocked on it say so in a comment.

## Comments

### 2026-12-05

Read at `a764948`. `docs/oracle.md` exists with a test. Two things keep this open: the linearizer and the metrics have no section of their own (they are named inside other sections), and section 3 still says there are no atom classes and no spacing table, above the rows that describe both.

### 2026-12-13: done

`docs/oracle.md` now has seven sections, the five surfaces of this issue among them: the linearizer (6) and the metrics (7) have their own, and section 3 no longer says there are no atom classes. `MathOracleDocumentTests` fails on a missing field and on an empty one (planted and caught). The eight issues that wait for this one carry their note. Commits `dfa4350` and `25463b4`; 80 tests passed.

Closing this does not say the answer keys are strong: sections 2, 4 and 5 state themselves as weak or absent, and issues 4, 9 and 10 are where they are built.
