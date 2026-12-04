import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/shared/widgets/loader.dart';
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
    this.tooltip,
    this.foregroundColor,
    this.backgroundColor,
  }) : variant = AppButtonVariant.filled;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
    this.tooltip,
    this.foregroundColor,
    this.backgroundColor,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.icon({
    super.key,
    required IconData this.icon,
    required this.onPressed,
    required this.tooltip,
    this.isLoading = false,
    this.foregroundColor,
    this.backgroundColor,
  }) : variant = AppButtonVariant.icon,
       label = '',
       isExpanded = false;

  final AppButtonVariant variant;
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isExpanded;
  final String? tooltip;
  final Color? foregroundColor;
  final Color? backgroundColor;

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
                const SizedBox(width: AppSizes.sm),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final Widget button;
    if (variant == AppButtonVariant.outlined) {
      button = OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.minTapTarget),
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
          minimumSize: const Size(0, AppSizes.minTapTarget),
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
