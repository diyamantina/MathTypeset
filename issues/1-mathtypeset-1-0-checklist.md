---
number: 1
title: "MathTypeset 1.0 checklist"
state: open
labels: ["before-1.0", "enhancement"]
assignees: []
created: 2026-11-24T09:55:09+01:00
updated: 2026-12-05T17:20:00+01:00
host: https://codeberg.org/MarkdownPDFHQ/MathTypeset/issues/1
synced: 2026-11-26T03:39:10+01:00 c977f3a7b182
neutralized: 2
---

## What

The checklist of everything that must be closed or decided before MathTypeset 1.0 is tagged. Each line is an issue labelled `before-1.0`.

## Status on 2026-12-16

Read from the issue files. A box is ticked only when the whole acceptance of its issue is met.

17 items: done 4, partly done 8, not started 5. On 2026-12-16 the proof of #3 was run again; the other verdicts follow the notes in their files.

### Gate

MathTypeset goes to 1.0 together with TileDown and MarkdownPDF. None of the three is released as 1.0 alone: TileDown 1.0 is released only when MathTypeset and MarkdownPDF each have their own 1.0 checklist done. The order of the releases is MathTypeset 1.0 first, then MarkdownPDF 1.0, then TileDown 1.0.

### First: the oracle

- [x] #2 MathTypeset 1.0 oracle: the answer key of every correctness surface, stated before the work. The items marked "blocked by #2" below waited for it. (done 2026-12-13)

### Promise

- [x] #3 Public API reviewed and nested under the package name (done 2026-12-15, `cb7b815`; the `Sendable` decision 2026-12-16, `cdbc1e4`)
- [ ] #16 1.0 is frozen: bug fixes only after the last feature, and the public API is one reviewed file (not started)
- [ ] #15 Platforms, packaging and the release path (partly done)

### Correctness (blocked by #2)

- [ ] #4 The grammar of the supported TeX subset is written, and every unsupported command is reported by name (partly done)
- [ ] #5 The layout rules are a table against the TeXbook math layout, each rule tested by a hand-computed example (partly done: atom classes and spacing)
- [ ] #6 Layout arithmetic is integer, or a proof that the floating-point path is identical on every platform (not started)
- [ ] #7 The font parameters are read from the font's own MATH constants, and each is measured against its source (partly done)
- [x] #8 The OpenType MATH table parser reads hostile bytes without a crash (done 2026-12-13)
- [ ] #18 Spacing and any breaking claim are checked by a slow exhaustive reference on small inputs (partly done)
- [x] #9 A torture test: one adversarial formula that uses every feature and every edge at once (done 2026-12-13)
- [ ] #10 Determinism: the same input and version give byte-identical output on every machine (partly done: macOS measured, Linux run open)

### The layout engine (the 1.0 scope decision of 2026-11-24)

MathTypeset 1.0 includes a TeX-grade layout engine: formulas that look wrong are the user-facing flaw of a math library, so the three 1.0 releases wait for it (the owner's rule: the better route for the person using the product wins, even when it is harder or slower to build). Issues #5 and #18 are the engine's items again; their correction comments of 2026-11-24 are the record of what the code did not have. The order of the work, by visible value, each slice with its oracle first and each re-baselining the rendered formulas on purpose (a reviewed diff of the formula pictures):

0. The font-table reader gets its tests and the oracle is written (#2, #7, #8): the constants, the byte reader, hostile bytes. Estimate 1 week.
1. Atom classes and the inter-atom spacing table (#5, #18). Estimate 2 weeks.
2. The style cascade with cramped forms (#5). Estimate 1.5 weeks.
3. Growing delimiters for left and right, and the rest of the delimiter rules (#5). Estimate 1 week.
4. The remaining Appendix G rules: fractions, radicals, scripts and limits, accents (#5). Estimate 2 weeks.
5. Line breaking as its own named slice: it is in 1.0 or it is a named limit, decided after slice 4. Estimate 2 to 3 weeks if in.

The estimates were written before anything was built and are UNVERIFIED; they add up to 6 to 10 weeks of focused work. The extraction of the extended Markdown (byte-for-byte corpus, current math output unchanged) comes before slice 1, and the corpus is re-baselined once after it.

State on 2026-12-05: slice 1 is built and in 0.8.0, and part of slice 0 exists (reader tests, the oracle document). Issues #2, #7 and #8 are not complete as written.

### Speed

- [ ] #11 Performance: measured rows with paired release numbers, and the decision on an Apple counterpart (not started)

### Documentation and release

- [ ] #12 Literate: each correctness-critical algorithm has its reason, its invariant and a worked example in the DocC catalog (not started)
- [ ] #13 The not-verified list shrinks to named limits (not started)
- [ ] #14 Gaps that the TileDown 1.0 work finds in MathTypeset (partly done: the four recorded gaps are fixed, the list stays open until the tag)
- [ ] #17 Errata log: every defect found after the 1.0 candidate is recorded (partly done: the log and its check; no candidate yet)

## Why

One place to see how far 1.0 is, and to tell a reader what is promised and what is not.

## Oracle first

The checklist is complete when every item above is closed. The reference for "every issue labelled `before-1.0` is on the list" is the set of files in `issues/` that carry the label; a labelled issue that is missing from the list, or a list item whose issue lacks the label, is a defect of this issue. The list is counted once at tagging time and that count is the floor.

Struck on 2026-12-05, because issue files are the only record since 2026-11-27 and nothing is synced with a host tracker: ~~"and `issuesync --check` agrees"~~; ~~"the host's own issue list filtered by that label"~~.

## Acceptance

Every checkbox above is ticked, and every linked issue is closed in its file or has its decision written down.

Struck on 2026-12-05, for the same reason: ~~"and `issuesync --repo . --check` prints nothing and exits 0"~~.

## Not in scope

Work not tied to one of the issues above.
