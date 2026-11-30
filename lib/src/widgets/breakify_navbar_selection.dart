import 'package:material_ui/material_ui.dart';

/// How `BreakifyNavbar` marks the selected destination.
enum BreakifyNavbarSelectionType {
  /// A rounded background that contains the icon and the label.
  filled,

  /// A line along the bottom edge of the selected destination, under its
  /// label.
  underline,

  /// No shape; only the icon and label colors change.
  none,
}

/// Style of the selected destination of a `BreakifyNavbar`.
///
/// It applies to every position (`top`, `bottom`, `left`, `right`) and to the
/// mobile dropdown and drawer.
///
/// ```dart
/// BreakifyNavbar(
///   selection: const BreakifyNavbarSelection.underline(
///     color: Colors.indigo,
///     thickness: 3,
///   ),
///   // ...
/// )
/// ```
///
/// Unset colors fall back to the navbar's `foregroundColor`.
class BreakifyNavbarSelection {
  /// Creates a selection style.
  const BreakifyNavbarSelection({
    this.type = BreakifyNavbarSelectionType.filled,
    this.color,
    this.foregroundColor,
    this.thickness = 2,
    this.borderRadius = 12,
  }) : assert(thickness >= 0, 'thickness must not be negative.'),
       assert(borderRadius >= 0, 'borderRadius must not be negative.');

  /// A rounded background that contains the icon and the label.
  ///
  /// [color] defaults to the navbar's `foregroundColor` at 12% opacity.
  const BreakifyNavbarSelection.filled({
    this.color,
    this.foregroundColor,
    this.borderRadius = 12,
  }) : type = BreakifyNavbarSelectionType.filled,
       thickness = 2,
       assert(borderRadius >= 0, 'borderRadius must not be negative.');

  /// A line under the selected destination.
  ///
  /// [color] defaults to the navbar's `foregroundColor`.
  const BreakifyNavbarSelection.underline({
    this.color,
    this.foregroundColor,
    this.thickness = 2,
  }) : type = BreakifyNavbarSelectionType.underline,
       borderRadius = 0,
       assert(thickness >= 0, 'thickness must not be negative.');

  /// Only changes the icon and label colors of the selected destination.
  const BreakifyNavbarSelection.none({this.foregroundColor})
    : type = BreakifyNavbarSelectionType.none,
      color = null,
      thickness = 0,
      borderRadius = 0;

  /// The kind of selection marker. Defaults to
  /// [BreakifyNavbarSelectionType.filled].
  final BreakifyNavbarSelectionType type;

  /// Color of the background (`filled`) or of the line (`underline`).
  ///
  /// Defaults to the navbar's `foregroundColor` at 12% opacity for `filled`
  /// and at full opacity for `underline`. Ignored by `none`.
  final Color? color;

  /// Color of the selected icon and label.
  ///
  /// Defaults to the navbar's `foregroundColor`. Disabled destinations keep
  /// their dimmed color.
  final Color? foregroundColor;

  /// Thickness of the line of `underline`. Defaults to 2.
  final double thickness;

  /// Corner radius of the `filled` background. Defaults to 12.
  final double borderRadius;

  /// Color of the icon and label of a destination.
  Color resolveForeground(Color base, {required bool selected}) =>
      selected ? foregroundColor ?? base : base;

  /// Decoration of a destination's selection marker, or null for `none`.
  ///
  /// Unselected destinations get a transparent version of the same shape so
  /// that changing the selection animates and never shifts the layout.
  BoxDecoration? decoration(Color base, {required bool selected}) {
    switch (type) {
      case BreakifyNavbarSelectionType.filled:
        return BoxDecoration(
          color: selected
              ? color ?? base.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
        );
      case BreakifyNavbarSelectionType.underline:
        return BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? color ?? base : Colors.transparent,
              width: thickness,
            ),
          ),
        );
      case BreakifyNavbarSelectionType.none:
        return null;
    }
  }

  /// Corner radius for the ink splash of a destination.
  BorderRadius get splashRadius => BorderRadius.circular(
    type == BreakifyNavbarSelectionType.filled ? borderRadius : 0,
  );

  @override
  bool operator ==(Object other) =>
      other is BreakifyNavbarSelection &&
      other.type == type &&
      other.color == color &&
      other.foregroundColor == foregroundColor &&
      other.thickness == thickness &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode =>
      Object.hash(type, color, foregroundColor, thickness, borderRadius);
}
