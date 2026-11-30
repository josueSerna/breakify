# Project structure

This describes the local repository snapshot, not every published release.
Check the target checkout's `pubspec.yaml`, public exports and changelog
before making changes. Read `CHANGELOG.md` for version differences.

## Package and supporting directories

| Path from repository root | Responsibility |
|---|---|
| `pubspec.yaml` | Package version, Dart/Flutter constraints, dependencies and Flutter metadata. |
| `lib/breakify.dart` | Public export barrel. Exported `internal` files are public despite their path. |
| `lib/src/breakpoints/` | Ordered breakpoint enum, width thresholds and lookup. |
| `lib/src/scope/` | Scope, inherited breakpoint state and context extension. |
| `lib/src/values/` | Resolvable interface and discrete/fluid implementations. |
| `lib/src/builders/` | Local-constraint `BreakifyBuilder`. |
| `lib/src/widgets/` | Widget implementations and associated public layout/navigation data types. |
| `lib/src/widgets/internal/` | Shared gaps, grid rendering and navbar pieces; height and navbar enums are exported through the barrel. |
| `test/` | Breakpoint, scope, value, builder and widget tests grouped by component. |
| `example/` | Flutter demo app; `example/pubspec.yaml` depends on the package by `path: ../`. |
| `README.md`, `README.es.md`, `CHANGELOG.md` | User-facing documentation, translations and release history. |
| `analysis_options.yaml` | Uses `flutter_lints` and excludes `build/**`. |

Within `example/lib/`, `main.dart` configures the app, `features/` contains
component screens and supporting widgets, and `presentation/` contains the
home screen and reusable presentation widgets. Platform directories belong
to the demo application, not the package API.

## Important implementation files

- `breakify_breakpoints.dart`, `breakify_scope.dart`, `breakify_builder.dart`,
  `breakify_resolvable.dart`, `breakify_value.dart`, and
  `breakify_fluid_value.dart` implement the responsive pipeline; see
  [internals](responsive-system-internals.md).
- `breakify_adaptative_layout.dart`, `breakify_layout_order.dart`,
  `breakify_layout_template.dart`, `breakify_panel_layout.dart`,
  `breakify_container.dart`, `breakify_section.dart`,
  `breakify_grid.dart`, `breakify_responsive_grid.dart`, and
  `breakify_list_view.dart` compose layout and scrolling widgets.
- `breakify_visibility.dart` and `breakify_debug_banner.dart` implement
  visibility and development feedback.
- `breakify_navbar.dart`, `breakify_navbar_item.dart` and
  `breakify_navbar_selection.dart` define the navbar entry point, item model
  and selected-item style (`BreakifyNavbarSelection`). Its bar, menus, scroll driver and exported
  enums are in `widgets/internal/`.
- `breakify_equal_heigth_grid.dart` (the spelling in the repository) contains
  the shared content-height grid implementation; `breakify_height_mode.dart`
  contains its exported enum. See [rendering](rendering-and-layout.md).

Public API consumers should import `package:breakify/breakify.dart`. Not
every declaration in `lib/src` is exported: inspect the barrel rather than
assuming visibility from a file's name or a type used in a signature.
