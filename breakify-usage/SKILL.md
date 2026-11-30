---
name: breakify-usage
description: Build or debug Flutter applications that consume Breakify. Use for installation, responsive values, breakpoints, layout widgets, navigation, examples, and migration between package versions.
---

# Breakify usage

Use this skill when building a Flutter application with Breakify as a
dependency. Prefer its public responsive APIs when appropriate, without
changing the package or inventing properties. This skill is only for apps
that depend on Breakify; it never covers editing the package (that is
`breakify-architecture`).

## Choose a widget first

Use a Breakify widget only when a value or arrangement must change with width;
otherwise prefer native Flutter. Start with
[Breakify vs Flutter](references/flutter-vs-breakify.md) and the decision
table in [layout widgets](references/layout-widgets.md).

## Choose references

Load only what the task needs:

- [Getting started](references/getting-started.md): install, imports, setup.
- [Responsive system](references/responsive-system.md): breakpoints,
  `BreakifyValue`, `BreakifyFluidValue`, global vs local width.
- [Layout widgets](references/layout-widgets.md): per widget what it does,
  when/when not, full example, common mistakes (adaptive layout, grids, panel,
  container, section, list).
- [Utilities](references/utilities.md): `BreakifyBuilder`,
  `BreakifyVisibility`, `BreakifyDebugBanner`, context helpers.
- [Navigation](references/navigation.md): experimental `BreakifyNavbar`.
- [Breakify vs Flutter](references/flutter-vs-breakify.md): native alternatives
  and navigation comparison.
- [Recipes](references/recipes.md): combining widgets, responsive pages.
- [Common errors](references/common-errors.md) and
  [Migration](references/migration.md).

## Rules

- Check the app's resolved dependency, SDK constraints, and version-specific
  public API before using any example or property. The local 0.4.0 snapshot
  may differ from published releases.
- Use only verified public APIs and the types each widget actually accepts.
  Distinguish scope-wide breakpoints from local constraints.
- `BreakifyNavbar` and `BreakifySection` are experimental in the local
  snapshot; disclose that their behavior may change and keep use opt-in.
- Preserve the app's intended behavior and avoid unnecessary manual layout or
  package modifications.

The public API starts at
[the Breakify library reference](https://pub.dev/documentation/breakify/latest/breakify/).
