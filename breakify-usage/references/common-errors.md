# Common errors and choices

## Missing scope

Many widgets resolve responsive values through the nearest `BreakifyScope`.
Without one, context helpers and widgets that fall back to scope configuration
assert in debug mode. Wrap the app/subtree, or use a widget's documented
`breakpoints` override only when that widget does not otherwise require scope
data. `BreakifyVisibility`, for example, still reads scope width even with an
override. `BreakifyBuilder` can be used directly with its own configuration.

## Confusing global and local width

`context.breakpoint` is resolved from the width exposed by `BreakifyScope`.
Inside a sidebar or constrained panel that may differ from local available
width. Choose `BreakifyResponsiveGrid`, `BreakifyBuilder`, or the local mode
of `BreakifyVisibility` for parent-relative behavior.

## Wrong responsive value type

- `BreakifyValue<T>` requires `sm`; omitted later breakpoints inherit.
- `BreakifyFluidValue` only resolves `double`.
- Widget arguments differ: for example `BreakifyGrid.columns` expects
  `BreakifyResolvable<int>`, while `BreakifyResponsiveGrid.spacing` is a
  plain `double`.
- Do not pass a responsive value to a plain-number parameter or assume every
  widget supports responsive values for every property.

## Grid height and scrolling issues

- `heightMode` ignores `childAspectRatio`; do not expect both to control
  height at once.
- Content-driven modes need intrinsic-measurable children; `LayoutBuilder`
  is unsupported. `Spacer`/`Expanded` do not work in `natural`.
- Grid height modes are vertical-only.
- Scrollables need bounded constraints in their scroll direction. When nesting
  a `BreakifyListView` or grid inside another scrollable, set `shrinkWrap`
  and suitable physics deliberately; do not leave competing scrollables
  unbounded.

## `BreakifyLayoutTemplate.custom` errors

Its indices are positions in the original `children` list. Use each index
exactly once, keep both `left` and `right` non-empty, and ensure the indices
are in range. Group heights are not automatically matched.

## Navbar confusion

- Do not manually intercept Android back for an open navbar menu; the current
  navbar closes the menu first. The route pops normally when it is closed.
- The navbar's own logo does not supply a back button. A custom `IconButton`
  that calls `Navigator.maybePop` is a separate navigation control.
- `static` requires body content to account for the navbar's occupied edge;
  vertical scrollables do not automatically apply side padding.
  `hideOnScroll` and `static` only observe vertical top-level body scrolling.
- For the 0.4.0 snapshot, use `material_ui` consistently in the Material
  widget tree containing the navbar.

## Experimental and obsolete API

- `BreakifySection` and `BreakifyNavbar` remain experimental. Do not describe
  them as stable APIs; their behavior and APIs may change.
- `equalHeight` is removed. Use `heightMode` on grid widgets; see
  [migration](migration.md).

