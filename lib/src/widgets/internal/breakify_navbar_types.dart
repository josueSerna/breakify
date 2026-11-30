import '../../breakpoints/breakify_breakpoints.dart';
import '../../values/breakify_resolvable.dart';

/// Position of the `BreakifyNavbar`.
///
/// The enum values can be used directly for a fixed position or wrapped in a
/// [BreakifyValue] to resolve a position at each breakpoint.
enum BreakifyNavbarPosition
    implements BreakifyResolvable<BreakifyNavbarPosition> {
  /// Horizontal navigation at the top of the page.
  top,

  /// Vertical navigation on the left side of the page.
  left,

  /// Vertical navigation on the right side of the page.
  right,

  /// Horizontal navigation at the bottom of the page.
  bottom;

  @override
  BreakifyNavbarPosition resolve(
    BreakifyBreakpoint breakpoint,
    double width,
    BreakifyBreakpoints breakpoints,
  ) => this;
}

/// Mobile menu style used by `BreakifyNavbar` below its breakpoint.
enum BreakifyNavbarMenuType {
  /// A panel that expands right below the navbar.
  dropdown,

  /// A side panel that slides over the page content.
  drawer,
}

/// How `BreakifyNavbar` reacts to the scrolling of its `body`.
///
/// Only vertical scrolling at the top of the body's scroll tree is observed.
/// Scrollables nested inside the body (for example horizontal carousels)
/// are ignored.
enum BreakifyNavbarScrollBehavior {
  /// The navbar scrolls away with the content, following the body's vertical
  /// scroll offset one to one. The bottom position moves down; the other
  /// positions move up.
  ///
  /// For the content to move in sync with the navbar, the body scrollable
  /// must apply the edge padding provided by the navbar (see
  /// `BreakifyNavbar.body`).
  static,

  /// The navbar always stays visible at its selected position.
  fixed,

  /// The navbar hides when scrolling down and reappears when scrolling up.
  ///
  /// Top and bottom positions slide vertically; left and right positions
  /// slide horizontally.
  hideOnScroll,
}

/// Side from which the drawer of `BreakifyNavbar` appears.
enum BreakifyNavbarDrawerSide {
  /// The drawer slides in from the left edge.
  left,

  /// The drawer slides in from the right edge.
  right,
}
