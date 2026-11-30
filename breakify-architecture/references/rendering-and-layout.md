# Rendering and layout internals

Inspect the source and associated tests before altering layout or scroll
behavior. This reference describes the local 0.4.0 development snapshot.

## Normal and content-height grids

`BreakifyGrid` resolves responsive columns and spacing using local constraints
and a breakpoint configuration, then uses `GridView.builder` when
`heightMode` is null. For horizontal scrolling it inverts the resolved aspect
ratio. `BreakifyResponsiveGrid` computes columns from finite local width,
resolved horizontal padding, `minItemWidth`, spacing and `maxColumns`; an
unbounded width receives a finite fallback. Both route content-height modes
through `BreakifyEqualHeightGridLayout`.

The shared implementation lives in
`lib/src/widgets/internal/breakify_equal_heigth_grid.dart`:

- `equalInRow` and `natural` build rows lazily with `SliverList.builder`.
- `equal` uses a fixed-extent sliver that measures rows one at a time,
  discards them, and caches the maximum row extent. Cache inputs include
  cross-axis width, columns, spacing and child widget identity. Its row
  padding includes `mainSpacing` after the last row as well.
- A `MultiChildRenderObjectWidget` and custom `RenderBox` place equal-width
  children. Equal-height modes use max intrinsic heights and tight child
  heights; `natural` lays out children with unbounded height and uses the
  tallest actual child for each row.
- Intrinsic measurement excludes widgets such as `LayoutBuilder`; `Expanded`
  and `Spacer` need a bounded height and are not supported in `natural`.
  Content-height mode in `BreakifyGrid` is vertical-only.

Avoid changing layout caching, row creation, padding or intrinsic constraints
without testing empty/incomplete rows, size changes, child changes, lazy
scrolling and supported flex children.

## Scrolling and constraints

`BreakifyGrid` and `BreakifyListView` detect an unbounded main scroll axis,
enable `shrinkWrap`, and default to `NeverScrollableScrollPhysics` in that
case unless physics were supplied. `BreakifyResponsiveGrid` does the
equivalent for unbounded height and wraps the grid in a finite-width box when
needed. These details matter for nested scrollables.

`BreakifyAdaptativeLayout` uses `IntrinsicHeight` when a stretched row has
unbounded height. `BreakifyPanelLayout` only builds its horizontal split with
finite width and at least one secondary panel. Preserve these constraints and
test both bounded and unbounded cases when changing composition.
