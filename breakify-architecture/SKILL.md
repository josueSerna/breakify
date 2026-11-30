---
name: breakify-architecture
description: Develop, maintain, review, or debug the Breakify Flutter package itself. Use for internal widget architecture, responsive resolution, rendering, repository conventions, and package tests.
---

# Breakify architecture

Use this skill for changes inside the Breakify package repository. Inspect the
affected source and tests before editing, preserve existing behavior and
defaults unless the task requires a change, and avoid unrelated refactors.
This skill never explains how to use Breakify in an app (that is
`breakify-usage`).

## Choose references

Load only the references needed for the task:

- [Project structure](references/project-structure.md): locate the package,
  public exports, examples, tests, and important implementation files.
- [Coding conventions](references/coding-conventions.md): follow existing
  widget, API, documentation, and validation patterns.
- [Responsive internals](references/responsive-system-internals.md): trace
  breakpoints, scope, local constraints, and responsive value resolution.
- [Widget architecture](references/widget-architecture.md): identify
  component responsibilities, including the experimental navbar.
- [Rendering and layout](references/rendering-and-layout.md): investigate
  grid measurement, scrolling, caching, and layout constraints.
- [Extending and refactoring](references/extending-and-refactoring.md): where
  new code goes, rules for new/modified widgets, performance, safe refactors.
- [Testing and validation](references/testing-and-validation.md): select
  focused tests and commands for package changes.

## Rules

- Check the checkout's `pubspec.yaml`, changelog, exports, implementation,
  and relevant tests; the local development version may differ from releases.
- Do not infer a public API from a source filename or from another widget.
  Keep experimental widgets explicitly marked as experimental.
- Reuse existing helpers and responsibility boundaries; preserve responsive
  width semantics, scroll ownership, callbacks, and layout constraints.
- Update directly related tests and documentation when behavior changes.
