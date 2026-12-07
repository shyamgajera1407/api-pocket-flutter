import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/token_form_result.dart';

/// Modal bottom sheet for adding or updating a titled API Bearer token.
///
/// Validates both title and token fields and keeps the entered token value
/// obscured by default with a show/hide visibility toggle.
class TokenInputBottomSheet extends StatefulWidget {
  const TokenInputBottomSheet({
    super.key,
    required this.isUpdate,
    this.initialTitle,
    this.initialToken,
  });

  final bool isUpdate;
  final String? initialTitle;
  final String? initialToken;

  /// Opens the modal bottom sheet and resolves to a [TokenFormResult] or null
  /// when dismissed.
  static Future<TokenFormResult?> show(
    BuildContext context, {
    bool isUpdate = false,
    String? initialTitle,
    String? initialToken,
  }) {
    return showModalBottomSheet<TokenFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg * 1.5),
        ),
      ),
      builder: (_) => TokenInputBottomSheet(
        isUpdate: isUpdate,
        initialTitle: initialTitle,
        initialToken: initialToken,
      ),
    );
  }

  @override
  State<TokenInputBottomSheet> createState() => _TokenInputBottomSheetState();
}

class _TokenInputBottomSheetState extends State<TokenInputBottomSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _tokenController;
  bool _obscureToken = true;
  String? _titleError;
  String? _tokenError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _tokenController = TextEditingController(text: widget.initialToken ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmedTitle = _titleController.text.trim();
    final trimmedToken = _tokenController.text.trim();

    String? nextTitleError;
    String? nextTokenError;
    if (trimmedTitle.isEmpty) {
      nextTitleError = AppStrings.tokenTitleEmptyError;
    }
    if (trimmedToken.isEmpty) {
      nextTokenError = AppStrings.tokenEmptyError;
    }

    if (nextTitleError != null || nextTokenError != null) {
      setState(() {
        _titleError = nextTitleError;
        _tokenError = nextTokenError;
      });
      return;
    }

    Navigator.of(context)
        .pop(TokenFormResult(title: trimmedTitle, token: trimmedToken));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.xs,
        AppSizes.lg,
        bottomInset + AppSizes.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.homeAppIconBox,
                height: AppSizes.homeAppIconBox,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(
                  EvaIcons.shieldOutline,
                  size: AppSizes.iconMd,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isUpdate
                          ? AppStrings.updateTokenDialogTitle
                          : AppStrings.addTokenDialogTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSizes.xxs),
                    Text(
                      AppStrings.tokenBottomSheetSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppStrings.cancelAction,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  EvaIcons.closeCircleOutline,
                  size: AppSizes.iconMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          TextField(
            key: const ValueKey('token_title_field'),
            controller: _titleController,
            autofocus: !widget.isUpdate,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_titleError != null) {
                setState(() => _titleError = null);
              }
            },
            decoration: InputDecoration(
              labelText: AppStrings.tokenTitleLabel,
              hintText: AppStrings.tokenTitleHint,
              errorText: _titleError,
              prefixIcon: const Icon(
                EvaIcons.bookmarkOutline,
                size: AppSizes.iconMd,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),
          TextField(
            key: const ValueKey('token_value_field'),
            controller: _tokenController,
            obscureText: _obscureToken,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            style: AppTextTheme.monospace(theme.textTheme.bodyMedium),
            onChanged: (_) {
              if (_tokenError != null) {
                setState(() => _tokenError = null);
              }
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: AppStrings.tokenInputLabel,
              hintText: AppStrings.tokenInputHint,
              errorText: _tokenError,
              prefixIcon: const Icon(
                EvaIcons.lockOutline,
                size: AppSizes.iconMd,
              ),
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
          const SizedBox(height: AppSizes.xl),
          Row(
            children: [
              Expanded(
                child: AppButton.outlined(
                  label: AppStrings.cancelAction,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: AppButton.filled(
                  label: AppStrings.saveAction,
                  icon: EvaIcons.checkmarkCircle2Outline,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
