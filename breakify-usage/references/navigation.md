# Navigation with `BreakifyNavbar`

`BreakifyNavbar` remains experimental in the repository's 0.4.0 snapshot.
Its API and behavior may change; disclose this when suggesting it and keep
its use opt-in. Some hosted documentation describes pre-0.4 behavior; see
[version caveats](migration.md) and prefer the API for the installed version.

## Requirements and behavior

The navbar needs `BreakifyScope` and a Material ancestor. For the 0.4.0
package, apps using it should use Material widgets, themes, and localizations
from `package:material_ui/material_ui.dart`. Avoid mixing Material widgets
from `package:flutter/material.dart` with `material_ui` in the same widget
tree.

`BreakifyNavbar` wraps the page content in `body`. By default its position is
bottom at `sm` and left from `md`, with a compact rail at `md` and an
extended rail from `lg`. Set `position: BreakifyNavbarPosition.top` to retain
the former default. For `top`, the `breakpoint` property
(default `BreakifyBreakpoint.md`) controls the switch between inline items and
a mobile menu. Bottom navigation always displays its items directly. Side
positions use the top mobile menu at `sm`, a compact rail with labels under
icons at `md`, and an extended rail with labels beside icons at `lg` and above.
These modes use the breakpoint widths configured in `BreakifyScope`, not the
navbar's `breakpoint` property. The mobile menu uses `menuType` and
`drawerSide` for both top and side positions. `drawerWidth` controls the
expanded rail width; compact rails use 160 logical pixels.

Use the enum for a fixed position, or a `BreakifyValue` to choose a position
at each breakpoint:

```dart
BreakifyNavbar(
  position: const BreakifyValue<BreakifyNavbarPosition>(
    sm: BreakifyNavbarPosition.bottom,
    md: BreakifyNavbarPosition.left,
    lg: BreakifyNavbarPosition.top,
  ),
  items: [
    BreakifyNavbarItem(label: 'Home', icon: Icons.home, onTap: () {}),
    BreakifyNavbarItem(label: 'Settings', icon: Icons.settings, onTap: () {}),
  ],
  body: ListView(children: const [Text('Page content')]),
)
```

`BreakifyValue` inherits the last defined value at higher breakpoints. In this
example, `sm` uses the bottom bar, `md` uses the left rail, and `lg` and above
use the top bar.

## Items

`BreakifyNavbarItem` requires `label` and `onTap`; `icon` is optional,
`enabled` defaults to `true`, and `selected` defaults to `false`.

- Set `selected: true` for the current page. It is highlighted in horizontal
  and vertical bars, as well as in the top mobile menu.
- Bottom and side navigation highlight the selected icon and label together.
  The Material bottom bar draws one rounded background around both; its own
  indicator pill and icon overlays are disabled.
- In the Material bottom bar each icon/label pair is centered vertically and
  labels are center-aligned, so wrapped labels stay centered on narrow screens.
- `enabled: false` disables its tap callback.
- Selection does not change `enabled` or `onTap`.
- Alternatively, pass `selectedIndex` and update it from
  `onDestinationSelected`. A non-null index overrides all item `selected`
  flags and must be in range. Enabled taps call the item's `onTap` first and
  then `onDestinationSelected`. The app owns the selection state.
- `selectedIcon` optionally replaces `icon` for a selected item.
- `selection` (a `BreakifyNavbarSelection`) sets the selected style in every
  position and in the mobile menu: `filled` (default), `underline` or `none`,
  with `color`, `foregroundColor` (selected icon/label), `thickness` and
  `borderRadius`. Unset colors use the navbar `foregroundColor`.
- Bottom uses Material `NavigationBar` when there are at least two items and
  exactly one selection. Otherwise the existing button layout supports empty,
  single-item, unselected, or multiple-selected lists.
- No fixed count limit is imposed. Top and bottom items scroll horizontally;
  left and right items scroll vertically. The dropdown and drawer also scroll
  vertically when needed. As a UX guideline, keep primary navigation to
  about 5–6 destinations when possible.
