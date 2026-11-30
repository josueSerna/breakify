import 'package:flutter/widgets.dart';

/// A navigation option displayed by `BreakifyNavbar`.
///
/// The same item is rendered as a horizontal button on desktop and as a
/// list entry in the mobile menu.
///
@immutable
class BreakifyNavbarItem {
  /// Text of the option.
  final String label;

  /// Optional icon shown before the [label].
  final IconData? icon;

  /// Optional icon displayed when this destination is selected.
  ///
  /// Falls back to [icon] when omitted.
  final IconData? selectedIcon;

  /// Called when the option is selected.
  ///
  /// In the mobile menu, the menu closes before this callback runs.
  final VoidCallback onTap;

  /// Whether the option can be selected.
  ///
  /// A disabled option is rendered with a dimmed style and ignores taps.
  final bool enabled;

  /// Whether this option represents the currently selected destination.
  ///
  /// Selected options are highlighted in the desktop bar and mobile menu.
  final bool selected;

  const BreakifyNavbarItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.selectedIcon,
    this.enabled = true,
    this.selected = false,
  });
}
