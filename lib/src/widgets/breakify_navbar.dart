import 'package:material_ui/material_ui.dart';

import '../breakpoints/breakify_breakpoints.dart';
import '../scope/breakify_scope.dart';
import '../values/breakify_resolvable.dart';
import '../values/breakify_value.dart';
import 'breakify_navbar_item.dart';
import 'breakify_navbar_selection.dart';
import 'internal/breakify_navbar_bar.dart';
import 'internal/breakify_navbar_menu.dart';
import 'internal/breakify_navbar_scroll_driver.dart';
import 'internal/breakify_navbar_types.dart';

/// A responsive navigation bar with horizontal and vertical positions.
///
/// **Experimental:** This widget is available for evaluation. Its API and
/// behavior may change in a future release.
///
/// [position] controls the navbar's location and orientation. It accepts a
/// fixed [BreakifyNavbarPosition] or a responsive [BreakifyValue]. The default
/// is bottom navigation at `sm` and a left rail from `md`.
/// Set [BreakifyNavbarPosition.top] explicitly for horizontal items at
/// [breakpoint] and above and a mobile menu below it. Side positions use the
/// top mobile menu at `sm`, a compact rail at `md`, and an extended rail at
/// `lg` and above. Compact rail items share the height of the tallest item.
/// Bottom navigation shows its items directly. With a selection, the
/// selected destination uses a single background around its icon and label,
/// and each icon and label pair is centered vertically with centered label
/// text, so wrapped labels stay centered on narrow screens.
///
/// ## Usage
///
/// [BreakifyNavbar] wraps the page content ([body]) and draws the navbar,
/// the dropdown and the drawer on top of it:
///
/// ```dart
/// BreakifyNavbar(
///   logo: const Text('My App'),
///   items: [
///     BreakifyNavbarItem(label: 'Home', icon: Icons.home, onTap: () {}),
///     BreakifyNavbarItem(label: 'Contact', onTap: () {}),
///   ],
///   menuType: BreakifyNavbarMenuType.drawer,
///   scrollBehavior: BreakifyNavbarScrollBehavior.hideOnScroll,
///   body: ListView(children: const [/* ... */]),
/// )
/// ```
///
/// ## Scroll behavior
///
/// The navbar never creates or owns a `ScrollController`. It listens to the
/// `ScrollNotification`s that bubble up from [body] and only considers the
/// vertical, top-level (depth 0) scrollable. Scrollables nested deeper, or
/// scrolling outside [body], are ignored. For side positions,
/// [BreakifyNavbarScrollBehavior.hideOnScroll] slides the navbar horizontally.
///
/// - [BreakifyNavbarScrollBehavior.static]: follows the vertical scroll
///   offset until it leaves the screen.
/// - [BreakifyNavbarScrollBehavior.fixed]: always visible.
/// - [BreakifyNavbarScrollBehavior.hideOnScroll]: slides out when scrolling
///   down and back in when scrolling up. It stays visible while the mobile
///   menu is open.
///
/// ## Known limitations
///
/// - Requires a `BreakifyScope` and a Material ancestor (such as
///   `MaterialApp`).
/// - With `fixed` and `hideOnScroll`, space is reserved at the navbar's edge
///   and [body] is never covered. With `hideOnScroll` it grows to fill the
///   space when the navbar hides.
/// - With `static`, the navbar overlays [body] so it can scroll away with
///   the content. [body] receives the navbar's occupied edge as `MediaQuery`
///   padding. Ensure that the body applies it; a vertical `ListView` does not
///   automatically apply left or right padding. Custom padding and custom
///   scroll views must also account for the occupied edge.
/// - `static` and `hideOnScroll` need a vertical scrollable as the top-level
///   scrollable of [body].
/// - Desktop items scroll horizontally when they exceed the available width.
/// - Dropdown items scroll vertically when they exceed the available height.
/// - Side navigation items scroll vertically when they exceed the available
///   height.
/// - Resizing to a desktop width closes the mobile menu.
class BreakifyNavbar extends StatefulWidget {
  /// Position and orientation of the navbar.
  ///
  /// Defaults to bottom at `sm` and left from `md`.
  ///
  /// Pass a [BreakifyValue] to change positions at different breakpoints.
  final BreakifyResolvable<BreakifyNavbarPosition> position;