- `BreakifyNavbarMenuType` is `dropdown` or `drawer`;
  `BreakifyNavbarDrawerSide` is `left` or `right`; and
  `BreakifyNavbarScrollBehavior` is `static`, `fixed`, or `hideOnScroll`.

## Main configuration

| Property | Default | Purpose |
|---|---|---|
| `position` | bottom at `sm`, left from `md` | Choose top, bottom, left, right, or a responsive `BreakifyValue` |
| `breakpoint` | `BreakifyBreakpoint.md` | For `top`, switch between inline items and the mobile menu |
| `menuType` | `dropdown` | `dropdown` or `drawer` |
| `scrollBehavior` | `fixed` | `static`, `fixed`, or `hideOnScroll` |
| `scrollThreshold` | `8` | Accumulated scroll distance before hide/show |
| `selection` | filled | `BreakifyNavbarSelection` style of the selected item: filled, underline or none |
| `logo` | `null` | Widget at the start of the bar; not displayed in `bottom` |
| `menuIcon`, `closeIcon` | menu/close icons | Mobile menu controls |
| `backgroundColor` | theme surface | Navbar background |
| `foregroundColor` | theme on-surface | Text and icon color |
| `menuBackgroundColor` | navbar background | Dropdown/drawer background |
| `height` | `64` | Horizontal bar height, excluding its safe area |
| `logoMaxHeight` | `80` | Maximum logo height |
| `padding` | horizontal 16 | Bar's inner horizontal padding |
| `itemSpacing` | `8` | Horizontal gap between desktop items |
| `drawerSide` | `left` | Drawer side |
| `drawerWidth` | `280` | Drawer and expanded side-rail width, capped at 85% |
| `drawerOverlayColor` | `Colors.black54` | Drawer barrier color |
| `animationDuration` | 250 ms | Menu/scroll animation duration |
| `elevation` | `2` | Bar and dropdown elevation |

Use `BreakifyNavbarScrollBehavior.fixed` for a persistent navbar. `static`
scrolls away with the page. `hideOnScroll` hides while scrolling down and
reappears while scrolling up. Top and bottom bars slide vertically; left and
right bars slide horizontally for `hideOnScroll`. Both `static` and
`hideOnScroll` require a vertical top-level scrollable in `body`; nested
scrollables and horizontal carousels are ignored.

With `fixed` and `hideOnScroll`, space is reserved at the navbar's edge. With
`static`, the navbar overlays the body and provides `MediaQuery` padding on
that edge. Ensure the body applies it: a vertical `ListView` does not
automatically apply left or right padding, and custom padding or custom scroll
views must account for the occupied edge.

When the mobile menu is open, Android system back closes it first. When closed,
normal route navigation continues. A custom back button inside the logo is
separate; call Navigator APIs only if the app intends to navigate.

## When to use it (and when not)

**¿Qué hace?** One adaptive navigation that wraps the page `body` and can sit
bottom, left, right or top, changing by breakpoint.

**¿Cuándo utilizarlo?** Navigation that must change position by screen size,
needs a mobile dropdown/drawer, hide-on-scroll, or a selection style
(`filled`, `underline`, `none`). `top` for a header with compact mobile menu,
`bottom` for a few mobile destinations, `left`/`right` for a rail.

**¿Cuándo no utilizarlo?** A single fixed bar (use `NavigationBar` /
`NavigationRail`), Material extras like badges, or apps that cannot adopt an
experimental API or `material_ui`. See [Breakify vs Flutter](flutter-vs-breakify.md).

**Ejemplo práctico:** see the full shell in [recipes](recipes.md).

**Errores comunes:** mixing `flutter/material.dart` widgets in the navbar's
tree; passing an out-of-range `selectedIndex`; `static`/`hideOnScroll` with a
body that is not a vertical top-level scrollable; ignoring the edge padding
with `static`; keeping selection only in item flags without updating state.
