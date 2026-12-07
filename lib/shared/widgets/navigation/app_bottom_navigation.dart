import 'dart:math' as math;
import 'dart:ui';

import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared floating liquid-glass bottom navigation bar with a centered curved
/// contour and horizontal swipe navigation across top-level destinations:
/// Home (0), History (1), and Settings (2).
class AppBottomNavigation extends StatefulWidget {
  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.pageProgress,
  });

  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  /// Optional continuous page position (e.g., from a [PageController]) used to
  /// synchronize the pill indicator with screen swipes in real time.
  final ValueListenable<double>? pageProgress;

  static void navigateToTab(
    BuildContext context,
    int index, {
    required int currentIndex,
  }) {
    if (index == currentIndex) return;
    final route = switch (index) {
      0 => AppRoutes.home,
      1 => AppRoutes.history,
      2 => AppRoutes.settings,
      _ => null,
    };
    if (route == null) return;
    context.go(route);
  }

  @override
  State<AppBottomNavigation> createState() => _AppBottomNavigationState();
}

class _AppBottomNavigationState extends State<AppBottomNavigation> {
  static const List<_NavDestination> _destinations = [
    _NavDestination(
      icon: EvaIcons.homeOutline,
      selectedIcon: EvaIcons.home,
      label: AppStrings.navHome,
    ),
    _NavDestination(
      icon: EvaIcons.clockOutline,
      selectedIcon: EvaIcons.clock,
      label: AppStrings.navHistory,
    ),
    _NavDestination(
      icon: EvaIcons.settingsOutline,
      selectedIcon: EvaIcons.settings,
      label: AppStrings.navSettings,
    ),
  ];

  static const double _swipeVelocityThreshold = 180;
  static const double _swipeSlotFractionThreshold = 0.28;

  bool _isDragging = false;
  double? _dragPosition;
  double _dragTotalDx = 0;

  int get _activeIndex =>
      widget.selectedIndex.clamp(0, _destinations.length - 1);

  void _selectTab(int index) {
    final target = index.clamp(0, _destinations.length - 1);
    if (widget.onDestinationSelected != null) {
      widget.onDestinationSelected!(target);
      return;
    }
    AppBottomNavigation.navigateToTab(
      context,
      target,
      currentIndex: widget.selectedIndex,
    );
  }