  /// Breakpoint for inline `top` items.
  ///
  /// Below it, `top` shows its mobile menu. Side positions instead use the
  /// `sm`, `md`, and `lg` breakpoints to select their layout.
  /// Defaults to [BreakifyBreakpoint.md].
  final BreakifyBreakpoint breakpoint;

  /// Optional widget shown at the start of the navbar, except in `bottom`.
  final Widget? logo;

  /// Navigation options.
  final List<BreakifyNavbarItem> items;

  /// The app-controlled selected destination, or null to use item selections.
  ///
  /// When provided, this overrides each item's `selected` flag. The index must
  /// be within [items]. The app must rebuild with the updated index.
  final int? selectedIndex;

  /// Called after the selected item's `onTap` with its index.
  final ValueChanged<int>? onDestinationSelected;

  /// Page content displayed under the navbar.
  ///
  /// See the class documentation for the padding provided to it.
  final Widget body;

  /// Style of the mobile menu. Defaults to [BreakifyNavbarMenuType.dropdown].
  final BreakifyNavbarMenuType menuType;

  /// Reaction to the scroll of [body]. Defaults to
  /// [BreakifyNavbarScrollBehavior.fixed].
  final BreakifyNavbarScrollBehavior scrollBehavior;

  /// Accumulated scroll distance, in logical pixels, in one direction needed
  /// before [BreakifyNavbarScrollBehavior.hideOnScroll] toggles. Defaults to 8.
  final double scrollThreshold;

  /// Icon of the button that opens the mobile menu.
  final IconData menuIcon;

  /// Icon of the button that closes the mobile menu.
  final IconData closeIcon;

  /// Navbar background. Defaults to the theme's `colorScheme.surface`.
  final Color? backgroundColor;

  /// Color of texts and icons. Defaults to the theme's `colorScheme.onSurface`.
  final Color? foregroundColor;

  /// Style of the selected destination: a filled background, an underline, or
  /// only a color change. Applies to every position and to the mobile menu.
  ///
  /// Defaults to [BreakifyNavbarSelection.new], a filled rounded background
  /// that contains the icon and the label.
  final BreakifyNavbarSelection selection;

  /// Height of a horizontal bar, excluding its safe area. Defaults to 64.
  ///
  /// For bottom navigation this is a minimum; the bar grows to fit its labels.
  final double height;

  /// Maximum height the [logo] can take in the bar. Defaults to 80.
  ///
  /// The logo is no longer limited to [height]: if it is taller than the bar
  /// (up to this value) it is centered and paints beyond the bar's edges
  /// without being clipped. Increase [height] to give it room.
  final double logoMaxHeight;

  /// Inner horizontal padding of the bar. Defaults to 16 on both sides.
  final EdgeInsetsGeometry padding;

  /// Horizontal gap between horizontal navigation items. Defaults to 8.
  final double itemSpacing;

  /// Background of the dropdown or drawer. Defaults to [backgroundColor].
  final Color? menuBackgroundColor;

  /// Side from which the drawer appears. Defaults to
  /// [BreakifyNavbarDrawerSide.left].
  final BreakifyNavbarDrawerSide drawerSide;

  /// Width of the drawer or extended left/right rail, limited to 85% of the
  /// available width. Compact side rails use a width of 160. Defaults to 280.
  final double drawerWidth;

  /// Color of the barrier shown behind the drawer.
  final Color drawerOverlayColor;

  /// Duration of the menu and scroll animations. Defaults to 250 ms.
  final Duration animationDuration;

  /// Shadow elevation of the navbar and dropdown. Defaults to 2.
  final double elevation;

