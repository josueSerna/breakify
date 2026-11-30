# Recipes: combining widgets and responsive design

Examples assume `package:breakify/breakify.dart` and `material_ui` imports and
a `BreakifyScope` above `MaterialApp`:

```dart
void main() => runApp(
  const BreakifyScope(
    child: MaterialApp(home: Scaffold(body: Home())), // Home: next example
  ),
);
```

## Responsive page: container + panel layout + grid

```dart
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: BreakifyContainer(
        maxWidth: const BreakifyValue<double>(sm: 600, lg: 1200),
        padding: const BreakifyValue<EdgeInsetsGeometry>(
          sm: EdgeInsets.all(16),
          lg: EdgeInsets.all(32),
        ),
        child: BreakifyPanelLayout(
          breakpoint: BreakifyBreakpoint.lg,
          spacing: const BreakifyFluidValue(sm: 12, lg: 24),
          mainPanel: BreakifyResponsiveGrid(
            minItemWidth: 180,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            heightMode: BreakifyHeightMode.equalInRow,
            children: [for (var i = 0; i < 6; i++) Card(child: Text('Item $i'))],
          ),
          secondaryPanels: const [Card(child: Text('Filters'))],
        ),
      ),
    );
  }
}
```

Why: the container caps width, the panel layout moves filters beside the grid
from `lg`, and the grid derives columns from its own (smaller) width.

## Responsive navigation shell

```dart
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  static const pages = ['Home', 'Products', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return BreakifyNavbar(
      position: const BreakifyValue<BreakifyNavbarPosition>(
        sm: BreakifyNavbarPosition.bottom,
        md: BreakifyNavbarPosition.left,
        lg: BreakifyNavbarPosition.top,
      ),
      selection: const BreakifyNavbarSelection.underline(),
      selectedIndex: index,
      onDestinationSelected: (i) => setState(() => index = i),
      items: [
        for (final p in pages) BreakifyNavbarItem(label: p, icon: Icons.circle, onTap: () {}),
      ],
      body: Center(child: Text(pages[index])),
    );
  }
}
```

Details and caveats in [navigation](navigation.md).

## Recipes

- **Value that changes by step:** `BreakifyValue<T>(sm: …, lg: …)` + a widget
  parameter typed `BreakifyResolvable<T>`, or `context.resolve(value)`.
- **Smooth value:** `BreakifyFluidValue(sm: 8, lg: 24)` (doubles only).
- **Custom breakpoints:** pass `BreakifyBreakpoints(sm: 480, md: 720, lg: 960,
  xl: 1200, xxl: 1600)` to `BreakifyScope`; pass the same to
  `BreakifyBuilder`.
- **Global vs local:** page-level decisions → `context.breakpoint`;
  component inside a panel → `BreakifyResponsiveGrid`, `BreakifyBuilder`, or
  `BreakifyVisibility(mode: BreakifyVisibilityMode.local)`.
- **Debugging:** wrap the page in `BreakifyDebugBanner` while resizing.

The repository's `example/` app has one screen per widget; hosted examples
describe 0.3.0 (see [migration](migration.md)).
