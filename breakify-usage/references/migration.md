# Version and migration notes

## Verified snapshot and documentation discrepancy

This skill was prepared against the repository's `0.4.0` source and
`CHANGELOG.md`. That snapshot requires Dart `>=3.13.0`, Flutter `>=3.47.0`,
and depends on `material_ui: ^1.11.1`.

During the documentation audit, `breakify.dev`, the pub.dev package page, and
the published API reference still identified the package as `0.3.0`. In
particular, hosted pages describe desktop overflow and Android back behavior
that 0.4.0 has since changed. `BreakifyNavbar` remains experimental.
Check the app's resolved dependency and version-specific API before applying
the 0.4.0 guidance to an older release.

The hosted [migration guide](https://breakify.dev/resources/migration-guide/)
covers `equalHeight` to `heightMode` and identifies 0.3.0 requirements; it
does not cover the repository's 0.4.0 changes. The hosted
[changelog](https://breakify.dev/resources/changelog/) and
[API reference](https://breakify.dev/resources/api-reference/) are also for
0.3.0. The repository's `CHANGELOG.md` is the source for the local 0.4.0
release history; do not infer missing hosted migration instructions.

## 0.3.0 to repository 0.4.0

### Material UI migration

Breakify 0.4.0 migrated `BreakifyNavbar` to `material_ui` and raised the
minimum Dart/Flutter versions. In an app tree using the navbar, use Material
widgets, themes, and localizations from the same package rather than mixing
the two Material libraries:

```dart
// Replace the Flutter Material import when using BreakifyNavbar:
import 'package:material_ui/material_ui.dart';
```

Apps importing `material_ui` should declare it as a direct dependency.

### Navbar changes

In 0.4.0, `BreakifyNavbar` remains experimental and its API and behavior may
change. Its default position is now bottom at `sm` and left from `md`; set
`position: BreakifyNavbarPosition.top` to retain the former default.
`BreakifyNavbarItem.selected` was added (defaults to `false`) to
identify the current destination. Positions can be fixed or responsive:
side positions use a mobile menu at `sm`, a compact rail at `md`, and an
extended rail from `lg`; bottom navigation hides the logo. Desktop items
scroll horizontally when they do not fit; mobile dropdown items scroll
vertically when they exceed available height. Android system back closes an
open menu before normal route navigation. There is no fixed item-count limit.

## Migration to 0.3.0: grid `equalHeight`

The `equalHeight` boolean was removed from `BreakifyGrid` and
`BreakifyResponsiveGrid`. Use `heightMode`:

Obsolete API (does not compile in 0.3.0+); `cards` is a placeholder list
of widgets:

```dart
// Old (obsolete)
BreakifyGrid(
  columns: const BreakifyValue(sm: 1, md: 2, lg: 3),
  equalHeight: true,
  children: cards,
);

// Equivalent row-by-row sizing
BreakifyGrid(
  columns: const BreakifyValue(sm: 1, md: 2, lg: 3),
  heightMode: BreakifyHeightMode.equalInRow,
  children: cards,
);
```

`equalHeight: false` maps to the default `heightMode: null`; omit the
property. Choose among `BreakifyHeightMode.equal`, `equalInRow`, and
`natural` according to the required sizing, intrinsic measurement support,
and list size. `childAspectRatio` is ignored whenever `heightMode` is set.

## Source links

- [Repository changelog](https://github.com/josueSerna/breakify/blob/main/CHANGELOG.md)
- [Breakify documentation website](https://breakify.dev/)
- [Hosted migration guide](https://breakify.dev/resources/migration-guide/)
- [Hosted API reference](https://breakify.dev/resources/api-reference/)
- [pub.dev package and releases](https://pub.dev/packages/breakify)
- [pub.dev API reference](https://pub.dev/documentation/breakify/latest/breakify/)