  const BreakifyNavbar({
    super.key,
    required this.items,
    required this.body,
    this.position = const BreakifyValue<BreakifyNavbarPosition>(
      sm: BreakifyNavbarPosition.bottom,
      md: BreakifyNavbarPosition.left,
    ),
    this.selectedIndex,
    this.onDestinationSelected,
    this.breakpoint = BreakifyBreakpoint.md,
    this.logo,
    this.menuType = BreakifyNavbarMenuType.dropdown,
    this.scrollBehavior = BreakifyNavbarScrollBehavior.fixed,
    this.scrollThreshold = 8,
    this.menuIcon = Icons.menu,
    this.closeIcon = Icons.close,
    this.backgroundColor,
    this.foregroundColor,
    this.selection = const BreakifyNavbarSelection(),
    this.height = 64,
    this.logoMaxHeight = 80,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.itemSpacing = 8,
    this.menuBackgroundColor,
    this.drawerSide = BreakifyNavbarDrawerSide.left,
    this.drawerWidth = 280,
    this.drawerOverlayColor = Colors.black54,
    this.animationDuration = const Duration(milliseconds: 250),
    this.elevation = 2,
  }) : assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < items.length),
         'selectedIndex must identify an item.',
       );

  @override
  State<BreakifyNavbar> createState() => _BreakifyNavbarState();
}

