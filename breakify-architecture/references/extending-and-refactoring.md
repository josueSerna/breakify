# Extending and refactoring the package

Rules for adding or changing code in `lib/`. They come from the existing
structure; verify against neighboring files before applying.

## Where does new code go?

| Change | Location |
|---|---|
| New public widget | `lib/src/widgets/breakify_<name>.dart`; export in `lib/breakify.dart`; tests in `test/widgets/breakify_<name>_test.dart`; screen in `example/lib/features/` |
| Helper shared by several widgets | `lib/src/widgets/internal/` (reuse `breakifyGapChildren` before writing another gap helper) |
| New breakpoint/scope behavior | `lib/src/breakpoints/`, `lib/src/scope/` (changes affect every widget) |
| New responsive value type | `lib/src/values/`, implementing `BreakifyResolvable<T>` |
| Navbar piece | `widgets/internal/breakify_navbar_*.dart`; public data types (item, selection) next to `breakify_navbar.dart` |
| New public enum used by a widget | with the component; export from the barrel deliberately |

## Rules for new widgets

1. Immutable, `const` constructor, named params, `///` docs with defaults and
   constraints; mark experimental ones as such.
2. Decide and document global (`context.breakify*`) vs local
   (`BreakifyBuilder`/`LayoutBuilder`) width; do not mix them silently.
3. Accept `BreakifyResolvable<T>` for properties that should be responsive
   and an optional `breakpoints` override, passing the effective configuration
   (`breakpoints ?? context.breakifyBreakpoints`) to `resolve`.
4. Validate programmer errors with `assert`, like existing widgets.
5. Avoid duplicating logic: grid/height-mode work goes through
   `BreakifyEqualHeightGridLayout`; selection visuals through
   `BreakifyNavbarSelection`.
6. Non-navbar widgets import Flutter widgets; only the navbar uses
   `material_ui`. Keep that boundary.
7. Update `CHANGELOG.md`, `README.md` and `README.es.md` for public changes.

## Modifying existing widgets

- Keep defaults, parameter types, callbacks, scroll ownership and semantics
  unless the task changes them; a new parameter needs a default preserving the
  old behavior.
- Do not rename or remove exported symbols without a changelog entry
  (breaking change); the `breakify_equal_heigth_grid.dart` spelling is
  existing, do not "fix" it incidentally.
- `widgets/internal/` files may be exported (height mode, navbar types):
  check the barrel before treating them as private.

## Performance checklist

- Prefer lazy builders (`GridView.builder`, `SliverList.builder`); `equal`
  height mode is eager by design, do not extend that cost to other modes.
- Avoid allocating in `build` what can be `const`; avoid extra
  `LayoutBuilder` nesting (each is a relayout dependency).
- `BreakifyScope` rebuilds dependents only when width, breakpoint or
  configuration change; do not add finer-grained notifications without need.
- Navbar scroll handling listens to depth-zero vertical notifications and
  must not rebuild the body each scroll tick (use animations/transforms).
- Cache keys in the equal-height grid must include every input that affects
  measurement (width, columns, spacing, child identity).

## Safe refactoring

1. Run the affected tests first to get a baseline.
2. Refactor in small steps; keep behavior-preserving changes separate from
   behavior changes.
3. Re-run focused tests, then `flutter analyze` and `flutter test`
   (see [testing and validation](testing-and-validation.md)).
4. Report pre-existing analyzer issues separately; do not fix unrelated ones.

## Flutter compatibility

Constraints live in `pubspec.yaml` (Dart/Flutter, `material_ui`). Do not use
APIs newer than those constraints; check the `material_ui` version in the
pub cache before relying on `NavigationBar`/`NavigationDestination`
internals, as the navbar already works around them (see
[widget architecture](widget-architecture.md)).
