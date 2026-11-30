# Layout widgets: when to use each one

All widgets come from `package:breakify/breakify.dart` and need a
`BreakifyScope` ancestor (unless the widget's `breakpoints` parameter is
given; see [common errors](common-errors.md)). Examples assume:

```dart
import 'package:breakify/breakify.dart';
import 'package:material_ui/material_ui.dart'; // or flutter/material.dart in non-navbar apps
```

## Quick decision table

| Need | Use | Prefer plain Flutter when |
|---|---|---|
| Same group stacks on mobile, sits in a row on desktop | `BreakifyAdaptativeLayout` | The layout never changes: `Row`/`Column` |
| Column count decided per breakpoint | `BreakifyGrid` | One fixed count: `GridView.count` |
| Column count emerges from available width | `BreakifyResponsiveGrid` | Fixed item extent only: `GridView.extent` |
| Main content + secondary panels (dashboard) | `BreakifyPanelLayout` | Two static columns: `Row` + `Expanded` |
| Center content and cap its width | `BreakifyContainer` | Only a fixed cap: `ConstrainedBox` + `Center` |
| Full-width page band with min height (experimental) | `BreakifySection` | A simple padded `Container` |
| Scrolling list with responsive gap | `BreakifyListView` | Constant gap: `ListView.separated` / `ListView` |
| Show/hide by breakpoint | `BreakifyVisibility` (see [utilities](utilities.md)) | State/space must be kept: `Visibility` |
| Anything custom per breakpoint | `BreakifyBuilder` (see [utilities](utilities.md)) | Only screen-size info: `MediaQuery` |

Rule of thumb: use a Breakify widget only when a value or arrangement has to
change with width. If it does not, the Flutter widget is simpler.

## `BreakifyAdaptativeLayout`

**¿Qué hace?** Lays children in a `Column` below `breakpoint` and in a `Row`
from it onward, using the width available to the widget. `spacing` is
required (a `BreakifyResolvable<double>`, e.g. `BreakifyFluidValue`).
Options: `mainAxisAlignment`, `crossAxisAlignment`, `distributeEvenly`
(horizontal children `Expanded` instead of `Flexible`), `stretchChildren`
(vertical only), `order` (`BreakifyLayoutOrder(layoutBelow:, layoutAbove:)`),
`breakpoints`.

**¿Cuándo utilizarlo?** A small known group (2–5 blocks: image + text,
form + summary, KPI cards) that must change orientation.

**¿Cuándo no utilizarlo?** Long or lazy collections (use
`BreakifyListView`/grids); layouts that never change (`Row`/`Column`);
main + sidebar semantics (`BreakifyPanelLayout`).

**Ejemplo práctico:**

```dart
class FeatureRow extends StatelessWidget {
  const FeatureRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BreakifyAdaptativeLayout(
      breakpoint: BreakifyBreakpoint.lg,
      spacing: const BreakifyFluidValue(sm: 12, lg: 24),
      distributeEvenly: true,
      // Above lg: first two children left, third on the right.
      order: const BreakifyLayoutOrder(
        layoutBelow: BreakifyLayoutTemplate.inColumn,
        layoutAbove: BreakifyLayoutTemplate.custom(left: [0, 1], right: [2]),
      ),
      children: const [
        ColoredBox(color: Colors.teal, child: SizedBox(height: 100)),
        ColoredBox(color: Colors.indigo, child: SizedBox(height: 180)),
        ColoredBox(color: Colors.orange, child: SizedBox(height: 140)),
      ],
    );
  }
}
```

Templates: `inRow`, `inColumn`, `twoRows`, `twoColumns`, `custom(left:, right:)`.
Two-group templates split in order (first group gets `ceil(n / 2)`).

**Errores comunes:**

- `custom` indices must be positions in the original `children`, each used
  exactly once, both sides non-empty (debug assertion otherwise).
- `stretchChildren` has no effect in the horizontal arrangement.
- Groups are not height-equalized automatically.
- Do not use it for dozens of children: nothing is virtualized.

## `BreakifyGrid`

