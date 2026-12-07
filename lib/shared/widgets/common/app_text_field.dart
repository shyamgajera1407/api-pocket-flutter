import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Reusable text field supporting monospace mode, inline errors, and clear action.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.value,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
    this.monospace = false,
    this.showClearButton = false,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final String? value;
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? minLines;
  final bool monospace;
  final bool showClearButton;
  final bool enabled;
  final bool readOnly;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.value ?? '');
    }
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null &&
        widget.value != null &&
        widget.value != _effectiveController.text) {
      final newText = widget.value!;
      _effectiveController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.bodyMedium;
    final textStyle = widget.monospace
        ? AppTextTheme.monospace(baseStyle)
        : baseStyle;

    Widget? resolvedSuffix = widget.suffixIcon;
    if (resolvedSuffix == null &&
        widget.showClearButton &&
        widget.enabled &&
        !widget.readOnly) {
      resolvedSuffix = ValueListenableBuilder<TextEditingValue>(
        valueListenable: _effectiveController,
        builder: (context, textValue, _) {
          if (textValue.text.isEmpty) {
            return const SizedBox.shrink();
          }
          return IconButton(
            tooltip: AppStrings.clearTextTooltip,
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTapTarget,
              minHeight: AppSizes.minTapTarget,
            ),
            icon: const Icon(
              EvaIcons.closeCircleOutline,
              size: AppSizes.iconMd,
            ),
            onPressed: () {
              _effectiveController.clear();
              widget.onChanged?.call('');
            },
          );
        },
      );
    }

    return TextField(
      controller: _effectiveController,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      style: textStyle,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.errorText,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.md,
        ),
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, size: AppSizes.iconMd)
            : null,
        suffixIcon: resolvedSuffix,
      ),
    );
  }
}
