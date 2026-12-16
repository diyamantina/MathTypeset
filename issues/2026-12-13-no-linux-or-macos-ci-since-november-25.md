---
title: "No Linux or macOS CI has run since 2026-11-25: the main runner cannot reach Docker"
state: open
labels: ["before-1.0", "bug"]
created: 2026-12-13T00:00:00+01:00
updated: 2026-12-13T00:00:00+01:00
---

## What

MEASURED on the runner machine, read only, 2026-12-13: the main runner daemons of TileDownHQ and MarkdownPDFHQ exit on
start with "cannot ping the docker daemon" (the Colima socket) and are restarted every ten seconds. Their last tasks
were taken on 2026-11-25, at 19:03 (MarkdownPDFHQ) and 19:16 (TileDownHQ). Jobs labelled for them wait and are never
run, so no push since then has a Linux or macOS result. The `quick` runners are up; why the MathTypeset style job there
fails after one second is not known.

## Acceptance

Docker answers on the runner machine with its disk on the external drive, both main runners stay up, and the Linux and
macOS jobs of the current main of each repository have run, with their results recorded here. A stopped runner is
noticed within a day.

2026-12-16: the Linux, macOS and documentation jobs of `cdbc1e4` and `78cf966` were waiting for a runner or cancelled, read
from the host's list between 21:55 and 22:08. No Linux result exists for them. The style job runs and fails.