**¿Qué hace?** A `GridView` whose `columns` (required,
`BreakifyResolvable<int>`) change by breakpoint, resolved from the widget's
local width. Also: `spacing`/`crossAxisSpacing`/`mainAxisSpacing` and
`childAspectRatio` (responsive), `padding`, scroll options, `heightMode`,
`breakpoints`.

**¿Cuándo utilizarlo?** The design says "1 column on phones, 2 on tablets,
4 on desktop", or you need explicit control over each step.

**¿Cuándo no utilizarlo?** Items should just be at least N pixels wide
(`BreakifyResponsiveGrid`); one fixed column count (`GridView.count`).

**Ejemplo práctico:**

```dart
class CardGrid extends StatelessWidget {
  const CardGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BreakifyGrid(
      columns: const BreakifyValue<int>(sm: 1, md: 2, lg: 4),
      spacing: const BreakifyFluidValue(sm: 8, lg: 20),
      heightMode: BreakifyHeightMode.equalInRow,
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < 12; i++)
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('Card $i'))),
      ],
    );
  }
}
```

`heightMode`: `null` uses `childAspectRatio`; `equal` (tallest in whole
grid, eager, costly for big lists); `equalInRow` (per row, lazy);
`natural` (own height, top-aligned). With a height mode, `childAspectRatio`
is ignored, children must be intrinsically measurable (no `LayoutBuilder`),
and only `Axis.vertical` is supported. `Spacer`/`Expanded` work in `equal`
and `equalInRow`, not `natural`. For horizontal scrolling `columns` means rows.

**Errores comunes:**

- Passing a plain `int` to `columns`: wrap it, `BreakifyValue<int>(sm: 2)`.
- Expecting both `heightMode` and `childAspectRatio` to apply.
- Using `equalHeight` (removed; see [migration](migration.md)).
- Nesting inside another vertical scrollable without deliberate
  `shrinkWrap`/`physics` (unbounded height is auto-handled with
  non-scrolling physics, but verify the result).

## `BreakifyResponsiveGrid`

**¿Qué hace?** Computes columns from the **local** width: how many items of
at least `minItemWidth` (default 240) fit with `spacing` (default 16, plain
`double`), capped by `maxColumns`, minimum one. Also `padding`,
`childAspectRatio` (plain double, default 1), `heightMode`, scroll options.

**¿Cuándo utilizarlo?** Product/photo/card catalogs where item width matters
more than a fixed number of columns, including inside resizable panels.

**¿Cuándo no utilizarlo?** You need an exact count per breakpoint
(`BreakifyGrid`); `spacing` and `childAspectRatio` cannot be responsive here.

**Ejemplo práctico:**

```dart
class ProductCatalog extends StatelessWidget {
  const ProductCatalog({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Products'),
        const SizedBox(height: 16),
        BreakifyResponsiveGrid(
          minItemWidth: 200,
          maxColumns: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 1; i <= 8; i++)
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('Product $i'))),
          ],
        ),
      ],
    );
  }
}
```

**Errores comunes:** passing `BreakifyValue` to `spacing`/`childAspectRatio`
(plain doubles); a `minItemWidth` larger than the container (still one
column); forgetting `heightMode` makes `childAspectRatio` fix the height and
clip taller content.

## `BreakifyPanelLayout`

**¿Qué hace?** Below `breakpoint` stacks `mainPanel` and `secondaryPanels`
vertically; from it, main panel beside a secondary area. Required:
`mainPanel`, `secondaryPanels`, `breakpoint`, `spacing`. Options:
`mainFlex` (2), `secondaryFlex` (1), `secondaryDirection`
(`Axis.vertical` default), `reverse` (secondary on the left, horizontal mode
only), `crossAxisAlignment` (`stretch`), `breakpoints`.

**¿Cuándo utilizarlo?** Dashboards, detail page + side cards, editor + inspector.

**¿Cuándo no utilizarlo?** Arbitrary grouping of children (use
`BreakifyAdaptativeLayout.order`); symmetric content (grids).

**Ejemplo práctico:**