class _BreakifyNavbarState extends State<BreakifyNavbar>
    with TickerProviderStateMixin {
  late final AnimationController _menu;
  late final CurvedAnimation _drawerAnimation;
  late final BreakifyNavbarScrollDriver _scroll;
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _menu = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _drawerAnimation = CurvedAnimation(parent: _menu, curve: Curves.easeInOut);
    _scroll = BreakifyNavbarScrollDriver(
      vsync: this,
      behavior: widget.scrollBehavior,
      threshold: widget.scrollThreshold,
      duration: widget.animationDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _closeIfMenuUnavailable();
  }

  @override
  void didUpdateWidget(BreakifyNavbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _menu.duration = widget.animationDuration;
    _scroll
      ..duration = widget.animationDuration
      ..threshold = widget.scrollThreshold;
    if (oldWidget.scrollBehavior != widget.scrollBehavior) {
      _scroll
        ..behavior = widget.scrollBehavior
        ..reset();
    }
    _closeIfMenuUnavailable();
  }

  @override
  void dispose() {
    _drawerAnimation.dispose();
    _menu.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _isDesktop => context.breakpoint.index >= widget.breakpoint.index;

  BreakifyNavbarPosition get _position =>
      context.resolve<BreakifyNavbarPosition>(widget.position);

  bool get _sideMobile =>
      (_position == BreakifyNavbarPosition.left ||
          _position == BreakifyNavbarPosition.right) &&
      context.breakpoint == BreakifyBreakpoint.sm;

  bool get _showsMobileMenu =>
      (_position == BreakifyNavbarPosition.top && !_isDesktop) || _sideMobile;

  void _closeIfMenuUnavailable() {
    if (!_showsMobileMenu && _menuOpen) {
      _menuOpen = false;
      _menu.value = 0;
      _scroll.locked = false;
    }
  }

  void _toggleMenu() {
    setState(() => _menuOpen = !_menuOpen);
    _scroll.locked = _menuOpen;
    _menuOpen ? _menu.forward() : _menu.reverse();
  }

  void _closeMenu() {
    if (_menuOpen) _toggleMenu();
  }

  void _select(int index) {
    _closeMenu();
    final item = widget.items[index];
    final onDestinationSelected = widget.onDestinationSelected;
    item.onTap();
    onDestinationSelected?.call(index);
  }

  /// `static` overlays the body so it can scroll away with the content.
  /// Other behaviors reserve the navbar's edge in the body layout.
  Widget _buildBody(
    MediaQueryData media,
    BreakifyNavbarPosition position,
    double extent,
  ) {
    if (widget.scrollBehavior == BreakifyNavbarScrollBehavior.static) {
      final padding = switch (position) {
        BreakifyNavbarPosition.top => media.padding.copyWith(top: extent),
        BreakifyNavbarPosition.bottom => media.padding.copyWith(bottom: extent),
        BreakifyNavbarPosition.left => media.padding.copyWith(left: extent),
        BreakifyNavbarPosition.right => media.padding.copyWith(right: extent),
      };
      return MediaQuery(
        data: media.copyWith(padding: padding),
        child: widget.body,
      );
    }

    final padding = switch (position) {
      BreakifyNavbarPosition.top => media.padding.copyWith(top: 0),
      BreakifyNavbarPosition.bottom => media.padding.copyWith(bottom: 0),
      BreakifyNavbarPosition.left => media.padding.copyWith(left: 0),
      BreakifyNavbarPosition.right => media.padding.copyWith(right: 0),
    };

    return AnimatedBuilder(
      animation: _scroll,
      builder: (context, child) {
        final spacer = extent * (1 - _scroll.progress);
        // Padding, unlike a Column/Row spacer, never overflows a viewport
        // smaller than the navbar.
        return Padding(
          padding: switch (position) {
            BreakifyNavbarPosition.top => EdgeInsets.only(top: spacer),
            BreakifyNavbarPosition.bottom => EdgeInsets.only(bottom: spacer),
            BreakifyNavbarPosition.left => EdgeInsets.only(left: spacer),
            BreakifyNavbarPosition.right => EdgeInsets.only(right: spacer),
          },
          child: child,
        );
      },
      child: MediaQuery(
        data: media.copyWith(padding: padding),
        child: widget.body,
      ),
    );
  }

  Widget _buildPositionedNavbar({
    required BreakifyNavbarPosition position,
    required double extent,
    required double hideDistance,
    required double staticDistance,
    required Widget bar,
    Widget? dropdown,
  }) {
    final child = dropdown == null
        ? bar
        : Column(mainAxisSize: MainAxisSize.min, children: [bar, dropdown]);
    final animated = AnimatedBuilder(
      animation: _scroll,
      builder: (context, child) => Transform.translate(
        offset: _scroll.translation(hideDistance, staticDistance, position),
        child: child,
      ),
      child: child,
    );

    return switch (position) {
      BreakifyNavbarPosition.top => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: animated,
      ),
      BreakifyNavbarPosition.bottom => Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: animated,
      ),
      BreakifyNavbarPosition.left => Positioned(
        top: 0,
        bottom: 0,
        left: 0,
        width: extent,
        child: animated,
      ),
      BreakifyNavbarPosition.right => Positioned(
        top: 0,
        bottom: 0,
        right: 0,
        width: extent,
        child: animated,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = widget.backgroundColor ?? theme.colorScheme.surface;
    final foreground = widget.foregroundColor ?? theme.colorScheme.onSurface;
    final menuBackground = widget.menuBackgroundColor ?? background;
    final media = MediaQuery.of(context);
    final position = _sideMobile ? BreakifyNavbarPosition.top : _position;
    final mobileTop = _showsMobileMenu;
    final compactSide = context.breakpoint == BreakifyBreakpoint.md;
    final isDrawer = widget.menuType == BreakifyNavbarMenuType.drawer;

    return PopScope<Object?>(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _menuOpen) _closeMenu();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal =
              position == BreakifyNavbarPosition.top ||
              position == BreakifyNavbarPosition.bottom;
          final sideWidth = horizontal
              ? 0.0
              : (!compactSide
                    ? widget.drawerWidth
                          .clamp(0.0, constraints.maxWidth * 0.85)
                          .toDouble()
                    : 160.0.clamp(0.0, constraints.maxWidth * 0.85).toDouble());
          final edgeInset = switch (position) {
            BreakifyNavbarPosition.top => media.padding.top,
            BreakifyNavbarPosition.bottom => media.padding.bottom,
            BreakifyNavbarPosition.left => media.padding.left,
            BreakifyNavbarPosition.right => media.padding.right,
          };
          final materialDestinations =
              widget.items.length >= 2 &&
              (widget.selectedIndex != null ||
                  widget.items.where((item) => item.selected).length == 1);
          final bottomHeight = position == BreakifyNavbarPosition.bottom
              ? BreakifyNavbarBar.bottomHeight(
                  context: context,
                  items: widget.items,
                  width: constraints.maxWidth,
                  padding: widget.padding,
                  itemSpacing: widget.itemSpacing,
                  minHeight: widget.height,
                  materialDestinations: materialDestinations,
                )
              : widget.height;
          final extent = horizontal
              ? bottomHeight + edgeInset
              : sideWidth + edgeInset;
          final hideDistance = extent + widget.elevation * 4;
          final staticDistance = horizontal ? extent : constraints.maxHeight;
          final dropdownMaxHeight = (constraints.maxHeight - extent)
              .clamp(0.0, double.infinity)
              .toDouble();
          final showDropdown = mobileTop && !isDrawer;
          final showDrawer = mobileTop && isDrawer;

          final bar = RepaintBoundary(
            child: BreakifyNavbarBar(
              items: widget.items,
              selectedIndex: widget.selectedIndex,
              desktop: !mobileTop,
              menuOpen: _menuOpen && mobileTop && !isDrawer,
              onMenuPressed: _toggleMenu,
              onSelected: _select,
              logo: widget.logo,
              height: bottomHeight,
              logoMaxHeight: widget.logoMaxHeight,
              topInset: position == BreakifyNavbarPosition.top ? edgeInset : 0,
              bottomInset: position == BreakifyNavbarPosition.bottom
                  ? edgeInset
                  : 0,
              position: position,
              compact: compactSide,
              width: extent,
              railWidth: sideWidth,
              padding: widget.padding,
              itemSpacing: widget.itemSpacing,
              backgroundColor: background,
              foregroundColor: foreground,
              selection: widget.selection,
              elevation: widget.elevation,
              menuIcon: widget.menuIcon,
              closeIcon: widget.closeIcon,
              animationDuration: widget.animationDuration,
            ),
          );
          final dropdown = showDropdown
              ? BreakifyNavbarDropdown(
                  animation: _menu,
                  maxHeight: dropdownMaxHeight,
                  items: widget.items,
                  selectedIndex: widget.selectedIndex,
                  backgroundColor: menuBackground,
                  foregroundColor: foreground,
                  selection: widget.selection,
                  elevation: widget.elevation,
                  onSelected: _select,
                )
              : null;

          return Stack(
            children: [
              Positioned.fill(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) => _scroll.onNotification(n, extent),
                  child: RepaintBoundary(
                    child: _buildBody(media, position, extent),
                  ),
                ),
              ),
              Positioned.fill(
                child: showDropdown
                    ? _DismissBarrier(animation: _menu, onTap: _closeMenu)
                    : const SizedBox.shrink(),
              ),
              _buildPositionedNavbar(
                position: position,
                extent: extent,
                hideDistance: hideDistance,
                staticDistance: staticDistance,
                bar: bar,
                dropdown: dropdown,
              ),
              Positioned.fill(
                child: showDrawer
                    ? BreakifyNavbarDrawer(
                        animation: _drawerAnimation,
                        items: widget.items,
                        selectedIndex: widget.selectedIndex,
                        side: widget.drawerSide,
                        width: widget.drawerWidth,
                        logo: widget.logo,
                        closeIcon: widget.closeIcon,
                        backgroundColor: menuBackground,
                        foregroundColor: foreground,
                        selection: widget.selection,
                        overlayColor: widget.drawerOverlayColor,
                        onClose: _closeMenu,
                        onSelected: _select,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Transparent layer that closes the dropdown when tapping outside of it.
class _DismissBarrier extends StatelessWidget {
  const _DismissBarrier({required this.animation, required this.onTap});

  final Animation<double> animation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        if (animation.isDismissed) return const SizedBox.shrink();
        return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap);
      },
    );
  }
}
