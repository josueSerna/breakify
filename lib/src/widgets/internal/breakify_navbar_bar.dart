import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../breakify_navbar_item.dart';
import '../breakify_navbar_selection.dart';
import 'breakify_navbar_types.dart';

/// The visible navbar: logo plus horizontal items, vertical items, or a
/// hamburger button for the top mobile menu.
class BreakifyNavbarBar extends StatelessWidget {
  const BreakifyNavbarBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.desktop,
    required this.menuOpen,
    required this.onMenuPressed,
    required this.logo,
    required this.height,
    required this.logoMaxHeight,
    required this.topInset,
    required this.bottomInset,
    required this.position,
    required this.compact,
    required this.width,
    required this.railWidth,
    required this.onSelected,
    required this.padding,
    required this.itemSpacing,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.selection,
    required this.elevation,
    required this.menuIcon,
    required this.closeIcon,
    required this.animationDuration,
  });

  final List<BreakifyNavbarItem> items;
  final int? selectedIndex;
  final bool desktop;
  final bool menuOpen;
  final VoidCallback onMenuPressed;
  final Widget? logo;
  final double height;
  final double logoMaxHeight;
  final double topInset;
  final double bottomInset;
  final BreakifyNavbarPosition position;
  final bool compact;
  final double width;
  final double railWidth;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry padding;
  final double itemSpacing;
  final Color backgroundColor;
  final Color foregroundColor;
  final BreakifyNavbarSelection selection;
  final double elevation;
  final IconData menuIcon;
  final IconData closeIcon;
  final Duration animationDuration;

  static double bottomHeight({
    required BuildContext context,
    required List<BreakifyNavbarItem> items,
    required double width,
    required EdgeInsetsGeometry padding,
    required double itemSpacing,
    required double minHeight,
    required bool materialDestinations,
  }) {
    if (items.isEmpty) return minHeight;

    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final direction = Directionality.of(context);
    final labelPadding =
        (NavigationBarTheme.of(context).labelPadding ??
                const EdgeInsets.only(top: 4))
            .resolve(direction);
    final availableWidth = (width - padding.resolve(direction).horizontal)
        .clamp(0.0, double.infinity);
    final minWidth = items.length * 80.0 + (items.length - 1) * itemSpacing;
    final slotWidth =
        (availableWidth > minWidth ? availableWidth : minWidth) / items.length;
    final textScaler = materialDestinations
        ? media.textScaler.clamp(maxScaleFactor: 1.3)
        : media.textScaler;
    var maxLabelHeight = 0.0;
    for (final (index, item) in items.indexed) {
      final itemPadding = items.length == 1
          ? 0.0
          : (index == 0 || index == items.length - 1)
          ? itemSpacing / 2
          : itemSpacing;
      final states = <WidgetState>{if (!item.enabled) WidgetState.disabled};
      var style = materialDestinations
          ? theme.textTheme.bodyMedium!
          : (TextButtonTheme.of(context).style?.textStyle?.resolve(states) ??
                const TextButton(
                  onPressed: null,
                  child: SizedBox(),
                ).defaultStyleOf(context).textStyle!.resolve(states)!);
      if (media.boldText) {
        style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
      }
      style = style.copyWith(
        height: media.lineHeightScaleFactorOverride,
        letterSpacing: media.letterSpacingOverride,
        wordSpacing: media.wordSpacingOverride,
      );
      final painter =
          TextPainter(
            text: TextSpan(text: item.label, style: style),
            textDirection: direction,
            textScaler: textScaler,
            locale: Localizations.maybeLocaleOf(context),
            textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
          )..layout(
            maxWidth: materialDestinations
                ? (slotWidth - itemPadding - labelPadding.horizontal).clamp(
                    0.0,
                    double.infinity,
                  )
                : double.infinity,
          );
      final labelHeight =
          painter.height + (materialDestinations ? labelPadding.vertical : 4);
      painter.dispose();
      if (labelHeight > maxLabelHeight) maxLabelHeight = labelHeight;
    }
    final iconTheme = NavigationBarTheme.of(context).iconTheme;
    var iconHeight = materialDestinations ? 32.0 : 24.0;
    if (materialDestinations) {
      for (final states in [
        <WidgetState>{},
        {WidgetState.selected},
        {WidgetState.disabled},
      ]) {
        final iconStyle = iconTheme?.resolve(states);
        final size = iconStyle?.size ?? 24;
        final scales =
            iconStyle?.applyTextScaling ??
            IconTheme.of(context).applyTextScaling ??
            false;
        final effectiveSize = scales ? media.textScaler.scale(size) : size;
        if (effectiveSize > iconHeight) iconHeight = effectiveSize;
      }
    }
    final densityPadding = materialDestinations
        ? 0.0
        : (TextButtonTheme.of(context).style?.visualDensity ??
                      theme.visualDensity)
                  .baseSizeAdjustment
                  .dy
                  .clamp(0.0, double.infinity) *
              2;
    final contentHeight = iconHeight + maxLabelHeight + 16 + densityPadding;
    // NavigationDestination centers each icon/label pair independently.
    return contentHeight > minHeight ? contentHeight : minHeight;
  }

  int? get _selectedIndex {
    if (selectedIndex != null) return selectedIndex;
    final selected = items.indexWhere((item) => item.selected);
    return selected < 0 ? null : selected;
  }

  bool _isSelected(int index) =>
      selectedIndex == null ? items[index].selected : selectedIndex == index;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final vertical =
        position == BreakifyNavbarPosition.left ||
        position == BreakifyNavbarPosition.right;

    return Material(
      color: backgroundColor,
      elevation: elevation,
      child: vertical
          ? SizedBox(
              width: width,
              child: SafeArea(
                left: position == BreakifyNavbarPosition.left,
                right: position == BreakifyNavbarPosition.right,
                child: MediaQuery.removePadding(
                  context: context,
                  removeLeft: true,
                  removeTop: true,
                  removeRight: true,
                  removeBottom: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (logo != null)
                        Padding(
                          padding: compact
                              ? const EdgeInsets.symmetric(vertical: 8)
                              : padding,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: railWidth,
                              maxHeight: logoMaxHeight,
                            ),
                            child: Align(
                              alignment: compact
                                  ? Alignment.center
                                  : Alignment.centerLeft,
                              child: compact
                                  ? FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: logo!,
                                    )
                                  : logo!,
                            ),
                          ),
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          key: const ValueKey(
                            'breakify-navbar-vertical-scroll',
                          ),
                          child: Semantics(
                            container: true,
                            explicitChildNodes: true,
                            role: items.isEmpty ? null : SemanticsRole.tabBar,
                            child: _railItems(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : position == BreakifyNavbarPosition.bottom &&
                items.length >= 2 &&
                _selectedIndex != null &&
                (selectedIndex != null ||
                    items.where((item) => item.selected).length == 1)
          ? Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: SizedBox(
                height: height,
                child: Padding(
                  padding: padding,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final minWidth =
                          items.length * 80.0 +
                          (items.length - 1) * itemSpacing;
                      return SingleChildScrollView(
                        key: const ValueKey(
                          'breakify-navbar-horizontal-scroll',
                        ),
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: constraints.maxWidth < minWidth
                              ? minWidth
                              : constraints.maxWidth,
                          child: MediaQuery.removePadding(
                            context: context,
                            removeTop: true,
                            removeBottom: true,
                            removeLeft: true,
                            removeRight: true,
                            child: NavigationBar(
                              height: height,
                              backgroundColor: backgroundColor,
                              elevation: 0,
                              indicatorColor: Colors.transparent,
                              indicatorShape: const RoundedRectangleBorder(),
                              overlayColor: const WidgetStatePropertyAll(
                                Colors.transparent,
                              ),
                              labelTextStyle: WidgetStateProperty.resolveWith(
                                (states) => TextStyle(
                                  color: states.contains(WidgetState.disabled)
                                      ? foregroundColor.withValues(alpha: 0.38)
                                      : selection.resolveForeground(
                                          foregroundColor,
                                          selected: states.contains(
                                            WidgetState.selected,
                                          ),
                                        ),
                                ),
                              ),
                              selectedIndex: _selectedIndex!,
                              onDestinationSelected: (index) {
                                if (items[index].enabled) onSelected(index);
                              },
                              destinations: [
                                for (final (index, item) in items.indexed)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: index == 0 ? 0 : itemSpacing / 2,
                                      right: index == items.length - 1
                                          ? 0
                                          : itemSpacing / 2,
                                    ),
                                    child: AnimatedContainer(
                                      duration: animationDuration,
                                      decoration: selection.decoration(
                                        foregroundColor,
                                        selected: _isSelected(index),
                                      ),
                                      child: DefaultTextStyle.merge(
                                        textAlign: TextAlign.center,
                                        child: NavigationDestination(
                                          enabled: item.enabled,
                                          icon: IconTheme(
                                            data: IconThemeData(
                                              color: item.enabled
                                                  ? foregroundColor
                                                  : foregroundColor.withValues(
                                                      alpha: 0.38,
                                                    ),
                                            ),
                                            child: item.icon == null
                                                ? const SizedBox.square(
                                                    dimension: 24,
                                                  )
                                                : Icon(item.icon),
                                          ),
                                          selectedIcon: IconTheme(
                                            data: IconThemeData(
                                              color: item.enabled
                                                  ? selection.resolveForeground(
                                                      foregroundColor,
                                                      selected: true,
                                                    )
                                                  : foregroundColor.withValues(
                                                      alpha: 0.38,
                                                    ),
                                            ),
                                            child:
                                                (item.selectedIcon ??
                                                        item.icon) ==
                                                    null
                                                ? const SizedBox.square(
                                                    dimension: 24,
                                                  )
                                                : Icon(
                                                    item.selectedIcon ??
                                                        item.icon,
                                                  ),
                                          ),
                                          label: item.label,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          : Padding(
              padding: EdgeInsets.only(
                top: position == BreakifyNavbarPosition.top ? topInset : 0,
                bottom: position == BreakifyNavbarPosition.bottom
                    ? bottomInset
                    : 0,
              ),
              child: SizedBox(
                height: height,
                child: Padding(
                  padding: padding,
                  // Lets the logo grow up to logoMaxHeight even when it is
                  // taller than the bar; the row stays centered and paints
                  // beyond the bar's edges without being clipped.
                  child: OverflowBox(
                    minHeight: 0,
                    maxHeight: position == BreakifyNavbarPosition.bottom
                        ? height
                        : (logoMaxHeight > height ? logoMaxHeight : height),
                    child: Row(
                      children: [
                        if (position != BreakifyNavbarPosition.bottom) ?logo,
                        if (desktop)
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                    key: const ValueKey(
                                      'breakify-navbar-horizontal-scroll',
                                    ),
                                    scrollDirection: Axis.horizontal,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        crossAxisAlignment:
                                            position ==
                                                BreakifyNavbarPosition.bottom
                                            ? CrossAxisAlignment.stretch
                                            : CrossAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < items.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              SizedBox(width: itemSpacing),
                                            _DesktopItem(
                                              item: items[i],
                                              selected: _isSelected(i),
                                              onSelected: () => onSelected(i),
                                              foregroundColor: foregroundColor,
                                              selection: selection,
                                              iconAboveLabel:
                                                  position ==
                                                  BreakifyNavbarPosition.bottom,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                            ),
                          )
                        else ...[
                          const Spacer(),
                          IconButton(
                            onPressed: onMenuPressed,
                            color: foregroundColor,
                            tooltip: menuOpen
                                ? localizations.closeButtonTooltip
                                : localizations.showMenuTooltip,
                            icon: AnimatedSwitcher(
                              duration: animationDuration,
                              transitionBuilder: (child, animation) =>
                                  RotationTransition(
                                    turns: Tween(
                                      begin: 0.75,
                                      end: 1.0,
                                    ).animate(animation),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  ),
                              child: Icon(
                                menuOpen ? closeIcon : menuIcon,
                                key: ValueKey(menuOpen),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _railItems() {
    final children = [
      for (var index = 0; index < items.length; index++)
        _RailItem(
          item: items[index],
          index: index,
          itemCount: items.length,
          selected: _selectedIndex == index,
          compact: compact,
          foregroundColor: foregroundColor,
          selection: selection,
          animationDuration: animationDuration,
          onSelected: () => onSelected(index),
        ),
    ];
    return compact
        ? _UniformHeightColumn(children: children)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
  }
}

class _UniformHeightColumn extends MultiChildRenderObjectWidget {
  const _UniformHeightColumn({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUniformHeightColumn();
}

class _RenderUniformHeightColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _UniformHeightParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _UniformHeightParentData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _UniformHeightParentData) {
      child.parentData = _UniformHeightParentData();
    }
  }

  double _maxChildHeight(double width, {required bool dry}) {
    var maxHeight = 0.0;
    var child = firstChild;
    while (child != null) {
      final height = dry
          ? child.getDryLayout(BoxConstraints.tightFor(width: width)).height
          : child.getMaxIntrinsicHeight(width);
      if (height > maxHeight) maxHeight = height;
      child = childAfter(child);
    }
    return maxHeight;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var width = 0.0;
    var child = firstChild;
    while (child != null) {
      final childWidth = child.getMinIntrinsicWidth(height);
      if (childWidth > width) width = childWidth;
      child = childAfter(child);
    }
    return width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    var child = firstChild;
    while (child != null) {
      final childWidth = child.getMaxIntrinsicWidth(height);
      if (childWidth > width) width = childWidth;
      child = childAfter(child);
    }
    return width;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _maxChildHeight(width, dry: false) * childCount;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _maxChildHeight(width, dry: false) * childCount;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    return constraints.constrain(
      Size(width, _maxChildHeight(width, dry: true) * childCount),
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final childConstraints = BoxConstraints.tightFor(width: width);
    var maxHeight = 0.0;
    var child = firstChild;
    while (child != null) {
      child.layout(childConstraints, parentUsesSize: true);
      if (child.size.height > maxHeight) maxHeight = child.size.height;
      child = childAfter(child);
    }

    var offset = 0.0;
    child = firstChild;
    while (child != null) {
      // Keep height unbounded so content changes invalidate the parent layout.
      child.layout(
        BoxConstraints(minWidth: width, maxWidth: width, minHeight: maxHeight),
        parentUsesSize: true,
      );
      final parentData = child.parentData! as _UniformHeightParentData;
      parentData.offset = Offset(0, offset);
      offset += maxHeight;
      child = parentData.nextSibling;
    }
    size = constraints.constrain(Size(width, offset));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

class _UniformHeightParentData extends ContainerBoxParentData<RenderBox> {}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.item,
    required this.index,
    required this.itemCount,
    required this.selected,
    required this.compact,
    required this.foregroundColor,
    required this.selection,
    required this.animationDuration,
    required this.onSelected,
  });

  final BreakifyNavbarItem item;
  final int index;
  final int itemCount;
  final bool selected;
  final bool compact;
  final Color foregroundColor;
  final BreakifyNavbarSelection selection;
  final Duration animationDuration;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final color = item.enabled
        ? selection.resolveForeground(foregroundColor, selected: selected)
        : foregroundColor.withValues(alpha: 0.38);
    final icon = selected ? item.selectedIcon ?? item.icon : item.icon;
    final iconWidget = icon == null
        ? const SizedBox.square(dimension: 24)
        : Icon(icon, color: color);
    final label = Text(
      item.label,
      textAlign: compact ? TextAlign.center : TextAlign.start,
      style: (Theme.of(context).textTheme.labelMedium ?? const TextStyle())
          .copyWith(color: color),
    );

    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        enabled: item.enabled,
        child: Stack(
          fit: compact ? StackFit.passthrough : StackFit.loose,
          children: [
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: item.enabled ? onSelected : null,
                borderRadius: selection.splashRadius,
                child: AnimatedContainer(
                  duration: animationDuration,
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: selection.decoration(
                    foregroundColor,
                    selected: selected,
                  ),
                  child: compact
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            iconWidget,
                            const SizedBox(height: 4),
                            label,
                          ],
                        )
                      : Row(
                          children: [
                            iconWidget,
                            const SizedBox(width: 12),
                            Expanded(child: label),
                          ],
                        ),
                ),
              ),
            ),
            if (!kIsWeb)
              Semantics(
                label: MaterialLocalizations.of(context)
                    .tabLabel(tabIndex: index + 1, tabCount: itemCount),
              ),
          ],
        ),
      ),
    );
  }
}

class _DesktopItem extends StatelessWidget {
  const _DesktopItem({
    required this.item,
    required this.selected,
    required this.onSelected,
    required this.foregroundColor,
    required this.selection,
    required this.iconAboveLabel,
  });

  final BreakifyNavbarItem item;
  final bool selected;
  final VoidCallback onSelected;
  final Color foregroundColor;
  final BreakifyNavbarSelection selection;
  final bool iconAboveLabel;

  @override
  Widget build(BuildContext context) {
    final filled = selection.type == BreakifyNavbarSelectionType.filled;
    final style = TextButton.styleFrom(
      backgroundColor: selected && filled
          ? selection.color ?? foregroundColor.withValues(alpha: 0.12)
          : null,
      foregroundColor: selection.resolveForeground(
        foregroundColor,
        selected: selected,
      ),
      disabledForegroundColor: foregroundColor.withValues(alpha: 0.38),
      alignment: iconAboveLabel ? Alignment.topCenter : null,
      padding: iconAboveLabel
          ? const EdgeInsets.symmetric(horizontal: 12)
          : null,
    );
    final onPressed = item.enabled ? onSelected : null;
    final icon = selected ? item.selectedIcon ?? item.icon : item.icon;

    Widget decorate(Widget button) =>
        selection.type == BreakifyNavbarSelectionType.underline
        ? DecoratedBox(
            decoration: selection.decoration(
              foregroundColor,
              selected: selected,
            )!,
            child: button,
          )
        : button;

    return Semantics(
      selected: selected,
      child: decorate(
        iconAboveLabel
            ? TextButton(
                style: style,
                onPressed: onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon == null)
                        const SizedBox.square(dimension: 24)
                      else
                        Icon(icon, size: 24, applyTextScaling: false),
                      const SizedBox(height: 4),
                      Text(item.label, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              )
            : icon == null
            ? TextButton(
                style: style,
                onPressed: onPressed,
                child: Text(item.label),
              )
            : TextButton.icon(
                style: style,
                onPressed: onPressed,
                icon: Icon(icon),
                label: Text(item.label),
              ),
      ),
    );
  }
}
