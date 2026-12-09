---
name: release-codebase-scan
captured: 2026-12-06
what: "As we get to a release, automatically scan the codebase to update the codebase folder"
severity: medium
context: "The .planning/codebase/ map (architecture, conventions, stack, testing) drifts as phases ship — refresh it automatically at release time instead of leaving stale stubs/mappings"
files:
  - .planning/codebase/
---

## Problem

The `.planning/codebase/` folder is only populated by researcher probes (setup, brownfield repos) and never revisited — once a release lands, its four mapping files (architecture.md, conventions.md, stack.md, testing.md) can drift out of date with the shipped code, so future sessions act on a stale map.

## Solution

Add an automatic codebase-scan step to the release flow so that arriving at a release triggers a rescan of the repo and updates `.planning/codebase/` (the `**Mapped:**` dates and contents) without manual prompting.

## Research

<none>

## Decisions

<none>
