---
title: "The pre-push hook builds with the package caches in their default place, on the internal drive"
state: closed
labels: ["bug"]
created: 2026-12-13T00:00:00+01:00
updated: 2026-12-13T00:00:00+01:00
---

## What

`.githooks/pre-push` runs `swift build && swift test` with no `--cache-path`, `--config-path` or `--security-path`, so
the package manager writes under the home folder even when the machine keeps build output on another drive. It also
runs the whole build and test on a push that only deletes a branch.

## Acceptance

The hook passes the paths through (from the environment, with the default as the fallback) and skips the Swift gates
when a push carries no commit.

## Fixed (2026-12-13)

The hook takes `SWIFT_ARGS`, `SWIFTFORMAT_ARGS` and `SWIFTLINT_ARGS` from the environment, and a push that only
deletes runs nothing. Proof: `swift test --filter MathPrePushHookTests`, with the Swift tools replaced by stubs.
