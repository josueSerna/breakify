# Widget architecture

This map describes the local source, not a generic framework architecture.
Refer to [rendering and layout](rendering-and-layout.md) before changing grid
measurement, scroll behavior or constraints.

## Stateless layout composition

`BreakifyAdaptativeLayout` and `BreakifyPanelLayout` resolve configuration
and spacing through `BreakifyBuilder`, then compose `Row` and `Column` with
the shared `breakifyGapChildren` helper. `BreakifyLayoutOrder` chooses
`BreakifyLayoutTemplate`s above and below a breakpoint; template groups refer
to original child indices. Custom index validation is assertion-driven.

`BreakifyContainer` resolves max width and padding, then composes
`ConstrainedBox`, `Padding` and `Align`. `BreakifySection` is experimental
and composes its minimum height, optional background and scaling. Visibility
and debug banner are independent utilities with their own local/global rules.

`BreakifyGrid`, `BreakifyResponsiveGrid` and `BreakifyListView` use Flutter
scrollables and pass through their supported scroll options. Their grid
branches share a content-height implementation when `heightMode` is set.
Inspect the individual constructor rather than assuming options are shared.

## Experimental navbar

`BreakifyNavbar` owns menu animation and open state and wraps `body` in a
`Stack`. Its default resolves to bottom at `sm` and left from `md`. It
resolves responsive position from the scope, selects a top
mobile menu or a side rail, and places the body and bar on the appropriate
edge. `PopScope` closes an open mobile menu before a route is popped.

The responsibilities are split across:

- `breakify_navbar_item.dart`: label, optional icons, callback, enabled and
  selected state; application code controls selection. A navbar-level
  `selectedIndex` takes precedence over item flags.
- `breakify_navbar_selection.dart`: public `BreakifyNavbarSelection` and
  `BreakifyNavbarSelectionType`. It is the single source of the selected
  decoration and foreground color, shared by the bar, rail, desktop items and
  menu; `BoxDecoration`s keep the same shape when unselected so selection
  animates without shifting layout.
- `internal/breakify_navbar_bar.dart`: horizontal buttons, Material bottom
  navigation and scrollable side destinations, plus top mobile trigger. The
  bottom `NavigationBar` disables Material's indicator and overlays, draws its
  own `AnimatedContainer` selection background around each destination, and
  wraps destinations in `DefaultTextStyle` with centered `textAlign` because
  `NavigationDestination` labels do not set one. `bottomHeight` only computes
  the bar height; each destination centers its own icon and label.
- `internal/breakify_navbar_menu.dart`: shared menu items, dropdown, drawer
  and dismissal interactions.
- `internal/breakify_navbar_scroll_driver.dart`: body notification filtering,
  scroll accumulation, animation and translation.
- `internal/breakify_navbar_types.dart`: public position, menu, scroll and
  drawer-side enums exported by the package barrel.

The scroll driver observes depth-zero vertical body notifications and does
not own a scroll controller. Menu-open locking and animation cleanup are
part of its lifecycle. Test back navigation, changes of position/breakpoint,
selection, disabled destinations, body layout and both axes of item scrolling
when modifying these paths. The widget and its behavior remain experimental.
