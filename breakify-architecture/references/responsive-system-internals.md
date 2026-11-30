# Responsive system internals

This describes the local source implementation only.

## Breakpoint pipeline

- `BreakifyBreakpoints` stores ordered `sm`, `md`, `lg`, `xl`, `xxl` minimums.
  Its constructor asserts ascending values. `resolve(width)` walks thresholds
  in order, chooses the highest threshold `<= width`, and defaults to `sm`
  even below its minimum. `valueOf` maps the enum back to its width.
- `BreakifyScope` reads `MediaQuery.sizeOf(context).width`, resolves the
  breakpoint, and creates `BreakifyInheritedScope` with width, breakpoint and
  configuration. `updateShouldNotify` compares all three.
- `BreakifyContext` reads the nearest inherited scope, asserting when absent.
  `context.resolve` passes its global breakpoint, width and configuration to
  a `BreakifyResolvable<T>`.
- `BreakifyBuilder` wraps `LayoutBuilder` and resolves the breakpoint from
  `constraints.maxWidth`. It defaults to `BreakifyBreakpoints.defaults`,
  rather than silently inheriting a scope. Components such as
  `BreakifyGrid` and `BreakifyAdaptativeLayout` explicitly pass either their
  optional `breakpoints` override or `context.breakifyBreakpoints`.

## Value resolution

`BreakifyResolvable<T>.resolve` receives a breakpoint, width and breakpoint
configuration. `BreakifyValue<T>` requires `sm` and falls back to the nearest
earlier non-null value for later breakpoints; it ignores width and thresholds.
`BreakifyFluidValue` resolves a `double` from width, linearly interpolating
between defined threshold/value pairs, skipping omitted pairs and clamping
outside the range. Its `overrideBreakpoints` takes precedence for
interpolation. `BreakifyNavbarPosition` also implements the interface and
resolves a fixed enum value to itself.

The interface is an implementation type used in public constructor
signatures. The local barrel exports the value classes but does not directly
export `breakify_resolvable.dart`; do not assume applications can name the
interface from the public import alone.

## Global versus local

`BreakifyVisibility` defaults to scope width, or uses finite local width in
local mode with a scope-width fallback. It still reads scope width even with a
custom configuration. `BreakifyDebugBanner` uses finite local constraints and
falls back to scope width for unbounded constraints. `BreakifyResponsiveGrid`
calculates columns directly from local width rather than resolving a named
breakpoint.

When modifying resolution, test exact thresholds, below the first threshold,
custom configurations, missing values, local versus global width, unbounded
constraints and rebuilds where relevant. Do not silently substitute scope
width for a component that currently resolves local constraints.
