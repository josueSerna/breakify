import 'dart:async';

import 'package:breakify/breakify.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var tapped = '';

  Widget navbar({
    BreakifyNavbarMenuType menuType = BreakifyNavbarMenuType.dropdown,
    BreakifyNavbarScrollBehavior scroll = BreakifyNavbarScrollBehavior.fixed,
    BreakifyNavbarDrawerSide side = BreakifyNavbarDrawerSide.left,
    BreakifyNavbarPosition position = BreakifyNavbarPosition.top,
    BreakifyBreakpoint breakpoint = BreakifyBreakpoint.md,
    BreakifyBreakpoints breakpoints = BreakifyBreakpoints.defaults,
    List<BreakifyNavbarItem>? items,
    Color? foregroundColor,
  }) {
    return BreakifyScope(
      breakpoints: breakpoints,
      child: MaterialApp(
        home: Scaffold(
          body: BreakifyNavbar(
            logo: const Text('Logo'),
            menuType: menuType,
            scrollBehavior: scroll,
            position: position,
            breakpoint: breakpoint,
            drawerSide: side,
            foregroundColor: foregroundColor,
            items:
                items ??
                [
                  BreakifyNavbarItem(
                    label: 'Home',
                    onTap: () => tapped = 'Home',
                  ),
                  BreakifyNavbarItem(
                    label: 'Off',
                    enabled: false,
                    onTap: () => tapped = 'Off',
                  ),
                ],
            body: ListView(
              children: [
                for (var i = 0; i < 60; i++)
                  SizedBox(height: 80, child: Text('Row $i')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> setSize(
    WidgetTester tester,
    double width, {
    double height = 800,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  double navbarTop(WidgetTester tester) =>
      tester.getTopLeft(find.text('Logo')).dy;

  Finder railFinder() =>
      find.byKey(const ValueKey('breakify-navbar-vertical-scroll'));

  Finder itemFinder(BreakifyNavbarPosition position) {
    if (position == BreakifyNavbarPosition.left ||
        position == BreakifyNavbarPosition.right) {
      return find.descendant(of: railFinder(), matching: find.text('Home'));
    }
    if (position == BreakifyNavbarPosition.bottom) {
      return find.text('Home');
    }
    return find.widgetWithText(TextButton, 'Home');
  }

  setUp(() => tapped = '');

  for (final (position, width) in [
    (BreakifyNavbarPosition.bottom, 500.0),
    (BreakifyNavbarPosition.left, 800.0),
    (BreakifyNavbarPosition.left, 1100.0),
    (BreakifyNavbarPosition.right, 800.0),
    (BreakifyNavbarPosition.right, 1100.0),
  ]) {
    testWidgets('$position at $width highlights icon and label together', (
      tester,
    ) async {
      await setSize(tester, width);
      var selected = 0;
      await tester.pumpWidget(
        BreakifyScope(
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => BreakifyNavbar(
                  position: position,
                  foregroundColor: Colors.indigo,
                  selectedIndex: selected,
                  onDestinationSelected: (index) =>
                      setState(() => selected = index),
                  items: [
                    BreakifyNavbarItem(
                      label: 'Home',
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home,
                      onTap: () {},
                    ),
                    BreakifyNavbarItem(
                      label: 'Settings',
                      icon: Icons.settings_outlined,
                      selectedIcon: Icons.settings,
                      onTap: () {},
                    ),
                  ],
                  body: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Finder highlight(String label) => find
          .ancestor(
            of: find.text(label),
            matching: find.byType(AnimatedContainer),
          )
          .first;

      Color? background(String label) =>
          (tester.widget<AnimatedContainer>(highlight(label)).decoration
                  as BoxDecoration)
              .color;

      final selection = tester.getRect(highlight('Home'));
      for (final element in [find.byIcon(Icons.home), find.text('Home')]) {
        final rect = tester.getRect(element);
        expect(rect.left, greaterThanOrEqualTo(selection.left));
        expect(rect.right, lessThanOrEqualTo(selection.right));
        expect(rect.top, greaterThanOrEqualTo(selection.top));
        expect(rect.bottom, lessThanOrEqualTo(selection.bottom));
      }
      expect(background('Home'), Colors.indigo.withValues(alpha: 0.12));
      expect(background('Settings'), Colors.transparent);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(background('Home'), Colors.transparent);
      expect(background('Settings'), Colors.indigo.withValues(alpha: 0.12));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('bottom selection has no separate icon indicator or overlay', (
    tester,
  ) async {
    await setSize(tester, 500);
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          theme: ThemeData(
            navigationBarTheme: NavigationBarThemeData(
              indicatorShape: const StadiumBorder(
                side: BorderSide(color: Colors.red, width: 2),
              ),
              overlayColor: const WidgetStatePropertyAll(Colors.red),
            ),
          ),
          home: Scaffold(
            body: BreakifyNavbar(
              position: BreakifyNavbarPosition.bottom,
              selectedIndex: 0,
              items: [
                BreakifyNavbarItem(
                  label: 'Home',
                  icon: Icons.home,
                  onTap: () {},
                ),
                BreakifyNavbarItem(
                  label: 'Settings',
                  icon: Icons.settings,
                  onTap: () {},
                ),
              ],
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final indicator = tester.widget<NavigationIndicator>(
      find.byType(NavigationIndicator).first,
    );
    expect(indicator.color, Colors.transparent);
    expect(indicator.shape, const RoundedRectangleBorder());

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    for (final state in [
      WidgetState.hovered,
      WidgetState.focused,
      WidgetState.pressed,
    ]) {
      expect(bar.overlayColor!.resolve({state}), Colors.transparent);
    }
  });

  for (final (position, width) in [
    (BreakifyNavbarPosition.bottom, 500.0),
    (BreakifyNavbarPosition.top, 1100.0),
    (BreakifyNavbarPosition.left, 800.0),
  ]) {
    testWidgets('$position at $width applies custom selection styles', (
      tester,
    ) async {
      await setSize(tester, width);
      Future<void> pump(BreakifyNavbarSelection selection) async {
        await tester.pumpWidget(
          BreakifyScope(
            child: MaterialApp(
              home: Scaffold(
                body: BreakifyNavbar(
                  position: position,
                  foregroundColor: Colors.black,
                  selection: selection,
                  selectedIndex: 0,
                  items: [
                    BreakifyNavbarItem(
                      label: 'Home',
                      icon: Icons.home,
                      onTap: () {},
                    ),
                    BreakifyNavbarItem(
                      label: 'Settings',
                      icon: Icons.settings,
                      onTap: () {},
                    ),
                  ],
                  body: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Color? textColor(String label) => tester
          .widget<RichText>(
            find
                .byWidgetPredicate(
                  (w) => w is RichText && w.text.toPlainText() == label,
                )
                .first,
          )
          .text
          .style
          ?.color;

      BoxDecoration decoration(String label) {
        final box = find
            .ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate(
                (w) =>
                    (w is DecoratedBox && w.decoration is BoxDecoration) ||
                    (w is AnimatedContainer && w.decoration is BoxDecoration),
              ),
            )
            .first;
        final widget = tester.widget(box);
        return (widget is DecoratedBox
                ? widget.decoration
                : (widget as AnimatedContainer).decoration)
            as BoxDecoration;
      }

      await pump(
        const BreakifyNavbarSelection.underline(
          color: Colors.red,
          foregroundColor: Colors.blue,
          thickness: 3,
        ),
      );
      final line = decoration('Home').border! as Border;
      expect(line.bottom.color, Colors.red);
      expect(line.bottom.width, 3);
      expect(decoration('Home').color, isNull);
      expect(
        (decoration('Settings').border! as Border).bottom.color,
        Colors.transparent,
      );
      expect(textColor('Home'), Colors.blue);

      await pump(
        const BreakifyNavbarSelection.filled(
          color: Colors.green,
          foregroundColor: Colors.white,
          borderRadius: 4,
        ),
      );
      if (position == BreakifyNavbarPosition.top) {
        // Horizontal items fill the TextButton itself.
        Color? fill(String label) => tester
            .widget<TextButton>(find.widgetWithText(TextButton, label))
            .style!
            .backgroundColor
            ?.resolve({});
        expect(fill('Home'), Colors.green);
        expect(fill('Settings'), isNull);
      } else {
        expect(decoration('Home').color, Colors.green);
        expect(decoration('Home').borderRadius, BorderRadius.circular(4));
        expect(decoration('Settings').color, Colors.transparent);
      }
      expect(textColor('Home'), Colors.white);

      await pump(
        const BreakifyNavbarSelection.none(foregroundColor: Colors.red),
      );
      expect(textColor('Home'), Colors.red);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mobile menu applies the selection style', (tester) async {
    await setSize(tester, 500);
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: BreakifyNavbar(
              position: BreakifyNavbarPosition.top,
              selection: const BreakifyNavbarSelection.underline(
                color: Colors.red,
              ),
              selectedIndex: 0,
              items: [
                BreakifyNavbarItem(label: 'Home', onTap: () {}),
                BreakifyNavbarItem(label: 'Settings', onTap: () {}),
              ],
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text('Home'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect(
      ((box.decoration as BoxDecoration).border! as Border).bottom.color,
      Colors.red,
    );
  });

  testWidgets('side destinations expose selection and disabled semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await setSize(tester, 800);
    await tester.pumpWidget(
      navbar(
        position: BreakifyNavbarPosition.left,
        items: [
          BreakifyNavbarItem(
            label: 'Home',
            selected: true,
            icon: Icons.home,
            onTap: () => tapped = 'Home',
          ),
          BreakifyNavbarItem(
            label: 'Off',
            enabled: false,
            onTap: () => tapped = 'Off',
          ),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      matchesSemantics(
        label: 'Home${kIsWeb ? '' : '\nTab 1 of 2'}',
        textDirection: TextDirection.ltr,
        isSelected: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Off')),
      matchesSemantics(
        label: 'Off${kIsWeb ? '' : '\nTab 2 of 2'}',
        textDirection: TextDirection.ltr,
        hasSelectedState: true,
        hasEnabledState: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('empty side navigation has valid semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await setSize(tester, 800);
    await tester.pumpWidget(
      navbar(position: BreakifyNavbarPosition.left, items: []),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('selected destinations fit with enlarged text', (tester) async {
    for (final (position, width) in [
      (BreakifyNavbarPosition.bottom, 360.0),
      (BreakifyNavbarPosition.left, 800.0),
      (BreakifyNavbarPosition.right, 1100.0),
    ]) {
      await setSize(tester, width);
      await tester.pumpWidget(
        BreakifyScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2)),
                  child: BreakifyNavbar(
                    position: position,
                    selectedIndex: 0,
                    items: [
                      BreakifyNavbarItem(
                        label: 'Resources and guides',
                        icon: Icons.folder,
                        onTap: () {},
                      ),
                      BreakifyNavbarItem(
                        label: 'Settings',
                        icon: Icons.settings,
                        onTap: () {},
                      ),
                    ],
                    body: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('default navigation shares controlled selection across sizes', (
    tester,
  ) async {
    await setSize(tester, 500);
    final events = <String>[];
    var selectedIndex = 0;
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => BreakifyNavbar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  events.add('index $index');
                  setState(() => selectedIndex = index);
                },
                items: [
                  BreakifyNavbarItem(
                    label: 'Home',
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                    selected: false,
                    onTap: () => events.add('home'),
                  ),
                  BreakifyNavbarItem(
                    label: 'Settings',
                    icon: Icons.settings_outlined,
                    selectedIcon: Icons.settings,
                    selected: true,
                    onTap: () => events.add('settings'),
                  ),
                  BreakifyNavbarItem(
                    label: 'Disabled',
                    enabled: false,
                    onTap: () => events.add('disabled'),
                  ),
                ],
                body: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    final destination = tester.widget<NavigationDestination>(
      find.byType(NavigationDestination).first,
    );
    expect(
      (destination.selectedIcon! as IconTheme).child,
      isA<Icon>().having((icon) => icon.icon, 'icon', Icons.home),
    );
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(events, ['settings', 'index 1']);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    await tester.tap(find.text('Disabled'));
    expect(events, ['settings', 'index 1']);

    await setSize(tester, 800);
    await tester.pumpAndSettle();
    expect(tester.getSize(railFinder()).width, 160);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(events, ['settings', 'index 1', 'home', 'index 0']);

    await setSize(tester, 1100);
    await tester.pumpAndSettle();
    expect(tester.getSize(railFinder()).width, 280);
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom preserves empty and unselected destinations', (
    tester,
  ) async {
    await setSize(tester, 500);
    Widget app(List<BreakifyNavbarItem> items) => BreakifyScope(
      child: MaterialApp(
        home: Scaffold(
          body: BreakifyNavbar(items: items, body: const SizedBox.expand()),
        ),
      ),
    );
    for (final items in [
      <BreakifyNavbarItem>[],
      [BreakifyNavbarItem(label: 'Home', onTap: () {})],
      [
        BreakifyNavbarItem(label: 'Home', onTap: () {}),
        BreakifyNavbarItem(label: 'Other', onTap: () {}),
      ],
      [
        BreakifyNavbarItem(label: 'Home', selected: true, onTap: () {}),
        BreakifyNavbarItem(label: 'Other', selected: true, onTap: () {}),
      ],
    ]) {
      await tester.pumpWidget(app(items));
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  test('selectedIndex rejects an index outside the items list', () {
    expect(
      () => BreakifyNavbar(
        items: [BreakifyNavbarItem(label: 'Home', onTap: () {})],
        selectedIndex: 1,
        body: const SizedBox(),
      ),
      throwsAssertionError,
    );
  });

  testWidgets('selected bottom bar scrolls and reserves the safe area', (
    tester,
  ) async {
    await setSize(tester, 360);
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(padding: const EdgeInsets.only(bottom: 24)),
                child: BreakifyNavbar(
                  selectedIndex: 0,
                  items: [
                    for (var index = 0; index < 10; index++)
                      BreakifyNavbarItem(
                        label: 'Item $index',
                        icon: Icons.circle,
                        onTap: () => tapped = '$index',
                      ),
                  ],
                  body: const SizedBox.expand(key: ValueKey('page')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final bar = find.byType(NavigationBar);
    final scroll = find.byKey(
      const ValueKey('breakify-navbar-horizontal-scroll'),
    );
    expect(tester.getRect(bar).bottom, 776);
    expect(
      tester.getRect(find.byKey(const ValueKey('page'))).bottom,
      tester.getRect(bar).top,
    );
    await tester.drag(scroll, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item 9'));
    expect(tapped, '9');
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom aligns and fits wrapped labels as text scaling changes', (
    tester,
  ) async {
    await setSize(tester, 360);
    Widget app(double scale, String longLabel) => BreakifyScope(
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: const EdgeInsets.only(bottom: 24),
                textScaler: TextScaler.linear(scale),
              ),
              child: BreakifyNavbar(
                position: BreakifyNavbarPosition.bottom,
                selectedIndex: 0,
                items: [
                  BreakifyNavbarItem(
                    label: 'Home',
                    icon: Icons.home,
                    onTap: () {},
                  ),
                  BreakifyNavbarItem(
                    label: longLabel,
                    icon: Icons.menu_book,
                    onTap: () => tapped = 'docs',
                  ),
                  BreakifyNavbarItem(
                    label: 'Help',
                    icon: Icons.help,
                    onTap: () {},
                  ),
                  BreakifyNavbarItem(
                    label: 'More',
                    icon: Icons.more_horiz,
                    onTap: () {},
                  ),
                ],
                body: const SizedBox.expand(key: ValueKey('page')),
              ),
            ),
          ),
        ),
      ),
    );

    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(app(scale, 'Documentation'));
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(NavigationBar));
      final longLabel = tester.getRect(find.text('Documentation'));
      final shortLabel = tester.getRect(find.text('Home'));
      expect(longLabel.height, greaterThan(shortLabel.height));
      final labelText = tester.widget<RichText>(
        find.descendant(
          of: find.byType(NavigationDestination).at(1),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is RichText &&
                widget.text.toPlainText() == 'Documentation',
          ),
        ),
      );
      expect(labelText.textAlign, TextAlign.center);
      // Each icon/label pair is centered independently in the bar.
      final homeBlock = tester.getRect(find.byIcon(Icons.home)).top;
      final homeBottom = shortLabel.bottom;
      final docsBlock = tester.getRect(find.byIcon(Icons.menu_book)).top;
      expect(
        (homeBlock + homeBottom) / 2,
        closeTo((docsBlock + longLabel.bottom) / 2, 0.1),
      );
      expect(bar.bottom - longLabel.bottom, greaterThanOrEqualTo(8));
      expect(
        tester.getRect(find.byKey(const ValueKey('page'))).bottom,
        closeTo(bar.top, 0.1),
      );
      expect(bar.bottom, 776);
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.text('Documentation'));
    expect(tapped, 'docs');
    final oldHeight = tester.getSize(find.byType(NavigationBar)).height;
    await tester.pumpWidget(app(1, 'Docs'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(NavigationBar)).height,
      lessThan(oldHeight),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('unselected bottom buttons align multiline and iconless items', (
    tester,
  ) async {
    await setSize(tester, 360);
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: BreakifyNavbar(
                  position: BreakifyNavbarPosition.bottom,
                  items: [
                    BreakifyNavbarItem(
                      label: 'Home',
                      icon: Icons.home,
                      onTap: () {},
                    ),
                    BreakifyNavbarItem(
                      label: 'Long\nDocumentation',
                      icon: Icons.menu_book,
                      onTap: () {},
                    ),
                    BreakifyNavbarItem(label: 'Other', onTap: () {}),
                  ],
                  body: const SizedBox.expand(key: ValueKey('page')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final home = tester.getRect(find.text('Home'));
    final long = tester.getRect(find.text('Long\nDocumentation'));
    final other = tester.getRect(find.text('Other'));
    expect(home.top, closeTo(long.top, 0.1));
    expect(home.top, closeTo(other.top, 0.1));
    expect(
      tester.getTopLeft(find.byIcon(Icons.home)).dy,
      closeTo(tester.getTopLeft(find.byIcon(Icons.menu_book)).dy, 0.1),
    );
    expect(800 - long.bottom, greaterThanOrEqualTo(8));
    expect(
      tester.getRect(find.byKey(const ValueKey('page'))).bottom,
      lessThan(home.top),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'bottom alignment follows width and text accessibility settings',
    (tester) async {
      await setSize(tester, 600);
      await tester.pumpWidget(
        BreakifyScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(boldText: true)
                      .applyTextStyleOverrides(
                        lineHeightScaleFactorOverride: 1.6,
                        letterSpacingOverride: 1.2,
                        wordSpacingOverride: null,
                        paragraphSpacingOverride: null,
                      ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: NavigationBarTheme(
                      data: const NavigationBarThemeData(
                        labelPadding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 6,
                        ),
                      ),
                      child: BreakifyNavbar(
                        position: BreakifyNavbarPosition.bottom,
                        padding: const EdgeInsetsDirectional.only(
                          start: 20,
                          end: 12,
                        ),
                        selectedIndex: 0,
                        items: [
                          BreakifyNavbarItem(
                            label: 'Home',
                            icon: Icons.home,
                            onTap: () {},
                          ),
                          BreakifyNavbarItem(
                            label: 'Documentation',
                            icon: Icons.menu_book,
                            onTap: () {},
                          ),
                          BreakifyNavbarItem(
                            label: 'Help',
                            icon: Icons.help,
                            onTap: () {},
                          ),
                          BreakifyNavbarItem(
                            label: 'More',
                            icon: Icons.more_horiz,
                            onTap: () {},
                          ),
                        ],
                        body: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final wideHeight = tester.getSize(find.byType(NavigationBar)).height;
      await setSize(tester, 360);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(NavigationBar));
      final long = tester.getRect(find.text('Documentation'));
      expect(bar.height, greaterThan(wideHeight));
      expect(bar.bottom - long.bottom, greaterThanOrEqualTo(8));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tall bottom bar reserves and hides its full height', (
    tester,
  ) async {
    await setSize(tester, 360);
    for (final behavior in BreakifyNavbarScrollBehavior.values) {
      await tester.pumpWidget(
        BreakifyScope(
          child: MaterialApp(
            home: Scaffold(
              body: BreakifyNavbar(
                position: BreakifyNavbarPosition.bottom,
                scrollBehavior: behavior,
                selectedIndex: 0,
                items: [
                  BreakifyNavbarItem(
                    label: 'Home',
                    icon: Icons.home,
                    onTap: () {},
                  ),
                  BreakifyNavbarItem(
                    label: 'Documentation and accessibility',
                    icon: Icons.menu_book,
                    onTap: () {},
                  ),
                  BreakifyNavbarItem(
                    label: 'Help',
                    icon: Icons.help,
                    onTap: () {},
                  ),
                  BreakifyNavbarItem(
                    label: 'More',
                    icon: Icons.more_horiz,
                    onTap: () {},
                  ),
                ],
                body: Builder(
                  builder: (context) => ListView(
                    key: const ValueKey('page'),
                    padding: MediaQuery.paddingOf(context),
                    children: [
                      for (var index = 0; index < 30; index++)
                        SizedBox(height: 80, child: Text('Row $index')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(NavigationBar));
      expect(bar.height, greaterThan(64));
      final page = find.byKey(const ValueKey('page'));
      if (behavior == BreakifyNavbarScrollBehavior.static) {
        expect(
          tester
              .widget<ListView>(page)
              .padding!
              .resolve(TextDirection.ltr)
              .bottom,
          bar.height,
        );
      } else {
        expect(tester.getRect(page).bottom, closeTo(bar.top, 0.1));
      }
      if (behavior == BreakifyNavbarScrollBehavior.hideOnScroll) {
        await tester.drag(page, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byType(NavigationBar)).top,
          greaterThanOrEqualTo(800),
        );
        expect(tester.getRect(page).bottom, closeTo(800, 0.1));
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('controlled selection applies to the explicit mobile menu', (
    tester,
  ) async {
    await setSize(tester, 500);
    final events = <String>[];
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: BreakifyNavbar(
              position: BreakifyNavbarPosition.top,
              selectedIndex: 1,
              onDestinationSelected: (index) => events.add('index $index'),
              items: [
                BreakifyNavbarItem(
                  label: 'Home',
                  selected: true,
                  onTap: () => events.add('home'),
                ),
                BreakifyNavbarItem(
                  label: 'Other',
                  onTap: () => events.add('other'),
                ),
              ],
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'Home')).selected,
      isFalse,
    );
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'Other')).selected,
      isTrue,
    );
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    expect(events, ['other', 'index 1']);
    expect(find.text('Other'), findsNothing);
  });

  testWidgets('logo can be taller than the bar up to logoMaxHeight', (
    tester,
  ) async {
    await setSize(tester, 1000);
    Widget app(double logoHeight) => BreakifyScope(
      child: MaterialApp(
        home: Scaffold(
          body: BreakifyNavbar(
            position: BreakifyNavbarPosition.top,
            logo: SizedBox(
              key: const ValueKey('logo'),
              width: 50,
              height: logoHeight,
            ),
            items: [BreakifyNavbarItem(label: 'Home', onTap: () {})],
            body: const SizedBox(),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app(130));
    expect(tester.getSize(find.byKey(const ValueKey('logo'))).height, 80);

    await tester.pumpWidget(app(72));
    expect(tester.getSize(find.byKey(const ValueKey('logo'))).height, 72);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows items inline on desktop, hamburger on mobile', (
    tester,
  ) async {
    await setSize(tester, 1000);
    await tester.pumpWidget(navbar());
    expect(find.text('Home'), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsNothing);
    expect(tester.getRect(find.text('Home')).right, greaterThan(850));

    await setSize(tester, 500);
    await tester.pumpWidget(navbar());
    await tester.pump();
    expect(find.text('Home'), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  for (final position in BreakifyNavbarPosition.values) {
    testWidgets('renders $position with its expected orientation', (
      tester,
    ) async {
      final width = switch (position) {
        BreakifyNavbarPosition.top => 1000.0,
        BreakifyNavbarPosition.bottom => 500.0,
        _ => 800.0,
      };
      await setSize(tester, width, height: 480);
      await tester.pumpWidget(
        navbar(
          position: position,
          items: [
            BreakifyNavbarItem(
              label: 'Home',
              selected: true,
              onTap: () => tapped = 'Home',
            ),
            BreakifyNavbarItem(label: 'Other', onTap: () {}),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final item = itemFinder(position);
      expect(item, findsOneWidget);
      expect(
        find.byKey(
          ValueKey(
            position == BreakifyNavbarPosition.left ||
                    position == BreakifyNavbarPosition.right
                ? 'breakify-navbar-vertical-scroll'
                : 'breakify-navbar-horizontal-scroll',
          ),
        ),
        findsOneWidget,
      );

      final itemRect = tester.getRect(item);
      final bodyRect = tester.getRect(find.text('Row 0'));
      switch (position) {
        case BreakifyNavbarPosition.top:
          expect(itemRect.top, lessThan(bodyRect.top));
        case BreakifyNavbarPosition.bottom:
          expect(itemRect.top, greaterThan(bodyRect.top));
        case BreakifyNavbarPosition.left:
          expect(itemRect.left, lessThan(bodyRect.left));
        case BreakifyNavbarPosition.right:
          expect(itemRect.left, greaterThan(bodyRect.left));
      }

      expect(
        tester
            .widgetList<Semantics>(
              find.ancestor(
                of: find.text('Home'),
                matching: find.byType(Semantics),
              ),
            )
            .any((semantics) => semantics.properties.selected == true),
        isTrue,
      );

      await tester.tap(find.text('Home'));
      expect(tapped, 'Home');
      expect(tester.takeException(), isNull);
    });
  }

  for (final position in [
    BreakifyNavbarPosition.top,
    BreakifyNavbarPosition.bottom,
  ]) {
    testWidgets('$position places item icon and label appropriately', (
      tester,
    ) async {
      await setSize(
        tester,
        position == BreakifyNavbarPosition.top ? 1000 : 500,
      );
      await tester.pumpWidget(
        navbar(
          position: position,
          items: [
            BreakifyNavbarItem(label: 'Home', icon: Icons.home, onTap: () {}),
          ],
        ),
      );

      final iconRect = tester.getRect(find.byIcon(Icons.home));
      final labelRect = tester.getRect(find.text('Home'));
      if (position == BreakifyNavbarPosition.bottom) {
        expect(iconRect.center.dy, lessThan(labelRect.center.dy));
        expect(iconRect.center.dx, closeTo(labelRect.center.dx, 0.1));
      } else {
        expect(iconRect.right, lessThan(labelRect.left));
        expect(iconRect.center.dy, closeTo(labelRect.center.dy, 0.1));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('bottom hides the logo and its back button at all widths', (
    tester,
  ) async {
    await setSize(tester, 400);
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: BreakifyNavbar(
              position: BreakifyNavbarPosition.bottom,
              logo: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {},
                  ),
                  const Text('Brand'),
                ],
              ),
              items: [
                BreakifyNavbarItem(
                  label: 'Home',
                  icon: Icons.home,
                  onTap: () => tapped = 'Home',
                ),
              ],
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    for (final width in [400.0, 1200.0]) {
      await setSize(tester, width);
      await tester.pumpAndSettle();
      expect(find.text('Brand'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      await tester.tap(find.text('Home'));
      expect(tapped, 'Home');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('responsive position resolves at each Breakify breakpoint', (
    tester,
  ) async {
    const responsivePosition = BreakifyValue<BreakifyNavbarPosition>(
      sm: BreakifyNavbarPosition.bottom,
      md: BreakifyNavbarPosition.left,
      lg: BreakifyNavbarPosition.top,
    );

    await setSize(tester, 500);
    await tester.pumpWidget(
      BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: BreakifyNavbar(
              position: responsivePosition,
              logo: const Text('Brand'),
              items: [BreakifyNavbarItem(label: 'Home', onTap: () {})],
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('breakify-navbar-horizontal-scroll')),
      findsOneWidget,
    );
    expect(find.text('Brand'), findsNothing);

    await setSize(tester, 800);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('breakify-navbar-vertical-scroll')),
      findsOneWidget,
    );
    expect(find.text('Brand'), findsOneWidget);

    await setSize(tester, 1100);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('breakify-navbar-horizontal-scroll')),
      findsOneWidget,
    );
    expect(find.text('Brand'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final position in [
    BreakifyNavbarPosition.left,
    BreakifyNavbarPosition.right,
  ]) {
    testWidgets('$position uses mobile menu, compact and extended rail', (
      tester,
    ) async {
      await setSize(tester, 500);
      await tester.pumpWidget(navbar(position: position));
      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(railFinder(), findsNothing);
      expect(
        tester.getTopLeft(find.text('Row 0')).dy,
        greaterThanOrEqualTo(64),
      );

      await setSize(tester, 800);
      await tester.pumpAndSettle();
      expect(tester.getSize(railFinder()).width, 160);

      await setSize(tester, 1100);
      await tester.pumpAndSettle();
      expect(tester.getSize(railFinder()).width, 280);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$position rail respects disabled items', (tester) async {
      await setSize(tester, 800);
      await tester.pumpWidget(navbar(position: position));
      await tester.tap(find.text('Off'));
      expect(tapped, '');
      expect(tester.takeException(), isNull);
    });

    testWidgets('$position compact rail fits labels and logo', (tester) async {
      await setSize(tester, 800);
      var backTapped = false;
      await tester.pumpWidget(
        BreakifyScope(
          child: MaterialApp(
            home: Scaffold(
              body: BreakifyNavbar(
                position: position,
                logo: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => backTapped = true,
                    ),
                    const Text('Breakify', style: TextStyle(fontSize: 18)),
                  ],
                ),
                items: [
                  BreakifyNavbarItem(
                    label: 'Resources & Guides',
                    icon: Icons.folder,
                    onTap: () => tapped = 'Home',
                  ),
                  BreakifyNavbarItem(
                    label: 'Customer Support',
                    icon: Icons.support_agent,
                    onTap: () {},
                  ),
                  BreakifyNavbarItem(
                    label: 'Documentation and accessibility settings',
                    icon: Icons.settings,
                    onTap: () {},
                  ),
                ],
                body: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rail = tester.getRect(railFinder());
      final logoText = tester.getRect(find.text('Breakify'));
      expect(logoText.height, greaterThan(18));
      expect(logoText.left, greaterThanOrEqualTo(rail.left));
      expect(logoText.right, lessThanOrEqualTo(rail.right));
      for (final label in [
        'Resources & Guides',
        'Customer Support',
        'Documentation and accessibility settings',
      ]) {
        final finder = find.text(label);
        final rect = tester.getRect(finder);
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(rect.left, greaterThanOrEqualTo(rail.left));
        expect(rect.right, lessThanOrEqualTo(rail.right));
      }
      expect(
        tester
            .getSize(find.text('Documentation and accessibility settings'))
            .height,
        greaterThan(tester.getSize(find.text('Customer Support')).height),
      );
      await tester.tap(find.byIcon(Icons.arrow_back));
      expect(backTapped, isTrue);
      await tester.tap(find.text('Resources & Guides'));
      expect(tapped, 'Home');
      expect(tester.takeException(), isNull);
    });

    testWidgets('$position compact items match the tallest label', (
      tester,
    ) async {
      await setSize(tester, 800);

      Widget buildRail(double scale, bool includeLongLabel) => BreakifyScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: BreakifyNavbar(
                  position: position,
                  items: [
                    BreakifyNavbarItem(
                      label: 'Home',
                      icon: Icons.home,
                      onTap: () {},
                    ),
                    if (includeLongLabel)
                      BreakifyNavbarItem(
                        label: 'Documentation and accessibility settings',
                        icon: Icons.settings,
                        onTap: () {},
                      ),
                    BreakifyNavbarItem(
                      label: 'Help',
                      icon: Icons.help,
                      onTap: () {},
                    ),
                  ],
                  body: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );

      Rect itemRect(String label) => tester.getRect(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );

      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(buildRail(scale, true));
        await tester.pumpAndSettle();
        final home = itemRect('Home');
        final long = itemRect('Documentation and accessibility settings');
        final help = itemRect('Help');
        expect(home.height, closeTo(long.height, 0.01));
        expect(help.height, closeTo(long.height, 0.01));
        expect(long.top - home.top, closeTo(help.top - long.top, 0.01));
        expect(
          tester.getTopLeft(find.byIcon(Icons.settings)).dy -
              tester.getTopLeft(find.byIcon(Icons.home)).dy,
          closeTo(long.height, 0.01),
        );
        expect(tester.takeException(), isNull);
      }

      final previousHeight = itemRect('Home').height;
      await tester.pumpWidget(buildRail(2, false));
      await tester.pumpAndSettle();
      expect(itemRect('Home').height, lessThan(previousHeight));
      expect(itemRect('Home').height, closeTo(itemRect('Help').height, 0.01));
      expect(tester.takeException(), isNull);
    });

    for (final menuType in BreakifyNavbarMenuType.values) {
      testWidgets('$position $menuType closes on back and resize', (
        tester,
      ) async {
        await setSize(tester, 500);
        final navigatorKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(navigatorKey: navigatorKey, home: const Text('Root')),
        );
        unawaited(
          navigatorKey.currentState!.push<void>(
            MaterialPageRoute<void>(
              builder: (context) => BreakifyScope(
                child: Scaffold(
                  body: BreakifyNavbar(
                    position: position,
                    menuType: menuType,
                    items: [
                      BreakifyNavbarItem(
                        label: 'Home',
                        selected: true,
                        onTap: () => tapped = 'Home',
                      ),
                    ],
                    body: const Text('Page body'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ListTile>(find.widgetWithText(ListTile, 'Home'))
              .selected,
          isTrue,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Page body'), findsOneWidget);
        expect(find.byIcon(Icons.menu), findsOneWidget);

        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(tapped, 'Home');
        expect(find.byIcon(Icons.menu), findsOneWidget);

        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        await setSize(tester, 800);
        await tester.pumpAndSettle();
        expect(railFinder(), findsOneWidget);
        await setSize(tester, 500);
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.menu), findsOneWidget);
        expect(find.text('Home'), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Root'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('side modes use configured md and lg thresholds', (tester) async {
    const thresholds = BreakifyBreakpoints(md: 850, lg: 1150);
    await setSize(tester, 849);
    await tester.pumpWidget(
      navbar(
        position: BreakifyNavbarPosition.left,
        breakpoint: BreakifyBreakpoint.xl,
        breakpoints: thresholds,
      ),
    );
    expect(find.byIcon(Icons.menu), findsOneWidget);
    await setSize(tester, 850);
    await tester.pumpAndSettle();
    expect(tester.getSize(railFinder()).width, 160);
    await setSize(tester, 1150);
    await tester.pumpAndSettle();
    expect(tester.getSize(railFinder()).width, 280);
    expect(tester.takeException(), isNull);
  });

  for (final position in [
    BreakifyNavbarPosition.top,
    BreakifyNavbarPosition.bottom,
  ]) {
    testWidgets('$position items scroll horizontally without overflow', (
      tester,
    ) async {
      await setSize(
        tester,
        position == BreakifyNavbarPosition.top ? 1000 : 500,
      );
      final items = List.generate(
        12,
        (index) =>
            BreakifyNavbarItem(label: 'Navigation option $index', onTap: () {}),
      );
      await tester.pumpWidget(navbar(position: position, items: items));
      await tester.pumpAndSettle();

      final scrollView = find.byKey(
        const ValueKey('breakify-navbar-horizontal-scroll'),
      );
      final lastItem = find.text('Navigation option 11');
      final initialRight = tester.getRect(lastItem).right;
      expect(
        initialRight,
        greaterThan(position == BreakifyNavbarPosition.top ? 1000 : 500),
      );

      await tester.drag(scrollView, const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(lastItem).right, lessThan(initialRight));
      expect(tester.takeException(), isNull);
    });
  }

  for (final position in [
    BreakifyNavbarPosition.left,
    BreakifyNavbarPosition.right,
  ]) {
    testWidgets('$position items scroll vertically without overflow', (
      tester,
    ) async {
      await setSize(tester, 1000, height: 360);
      final items = List.generate(
        12,
        (index) =>
            BreakifyNavbarItem(label: 'Navigation option $index', onTap: () {}),
      );
      await tester.pumpWidget(navbar(position: position, items: items));
      await tester.pumpAndSettle();

      final scrollView = find.byKey(
        const ValueKey('breakify-navbar-vertical-scroll'),
      );
      final lastItem = find.text('Navigation option 11');
      final initialTop = tester.getTopLeft(lastItem).dy;
      expect(tester.takeException(), isNull);

      await tester.drag(scrollView, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(lastItem).dy, lessThan(initialTop));
      expect(tester.takeException(), isNull);
    });
  }

  for (final menuType in BreakifyNavbarMenuType.values) {
    testWidgets('system back closes $menuType before popping the route', (
      tester,
    ) async {
      await setSize(tester, 500);
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navigatorKey, home: const Text('Root')),
      );

      unawaited(
        navigatorKey.currentState!.push<void>(
          MaterialPageRoute<void>(
            builder: (context) => BreakifyScope(
              child: Scaffold(
                body: BreakifyNavbar(
                  position: BreakifyNavbarPosition.top,
                  menuType: menuType,
                  items: [BreakifyNavbarItem(label: 'Home', onTap: () {})],
                  body: const Text('Page body'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.text('Page body'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Root'), findsOneWidget);
    });
  }

  testWidgets('desktop items scroll horizontally when they do not fit', (
    tester,
  ) async {
    await setSize(tester, 1000);
    final items = List.generate(
      12,
      (index) =>
          BreakifyNavbarItem(label: 'Navigation option $index', onTap: () {}),
    );
    await tester.pumpWidget(navbar(items: items));
    await tester.pumpAndSettle();

    final scrollView = find.byType(SingleChildScrollView);
    expect(scrollView, findsOneWidget);
    expect(tester.takeException(), isNull);
    final lastItem = find.text('Navigation option 11');
    final initialRight = tester.getRect(lastItem).right;
    expect(initialRight, greaterThan(1000));

    await tester.drag(scrollView, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(lastItem).right, lessThan(initialRight));
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected desktop item is highlighted and exposed to semantics', (
    tester,
  ) async {
    await setSize(tester, 1000);
    await tester.pumpWidget(
      navbar(
        foregroundColor: Colors.deepOrange,
        items: [
          BreakifyNavbarItem(
            label: 'Home',
            onTap: () => tapped = 'Home',
            selected: true,
          ),
          BreakifyNavbarItem(label: 'Other', onTap: () {}),
        ],
      ),
    );

    final selectedButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Home'),
    );
    final otherButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Other'),
    );
    expect(
      selectedButton.style?.backgroundColor?.resolve(const {}),
      Colors.deepOrange.withValues(alpha: 0.12),
    );
    expect(
      selectedButton.style?.foregroundColor?.resolve(const {}),
      Colors.deepOrange,
    );
    expect(otherButton.style?.backgroundColor?.resolve(const {}), isNull);
    expect(
      tester
          .widgetList<Semantics>(
            find.ancestor(
              of: find.text('Home'),
              matching: find.byType(Semantics),
            ),
          )
          .any((semantics) => semantics.properties.selected == true),
      isTrue,
    );

    await tester.tap(find.text('Home'));
    expect(tapped, 'Home');
  });

  for (final menuType in BreakifyNavbarMenuType.values) {
    testWidgets('selected item is highlighted in $menuType', (tester) async {
      await setSize(tester, 500);
      await tester.pumpWidget(
        navbar(
          menuType: menuType,
          foregroundColor: Colors.deepOrange,
          items: [
            BreakifyNavbarItem(
              label: 'Home',
              onTap: () => tapped = 'Home',
              selected: true,
            ),
            BreakifyNavbarItem(
              label: 'Off',
              onTap: () => tapped = 'Off',
              enabled: false,
            ),
          ],
        ),
      );
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      final selectedTile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Home'),
      );
      expect(selectedTile.selected, isTrue);
      expect(
        selectedTile.selectedTileColor,
        Colors.deepOrange.withValues(alpha: 0.12),
      );
      expect(selectedTile.textColor, Colors.deepOrange);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(tapped, 'Home');
    });
  }

  testWidgets('dropdown opens, selects and closes', (tester) async {
    await setSize(tester, 500);
    await tester.pumpWidget(navbar());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('breakify-navbar-dropdown-scroll')),
          )
          .height,
      lessThan(200),
    );

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(tapped, 'Home');
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('dropdown items scroll when they exceed the available height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final items = List.generate(
      12,
      (index) =>
          BreakifyNavbarItem(label: 'Dropdown option $index', onTap: () {}),
    );
    await tester.pumpWidget(navbar(items: items));
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final scrollView = find.byKey(
      const ValueKey('breakify-navbar-dropdown-scroll'),
    );
    final lastItem = find.text('Dropdown option 11');
    final initialTop = tester.getTopLeft(lastItem).dy;
    expect(tester.takeException(), isNull);
    expect(initialTop, greaterThan(tester.getBottomLeft(scrollView).dy));

    await tester.drag(scrollView, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(lastItem).dy, lessThan(initialTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled items do not fire', (tester) async {
    await setSize(tester, 500);
    await tester.pumpWidget(navbar());
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(tapped, '');
  });

  for (final side in BreakifyNavbarDrawerSide.values) {
    testWidgets('drawer opens from $side and closes on outside tap', (
      tester,
    ) async {
      await setSize(tester, 500);
      await tester.pumpWidget(
        navbar(menuType: BreakifyNavbarMenuType.drawer, side: side),
      );
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.text('Home'));
      expect(
        side == BreakifyNavbarDrawerSide.left
            ? rect.left < 250
            : rect.left > 200,
        isTrue,
      );

      final outside = side == BreakifyNavbarDrawerSide.left
          ? const Offset(480, 400)
          : const Offset(20, 400);
      await tester.tapAt(outside);
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);
    });
  }

  testWidgets('drawer closes with close icon', (tester) async {
    await setSize(tester, 500);
    await tester.pumpWidget(navbar(menuType: BreakifyNavbarMenuType.drawer));
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('menu state survives size changes within mobile', (tester) async {
    await setSize(tester, 500);
    await tester.pumpWidget(navbar());
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await setSize(tester, 400);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('fixed stays, static scrolls away, hideOnScroll toggles', (
    tester,
  ) async {
    await setSize(tester, 1000);

    await tester.pumpWidget(navbar());
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(navbarTop(tester), greaterThanOrEqualTo(0));

    await tester.pumpWidget(
      navbar(scroll: BreakifyNavbarScrollBehavior.static),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(find.text('Logo').hitTestable(), findsNothing);

    await tester.pumpWidget(
      navbar(scroll: BreakifyNavbarScrollBehavior.hideOnScroll),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(navbarTop(tester), lessThan(0));

    await tester.drag(find.byType(ListView), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(navbarTop(tester), greaterThanOrEqualTo(0));
  });

  testWidgets('fixed and hideOnScroll never cover the body', (tester) async {
    await setSize(tester, 1000);
    for (final b in [
      BreakifyNavbarScrollBehavior.fixed,
      BreakifyNavbarScrollBehavior.hideOnScroll,
    ]) {
      await tester.pumpWidget(navbar(scroll: b));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Row 0')).dy,
        greaterThanOrEqualTo(64),
      );
    }
  });

  testWidgets('hideOnScroll slides each position along its outer edge', (
    tester,
  ) async {
    await setSize(tester, 1000);

    for (final position in BreakifyNavbarPosition.values) {
      await tester.pumpWidget(
        navbar(
          position: position,
          scroll: BreakifyNavbarScrollBehavior.hideOnScroll,
        ),
      );
      await tester.pumpAndSettle();
      final item = itemFinder(position);
      final before = tester.getRect(item);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final after = tester.getRect(item);
      switch (position) {
        case BreakifyNavbarPosition.top:
          expect(after.top, lessThan(before.top));
        case BreakifyNavbarPosition.bottom:
          expect(after.top, greaterThan(before.top));
        case BreakifyNavbarPosition.left:
          expect(after.left, lessThan(before.left));
        case BreakifyNavbarPosition.right:
          expect(after.left, greaterThan(before.left));
      }

      await tester.drag(find.byType(ListView), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(tester.getRect(item), equals(before));
      expect(tester.takeException(), isNull);
    }
  });
}