  void _handleDragStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
      _dragTotalDx = 0;
      _dragPosition = _activeIndex.toDouble();
    });
  }

  void _handleDragUpdate(DragUpdateDetails details, double slotWidth) {
    if (slotWidth <= 0) return;
    final maxIndex = (_destinations.length - 1).toDouble();
    setState(() {
      _dragTotalDx += details.delta.dx;
      final current = _dragPosition ?? _activeIndex.toDouble();
      _dragPosition = (current + details.delta.dx / slotWidth).clamp(
        0.0,
        maxIndex,
      );
    });
  }

  void _handleDragEnd(DragEndDetails details, double slotWidth) {
    final maxIndex = _destinations.length - 1;
    final velocity = details.primaryVelocity ?? 0;
    final current = _activeIndex;
    final dragPos = _dragPosition ?? current.toDouble();

    int target = current;
    if (velocity > _swipeVelocityThreshold) {
      target = (current + 1).clamp(0, maxIndex);
    } else if (velocity < -_swipeVelocityThreshold) {
      target = (current - 1).clamp(0, maxIndex);
    } else if (slotWidth > 0 &&
        _dragTotalDx.abs() >= slotWidth * _swipeSlotFractionThreshold) {
      target = (_dragTotalDx > 0 ? current + 1 : current - 1).clamp(
        0,
        maxIndex,
      );
    } else {
      target = dragPos.round().clamp(0, maxIndex);
    }

    setState(() {
      _isDragging = false;
      _dragPosition = null;
      _dragTotalDx = 0;
    });

    if (target != current) {
      _selectTab(target);
    }
  }

  void _handleDragCancel() {
    if (!_isDragging) return;
    setState(() {
      _isDragging = false;
      _dragPosition = null;
      _dragTotalDx = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pageProgress = widget.pageProgress;
    if (pageProgress != null) {
      return ValueListenableBuilder<double>(
        valueListenable: pageProgress,
        builder: (context, progress, _) => _buildNavBar(context, progress),
      );
    }
    return _buildNavBar(context, _activeIndex.toDouble());
  }

  Widget _buildNavBar(BuildContext context, double externalPosition) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final maxIndex = (_destinations.length - 1).toDouble();
    final isTrackingExternal = !_isDragging && widget.pageProgress != null;
    final displayPosition = _isDragging
        ? (_dragPosition ?? _activeIndex.toDouble())
        : externalPosition.clamp(0.0, maxIndex);
    final highlightedIndex = displayPosition.round().clamp(
      0,
      _destinations.length - 1,
    );

    final glassTopColor = isDark
        ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.72)
        : colorScheme.surface.withValues(alpha: 0.80);
    final glassBottomColor = isDark
        ? colorScheme.surface.withValues(alpha: 0.58)
        : colorScheme.primaryContainer.withValues(alpha: 0.30);
    final borderHighlightColor = isDark
        ? colorScheme.onSurface.withValues(alpha: 0.24)
        : colorScheme.surface.withValues(alpha: 0.96);
    final borderAccentColor = isDark
        ? colorScheme.primary.withValues(alpha: 0.34)
        : colorScheme.primary.withValues(alpha: 0.24);
    final shadowColor = colorScheme.shadow.withValues(
      alpha: isDark ? 0.38 : 0.14,
    );

    const totalHeight =
        AppSizes.floatingNavBodyHeight + AppSizes.floatingNavCenterCurveHeight;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSizes.lg,
          0,
          AppSizes.lg,
          AppSizes.md,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.floatingNavMaxWidth,
          ),
          child: SizedBox(
            key: const ValueKey('app_bottom_navigation_glass'),
            width: double.infinity,
            height: totalHeight,
            child: CustomPaint(
              painter: _LiquidGlassBorderPainter(
                curveHeight: AppSizes.floatingNavCenterCurveHeight,
                shadowColor: shadowColor,
                borderHighlightColor: borderHighlightColor,
                borderAccentColor: borderAccentColor,
              ),
              child: ClipPath(
                clipper: const _CurvedCenterGlassClipper(
                  curveHeight: AppSizes.floatingNavCenterCurveHeight,
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [glassTopColor, glassBottomColor],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.xs + AppSizes.xxs,
                        AppSizes.floatingNavCenterCurveHeight +
                            AppSizes.xs +
                            AppSizes.xxs,
                        AppSizes.xs + AppSizes.xxs,
                        AppSizes.xs + AppSizes.xxs,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final slotWidth =
                              constraints.maxWidth / _destinations.length;
                          final alignmentX = _destinations.length > 1
                              ? -1.0 +
                                    (displayPosition * 2.0) /
                                        (_destinations.length - 1)
                              : 0.0;

                          return GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragStart: _handleDragStart,
                            onHorizontalDragUpdate: (details) =>
                                _handleDragUpdate(details, slotWidth),
                            onHorizontalDragEnd: (details) =>
                                _handleDragEnd(details, slotWidth),
                            onHorizontalDragCancel: _handleDragCancel,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: AnimatedAlign(
                                    duration:
                                        (_isDragging || isTrackingExternal)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 280),
                                    curve: Curves.easeOutCubic,
                                    alignment: Alignment(alignmentX, 0),
                                    child: AnimatedScale(
                                      scale: _isDragging ? 1.04 : 1.0,
                                      duration: const Duration(
                                        milliseconds: 140,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: SizedBox(
                                        width: slotWidth,
                                        height: double.infinity,
                                        child: DecoratedBox(
                                          key: const ValueKey(
                                            'app_bottom_nav_liquid_indicator',
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radiusFull,
                                            ),
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                colorScheme.primary.withValues(
                                                  alpha: isDark ? 0.30 : 0.16,
                                                ),
                                                colorScheme.primaryContainer
                                                    .withValues(
                                                      alpha: isDark
                                                          ? 0.44
                                                          : 0.62,
                                                    ),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: colorScheme.primary
                                                  .withValues(
                                                    alpha: isDark ? 0.42 : 0.24,
                                                  ),
                                              width: AppSizes.borderThin,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Material(
                                  type: MaterialType.transparency,
                                  child: Row(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _destinations.length;
                                        i++
                                      )
                                        Expanded(
                                          child: _LiquidGlassNavItem(
                                            destination: _destinations[i],
                                            isSelected: i == highlightedIndex,
                                            onTap: () => _selectTab(i),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _LiquidGlassNavItem extends StatelessWidget {
  const _LiquidGlassNavItem({
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark
        ? colorScheme.onPrimaryContainer
        : colorScheme.primary;
    final foregroundColor = isSelected
        ? activeColor
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        splashColor: colorScheme.primary.withValues(alpha: 0.10),
        highlightColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    isSelected ? destination.selectedIcon : destination.icon,
                    size: AppSizes.iconMd,
                    color: foregroundColor,
                  ),
                ),
                const SizedBox(height: AppSizes.xxs),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foregroundColor,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Path _buildCurvedCenterGlassPath(Size size, double curveHeight) {
  final bodyHeight = math.max(0.0, size.height - curveHeight);
  final radius = bodyHeight / 2;
  final centerX = size.width / 2;
  final maxArchHalf = math.max(12.0, centerX - radius - 4);
  final archHalfWidth = math.min(maxArchHalf, size.width * 0.22);

  return Path()
    ..moveTo(radius, curveHeight)
    ..lineTo(centerX - archHalfWidth, curveHeight)
    ..cubicTo(
      centerX - archHalfWidth * 0.55,
      curveHeight,
      centerX - archHalfWidth * 0.45,
      0,
      centerX,
      0,
    )
    ..cubicTo(
      centerX + archHalfWidth * 0.45,
      0,
      centerX + archHalfWidth * 0.55,
      curveHeight,
      centerX + archHalfWidth,
      curveHeight,
    )
    ..lineTo(size.width - radius, curveHeight)
    ..arcToPoint(
      Offset(size.width - radius, size.height),
      radius: Radius.circular(radius),
    )
    ..lineTo(radius, size.height)
    ..arcToPoint(Offset(radius, curveHeight), radius: Radius.circular(radius))
    ..close();
}

class _CurvedCenterGlassClipper extends CustomClipper<Path> {
  const _CurvedCenterGlassClipper({required this.curveHeight});

  final double curveHeight;

  @override
  Path getClip(Size size) => _buildCurvedCenterGlassPath(size, curveHeight);

  @override
  bool shouldReclip(covariant _CurvedCenterGlassClipper oldClipper) {
    return oldClipper.curveHeight != curveHeight;
  }
}

class _LiquidGlassBorderPainter extends CustomPainter {
  const _LiquidGlassBorderPainter({
    required this.curveHeight,
    required this.shadowColor,
    required this.borderHighlightColor,
    required this.borderAccentColor,
  });

  final double curveHeight;
  final Color shadowColor;
  final Color borderHighlightColor;
  final Color borderAccentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildCurvedCenterGlassPath(size, curveHeight);

    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.save();
    canvas.translate(0, 6);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    final rect = Offset.zero & size;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [borderHighlightColor, borderAccentColor],
      ).createShader(rect);

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBorderPainter oldDelegate) {
    return oldDelegate.curveHeight != curveHeight ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.borderHighlightColor != borderHighlightColor ||
        oldDelegate.borderAccentColor != borderAccentColor;
  }
}
