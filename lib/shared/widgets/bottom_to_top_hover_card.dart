import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wraps a card or tile to display an interactive bottom-to-top fill sweep
/// and subtle upward lift when long-pressed on touch screens or hovered with a
/// pointer.
class BottomToTopHoverEffect extends StatefulWidget {
  const BottomToTopHoverEffect({
    super.key,
    required this.child,
    this.accentColor,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppSizes.radiusLg),
    ),
    this.enabled = true,
    this.enableLift = true,
    this.enableHaptics = true,
  });

  final Widget child;
  final Color? accentColor;
  final BorderRadius borderRadius;
  final bool enabled;
  final bool enableLift;
  final bool enableHaptics;

  @override
  State<BottomToTopHoverEffect> createState() => _BottomToTopHoverEffectState();
}

class _BottomToTopHoverEffectState extends State<BottomToTopHoverEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  bool _isHovered = false;
  bool _isLongPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void didUpdateWidget(covariant BottomToTopHoverEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && (_isHovered || _isLongPressed)) {
      _isHovered = false;
      _isLongPressed = false;
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimation() {
    if (!widget.enabled) return;
    if (_isHovered || _isLongPressed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _onLongPressStart(LongPressStartDetails _) {
    if (!widget.enabled) return;
    if (!_isLongPressed && widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    _isLongPressed = true;
    _syncAnimation();
  }

  void _onLongPressEnd(LongPressEndDetails _) {
    if (!_isLongPressed) return;
    _isLongPressed = false;
    _syncAnimation();
  }

  void _onLongPressCancel() {
    if (!_isLongPressed) return;
    _isLongPressed = false;
    _syncAnimation();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = widget.accentColor ?? colorScheme.primary;

    return MouseRegion(
      onEnter: (_) {
        if (!widget.enabled) return;
        _isHovered = true;
        _syncAnimation();
      },
      onExit: (_) {
        if (!_isHovered) return;
        _isHovered = false;
        _syncAnimation();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPressStart: _onLongPressStart,
        onLongPressEnd: _onLongPressEnd,
        onLongPressCancel: _onLongPressCancel,
        child: AnimatedBuilder(
          animation: _progress,
          builder: (context, child) {
            final t = _progress.value;
            return Transform.translate(
              offset: widget.enableLift ? Offset(0, -2.5 * t) : Offset.zero,
              child: ClipRRect(
                borderRadius: widget.borderRadius,
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    child!,
                    if (t > 0)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              widthFactor: 1,
                              heightFactor: t.clamp(0.0, 1.0),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      accent.withValues(alpha: 0.18 * t),
                                      accent.withValues(alpha: 0.06 * t),
                                      accent.withValues(alpha: 0.0),
                                    ],
                                    stops: const [0.0, 0.72, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (t > 0)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: widget.borderRadius,
                              border: Border.all(
                                color: accent.withValues(alpha: 0.48 * t),
                                width: 1.25,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
