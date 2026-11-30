# Utilities: builder, visibility, debug banner, values

Examples assume `import 'package:breakify/breakify.dart';` and a Material
import. Value types are explained in [responsive system](responsive-system.md).

## `BreakifyBuilder`

**¿Qué hace?** Rebuilds with `(context, breakpoint, constraints)` resolved
from the **local** `constraints.maxWidth`. `breakpoints` defaults to
`BreakifyBreakpoints.defaults` (it does not inherit a custom scope; pass it).

**¿Cuándo utilizarlo?** A reusable component (card, tile, sidebar widget)
needs a different structure depending on its own width, and no built-in
widget expresses it.

**¿Cuándo no utilizarlo?** A value just changes (use `BreakifyValue`);
simple show/hide (`BreakifyVisibility`); the whole app layout depends on
screen width (`context.breakpoint` or `MediaQuery`).

**Ejemplo práctico:**

```dart
class ControlsPanel extends StatelessWidget {
  const ControlsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BreakifyBuilder(
      breakpoints: context.breakifyBreakpoints, // match the app's scope
      builder: (context, breakpoint, constraints) {
        return breakpoint.index >= BreakifyBreakpoint.lg.index
            ? const Row(children: [Text('Full controls')])
            : const Column(children: [Text('Compact controls')]);
      },
    );
  }
}
```

**Errores comunes:** forgetting that a custom `BreakifyScope` is not
inherited (pass `breakpoints`); using it where `BreakifyAdaptativeLayout` would do.

## `BreakifyVisibility`

**¿Qué hace?** Builds the child only inside a breakpoint range, otherwise a
`replacement` or an empty `SizedBox`. Hidden children are not built, keep no
state and reserve no space. `minBreakpoint`/`maxBreakpoint` are inclusive;
`BreakifyVisibility.only(visibleIn: {...})` allows non-contiguous sets (then
min/max are ignored). `mode`: `BreakifyVisibilityMode.global` (default,
scope width) or `local` (own width, falls back to scope if unbounded).

**¿Cuándo utilizarlo?** Show a sidebar only from `lg`, a "desktop" banner,
or swap an element for a compact replacement.

**¿Cuándo no utilizarlo?** Keeping state or reserving space while hidden
(Flutter `Visibility`/`Offstage`); toggling by app state (`if`).

**Ejemplo práctico:**

```dart
BreakifyVisibility(
  minBreakpoint: BreakifyBreakpoint.lg,
  replacement: const Text('Open the menu to see filters'),
  child: const SizedBox(width: 240, child: Text('Filters')),
)
```

**Errores comunes:** assuming it always reads local width (default is
global); omitting `BreakifyScope` (it reads scope width even with a custom
`breakpoints`).

## `BreakifyDebugBanner`

**¿Qué hace?** Overlays the active breakpoint and width on `child`
(`enabled` true, `corner` `topRight`; corners `topLeft`, `topRight`,
`bottomLeft`, `bottomRight`). Ignores pointer input.

**¿Cuándo utilizarlo?** While tuning breakpoints.

**¿Cuándo no utilizarlo?** In production: disable it.

**Ejemplo práctico:**

```dart
import 'package:flutter/foundation.dart' show kDebugMode;

BreakifyDebugBanner(
  enabled: kDebugMode,
  corner: BreakifyBannerCorner.bottomRight,
  child: const MyHomePage(), // your own widget (placeholder)
)
```

**Errores comunes:** shipping it enabled; reading it as the global width when
it sits in a narrow region (it reports local width).

## Context helpers

`context.breakpoint`, `context.breakifyWidth`, `context.breakifyBreakpoints`
and `context.resolve(value)` read the nearest `BreakifyScope` (global width).
Use them for app-level decisions; call them from a context below the scope.
