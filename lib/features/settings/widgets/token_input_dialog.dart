import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Modal dialog for entering or replacing the saved API Bearer token.
///
/// Validates empty input and keeps the entered value obscured by default with
/// a show/hide visibility toggle.
class TokenInputDialog extends StatefulWidget {
  const TokenInputDialog({super.key, required this.isUpdate});

  final bool isUpdate;

  /// Shows the token entry dialog and resolves to the trimmed token, or null
  /// when dismissed.
  static Future<String?> show(BuildContext context, {required bool isUpdate}) {
    return showDialog<String>(
      context: context,
      builder: (_) => TokenInputDialog(isUpdate: isUpdate),
    );
  }

  @override
  State<TokenInputDialog> createState() => _TokenInputDialogState();
}

class _TokenInputDialogState extends State<TokenInputDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _obscureToken = true;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _errorText = AppStrings.tokenEmptyError;
      });
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.bodyMedium;

    return AlertDialog(
      title: Text(
        widget.isUpdate
            ? AppStrings.updateTokenDialogTitle
            : AppStrings.addTokenDialogTitle,
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: _obscureToken,
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: TextInputAction.done,
        style: AppTextTheme.monospace(baseStyle),
        onChanged: (_) {
          if (_errorText != null) {
            setState(() {
              _errorText = null;
            });
          }
        },
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: AppStrings.tokenInputLabel,
          hintText: AppStrings.tokenInputHint,
          errorText: _errorText,
          prefixIcon: const Icon(EvaIcons.lockOutline, size: AppSizes.iconMd),
          suffixIcon: IconButton(
            tooltip: _obscureToken
                ? AppStrings.showTokenTooltip
                : AppStrings.hideTokenTooltip,
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTapTarget,
              minHeight: AppSizes.minTapTarget,
            ),
            icon: Icon(
              _obscureToken ? EvaIcons.eyeOutline : EvaIcons.eyeOffOutline,
              size: AppSizes.iconMd,
            ),
            onPressed: () {
              setState(() {
                _obscureToken = !_obscureToken;
              });
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(AppStrings.saveAction),
        ),
      ],
    );
  }
}
