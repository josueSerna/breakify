# Breakify vs native Flutter

Breakify does not replace Flutter's responsive tools. Use it when a value or
structure must follow **named breakpoints** or **local width** declaratively.

| Situation | Native Flutter | Breakify | Pick |
|---|---|---|---|
| Read screen size once | `MediaQuery.sizeOf` | `context.breakpoint` | Breakify if you want named, configurable breakpoints |
| Reacting to a parent's width | `LayoutBuilder` | `BreakifyBuilder` | `LayoutBuilder` for raw pixels; Breakify for named steps |
| Different padding/columns per size | manual `if`s | `BreakifyValue` / `BreakifyFluidValue` | Breakify |
| Fixed number of columns | `GridView.count` | `BreakifyGrid` | Flutter |
| Columns by item extent | `GridView.extent`/`SliverGridDelegateWithMaxCrossAxisExtent` | `BreakifyResponsiveGrid` | Flutter if extent is enough; Breakify for `maxColumns`, `heightMode`, padding-aware count |
| Column ↔ row switch | `Flex` + `LayoutBuilder` | `BreakifyAdaptativeLayout` | Breakify when also reordering groups |
| Constant list gap | `ListView.separated` | `BreakifyListView` | Flutter |
| Hide while keeping state | `Visibility(maintainState: true)` | `BreakifyVisibility` (not built) | Flutter |
| Centered max-width | `Center` + `ConstrainedBox` | `BreakifyContainer` | Flutter unless padding/width are responsive |

## Navigation

| | `NavigationBar` | `NavigationRail` | `BreakifyNavbar` |
|---|---|---|---|
| Layout | Bottom bar | Side rail | Bottom, left, right, top; can change per breakpoint |
| Package | Flutter Material | Flutter Material | `material_ui` Material (the app tree must use it) |
| Stability | Stable | Stable | **Experimental** |
| Extras | M3 indicator, badges, well tested | Extended mode, leading/trailing | Mobile dropdown/drawer, hide-on-scroll, selection styles (`filled`/`underline`/`none`) |
| Owns page body | No (you place it in `Scaffold`) | No | Yes (`body`) |

Guidance:

- A single fixed bottom or side bar → use `NavigationBar` / `NavigationRail`
  (`NavigationDrawer` for drawers). Breakify adds nothing there.
- One navigation that must move bottom → rail → top by breakpoint, with a
  mobile menu, scroll hiding or underline/filled selection → `BreakifyNavbar`,
  accepting its experimental status and `material_ui` requirement.
- Need Material features `BreakifyNavbar` does not expose (badges, custom
  indicators, per-destination widgets) → native widgets. Items accept only
  `label`, `icon`, `selectedIcon`, `onTap`, `enabled`, `selected`.
- Never recommend migrating a working native navigation to `BreakifyNavbar`
  without one of the listed needs.
