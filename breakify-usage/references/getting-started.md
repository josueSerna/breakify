# Getting started

## Check the version first

Breakify's public library is imported with:

```dart
import 'package:breakify/breakify.dart';
```

In the repository snapshot audited for this skill, `pubspec.yaml` declares
Breakify `0.4.0`, Dart `>=3.13.0`, Flutter `>=3.47.0`, and
`material_ui: ^1.11.1`. At audit time, however, `breakify.dev` and pub.dev
still advertised Breakify `0.3.0`. Check the package version actually
available to the app before copying a version constraint or using a newer API.
See [migration notes](migration.md).

Install the published package with `flutter pub add breakify`, then check
`pubspec.lock` to see which version was resolved. If working from the package
repository's 0.4.0 source, use its SDK constraints from `pubspec.yaml`.

The examples below import `material_ui`; add it as a direct dependency with
`flutter pub add material_ui` when using them. For an app that uses
`BreakifyNavbar`, use its Material widgets, theme, and localizations in the
same widget tree as the navbar. Do not mix those with Flutter Material widgets
in that tree. Breakify layouts that use only Flutter widgets do not require
the app to import Material.

## Minimal app setup

Wrap the app (or the subtree that needs responsive information) in
`BreakifyScope`. It accepts an optional `BreakifyBreakpoints` configuration;
otherwise it uses the defaults.

```dart
import 'package:breakify/breakify.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    const BreakifyScope(
      child: MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Responsive app')),
        ),
      ),
    ),
  );
}
```

The app's Flutter version and Material library determine which Material APIs
are available. See [migration notes](migration.md) before changing an
existing app's Material imports.

## Public entry point

`package:breakify/breakify.dart` exports the supported public API, including:

- `BreakifyScope`, `BreakifyContext`, `BreakifyBreakpoints`, and
  `BreakifyBreakpoint`
- `BreakifyValue` and `BreakifyFluidValue`
- `BreakifyBuilder` and `BreakifyBuilderCallback`
- `BreakifyAdaptativeLayout`, `BreakifyLayoutOrder`, and
  `BreakifyLayoutTemplate`
- `BreakifyGrid`, `BreakifyResponsiveGrid`, `BreakifyListView`,
  `BreakifyPanelLayout`, `BreakifyContainer`, and `BreakifySection`
- `BreakifyNavbar`, `BreakifyNavbarItem`, and navbar enums
- `BreakifyVisibility`, `BreakifyVisibilityMode`, `BreakifyDebugBanner`,
  `BreakifyBannerCorner`, and `BreakifyHeightMode`

Import from this public library rather than `lib/src/...`.
The local barrel does not directly export the `BreakifyResolvable` interface,
even though some public parameters use it.