```dart
class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return BreakifyPanelLayout(
      breakpoint: BreakifyBreakpoint.lg,
      spacing: const BreakifyFluidValue(sm: 12, lg: 24),
      mainPanel: const Card(child: SizedBox(height: 300, child: Text('Chart'))),
      secondaryPanels: const [
        Card(child: SizedBox(height: 100, child: Text('Summary'))),
        Card(child: SizedBox(height: 100, child: Text('Actions'))),
      ],
    );
  }
}
```

**Errores comunes:** `mainFlex`/`secondaryFlex` must be positive; with an
empty `secondaryPanels` or unbounded width it does not build the split;
`reverse` and `secondaryDirection` do nothing in the vertical layout.

## `BreakifyContainer`

**¿Qué hace?** Centers its child and limits its maximum width. `maxWidth`
defaults to a 1200 `BreakifyValue<double>`; `padding` is a responsive
`EdgeInsetsGeometry`; `margin` is plain; `alignment` defaults to
`Alignment.topCenter`.

**¿Cuándo utilizarlo?** Readable content column on wide screens, with
padding that grows with width.

**¿Cuándo no utilizarlo?** Painting a background/border (it only constrains):
wrap in `Container`/`DecoratedBox`. A fixed cap needs no Breakify.

**Ejemplo práctico:**

```dart
const BreakifyContainer(
  maxWidth: BreakifyValue<double>(sm: 600, lg: 960),
  padding: BreakifyValue<EdgeInsetsGeometry>(
    sm: EdgeInsets.all(16),
    lg: EdgeInsets.symmetric(horizontal: 48, vertical: 24),
  ),
  child: Text('Readable content'),
)
```

**Errores comunes:** expecting a background from it (it only constrains); it caps width, so
it has no visible effect when the parent is already narrower than `maxWidth`.

## `BreakifySection` (experimental)

**¿Qué hace?** Full-width band for landing/web pages: optional
`backgroundColor`, `alignment` (center), responsive `padding` and
`minHeight`, `fullViewport` (false), `childScale` (1, must be > 0). It grows
with content; padding counts inside the minimum height. Does not scroll.

**¿Cuándo utilizarlo?** Stacked page sections (hero, features, footer) inside
a scrollable.

**¿Cuándo no utilizarlo?** Cards or generic padding; apps that need a stable
API (disclose that it is experimental).

**Ejemplo práctico:**

```dart
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        children: [
          BreakifySection(
            backgroundColor: Colors.indigo,
            fullViewport: true,
            padding: BreakifyValue<EdgeInsetsGeometry>(
              sm: EdgeInsets.all(16),
              lg: EdgeInsets.symmetric(horizontal: 64, vertical: 32),
            ),
            child: BreakifyContainer(child: Text('Hero')),
          ),
          BreakifySection(minHeight: BreakifyValue<double>(sm: 200), child: Text('Features')),
        ],
      ),
    );
  }
}
```

**Errores comunes:** `fullViewport: true` forces a minimum height equal to the viewport height
(`MediaQuery`), so in a `Column` with bounded height (e.g. under an `AppBar`
in a `Scaffold`) it overflows; place sections in a scrollable. Overflow from
`childScale` is not clipped.

## `BreakifyListView`

**¿Qué hace?** Lazy `ListView.separated`; `spacing` (responsive double) or a
`separator` widget (replaces the gap). Required: `itemCount`,
`itemBuilder`. Standard scroll options and `breakpoints`.

**¿Cuándo utilizarlo?** Long scrolling lists whose gap/padding should change by
breakpoint.

**¿Cuándo no utilizarlo?** Constant gap (`ListView.separated`); few
non-scrolling children (`Column`).

**Ejemplo práctico:**

```dart
BreakifyListView(
  itemCount: 20,
  spacing: const BreakifyFluidValue(sm: 8, lg: 20),
  padding: const EdgeInsets.all(16),
  itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
)
```

**Errores comunes:** nesting in another scrollable without `shrinkWrap` and
physics; providing both `spacing` and `separator` (separator wins).
