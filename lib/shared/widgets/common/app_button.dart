import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/shared/widgets/feedback/loader.dart';
import 'package:flutter/material.dart';

/// Button variants supported by [AppButton].
enum AppButtonVariant { filled, outlined, icon }

/// Reusable Material 3 button with filled, outlined, and icon variants.
class AppButton extends StatelessWidget {
  const AppButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
    this.isCompact = false,
    this.tooltip,
    this.foregroundColor,
    this.backgroundColor,
    this.padding,
  }) : variant = AppButtonVariant.filled;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
    this.isCompact = false,
    this.tooltip,
    this.foregroundColor,
    this.backgroundColor,
    this.padding,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.icon({
    super.key,
    required IconData this.icon,
    required this.onPressed,
    required this.tooltip,
    this.isLoading = false,
    this.foregroundColor,
    this.backgroundColor,
    this.padding,
  }) : variant = AppButtonVariant.icon,
       label = '',
       isExpanded = false,
       isCompact = false;

  final AppButtonVariant variant;
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isExpanded;
  final bool isCompact;
  final String? tooltip;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final colorScheme = Theme.of(context).colorScheme;

    if (variant == AppButtonVariant.icon) {
      final button = IconButton(
        onPressed: effectiveOnPressed,
        tooltip: tooltip,
        constraints: const BoxConstraints(
          minWidth: AppSizes.minTapTarget,
          minHeight: AppSizes.minTapTarget,
        ),
        style: backgroundColor != null
            ? IconButton.styleFrom(
                backgroundColor: backgroundColor,
                foregroundColor: foregroundColor,
              )
            : IconButton.styleFrom(foregroundColor: foregroundColor),
        icon: isLoading
            ? AppLoader.small(color: foregroundColor)
            : Icon(icon, size: AppSizes.iconMd),
      );
      return Semantics(button: true, label: tooltip, child: button);
    }

    final theme = Theme.of(context);
    final effectivePadding =
        padding ??
        (isCompact
            ? const EdgeInsets.symmetric(horizontal: AppSizes.md)
            : null);
    final buttonMinHeight = isCompact ? 40.0 : AppSizes.minTapTarget;
    final compactTextStyle = isCompact
        ? theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)
        : null;

    final child = isLoading
        ? AppLoader.small(
            color: variant == AppButtonVariant.filled
                ? colorScheme.onPrimary
                : colorScheme.primary,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconSm),
                SizedBox(width: isCompact ? AppSizes.xs : AppSizes.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final Widget button;
    if (variant == AppButtonVariant.outlined) {
      button = OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, buttonMinHeight),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: effectivePadding,
          textStyle: compactTextStyle,
          foregroundColor: foregroundColor,
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
        ),
        child: child,
      );
    } else {
      button = FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, buttonMinHeight),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: effectivePadding,
          textStyle: compactTextStyle,
          foregroundColor: foregroundColor,
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
        ),
        child: child,
      );
    }

    final wrapped = tooltip != null
        ? Tooltip(message: tooltip!, child: button)
        : button;

    if (isExpanded) {
      return SizedBox(width: double.infinity, child: wrapped);
    }
    return wrapped;
  }
}
