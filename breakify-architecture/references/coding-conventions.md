# Developing Breakify

These are patterns observed in the local source and tests, not promises about
every historical version. Read the affected implementation and neighboring
tests before adding an API or changing behavior.

## Implementation patterns

- Public widgets are generally immutable `StatelessWidget`s with named
  constructor parameters and `const` constructors where possible. Stateful
  behavior is used where needed, such as navbar animation and menu state.
- Keep public models and enums with the existing component organization.
  Add an export to `lib/breakify.dart` only when a new declaration must be
  public; `widgets/internal/` is not automatically private if exported.
- Use `///` Dart documentation for public classes, parameters, defaults,
  constraints and non-obvious behavior. Existing experimental widgets are
  documented as such; do not imply API stability.
- Reuse `BreakifyBuilder`, the existing responsive resolution interface and
  `breakifyGapChildren` where they match the component's needs. Preserve each
  widget's choice of global versus local width; see
  [responsive internals](responsive-system-internals.md).
- Existing constructors use assertions for applicable programmer-facing
  constraints, for example positive panel flex values and grid dimensions.
  Follow the affected component's existing validation and error behavior.
- Non-navbar layout components typically import Flutter widgets. The navbar
  uses `package:material_ui/material_ui.dart`; retain that separation when
  modifying it.
- Keep preexisting defaults, parameter types, callbacks, scroll ownership and
  semantics unless the change explicitly requires otherwise.

See [testing and validation](testing-and-validation.md) for the change
workflow and verification commands.
