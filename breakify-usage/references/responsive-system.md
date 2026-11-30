# Responsive system

## Breakpoints

`BreakifyBreakpoint` has five ordered values: `sm`, `md`, `lg`, `xl`, `xxl`.
The default minimum widths are:

| Breakpoint | Minimum width |
|---|---:|
| `sm` | 640 |
| `md` | 768 |
| `lg` | 1024 |
| `xl` | 1280 |
| `xxl` | 1536 |

The threshold is inclusive: a breakpoint becomes active at its exact
configured width. Override the defaults by passing `BreakifyBreakpoints` to
`BreakifyScope`. Values must be strictly ascending (`sm < md < lg < xl < xxl`).
`BreakifyBreakpoints.defaults` exposes the default instance; `copyWith`
changes selected thresholds; `resolve(width)` returns the active breakpoint;
and `valueOf(breakpoint)` returns its configured minimum width.

```dart
const appBreakpoints = BreakifyBreakpoints(
  sm: 480,
  md: 720,
  lg: 960,
  xl: 1200,
  xxl: 1600,
);

BreakifyScope(
  breakpoints: appBreakpoints,
  child: const MyApp(),
);
```

(`MyApp` is a placeholder for your own root widget.)

## Scope and context

`BreakifyScope` resolves its width from `MediaQuery.sizeOf(context).width`.
Descendants can use the `BreakifyContext` extension:

- `context.breakpoint` — active global breakpoint.
- `context.breakifyWidth` — global width in logical pixels.
- `context.breakifyBreakpoints` — active configuration.
- `context.resolve<T>(BreakifyResolvable<T> value)` — resolves a value with
  the current breakpoint, width, and configuration.

These members require a `BreakifyScope` ancestor. A widget's available width
may be much smaller than the global width; use a local-width API when the
component belongs in a card, sidebar, or panel.

`BreakifyBuilder` is the low-level local option. Its callback receives
`(context, breakpoint, constraints)`. Its `breakpoints` parameter defaults
to `BreakifyBreakpoints.defaults`; pass the app configuration explicitly if
it should match a custom scope.

## Step values: `BreakifyValue<T>`

Use `BreakifyValue<T>` for values that change at breakpoints, such as column
counts, padding, or dimensions. `sm` is required; omitted higher breakpoints
inherit the nearest earlier value.

```dart
const columns = BreakifyValue<int>(sm: 1, md: 2, lg: 4);
final count = context.resolve(columns);
```

`T` is generic. Pass an instance wherever the API expects
`BreakifyResolvable<T>`; do not pass it to parameters that expect a plain
number or `EdgeInsetsGeometry`.

## Fluid values: `BreakifyFluidValue`

Use `BreakifyFluidValue` when a `double` should interpolate smoothly instead
of jumping at thresholds. It linearly interpolates between the defined
breakpoint values, skips omitted breakpoints, and clamps to the first/last
defined value outside that range. `sm` is required.

```dart
const gap = BreakifyFluidValue(sm: 8, md: 16, lg: 24);
final resolvedGap = context.resolve(gap);
```

It resolves to `double` only. `overrideBreakpoints` optionally supplies
different interpolation widths. `resolveRounded` is a method on
`BreakifyFluidValue`, not on `BuildContext`; use `context.resolve` for the
usual case.

`BreakifyResolvable<T>` is the common interface used by responsive values.
Its `resolve` method receives the active `BreakifyBreakpoint`, width, and
`BreakifyBreakpoints` configuration.

## Choosing global vs local

- Use the `BreakifyScope` width for app-wide decisions and reading the active
  screen breakpoint.
- Use `BreakifyBuilder` or a widget's documented local mode when a reusable
  component must react to its own constraints.
- `BreakifyResponsiveGrid` always calculates columns from local width.
- `BreakifyVisibility` defaults to global mode and can opt into local mode.
- `BreakifyDebugBanner` reports its local width, falling back to scope width
  if its local width is unbounded.

Avoid resolving a global breakpoint once and assuming it describes every
nested region.

