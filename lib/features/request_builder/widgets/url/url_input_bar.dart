import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/app_text_field.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import 'method_selector.dart';

/// Modern request composer card with selectable HTTP method chips, full-width
/// URL input, and prominent Send Request action button.
class UrlInputBar extends StatelessWidget {
  const UrlInputBar({
    super.key,
    required this.method,
    required this.url,
    required this.urlError,
    required this.onMethodChanged,
    required this.onUrlChanged,
    required this.onSend,
    this.enabledHeaderCount = 0,
    this.attachAuthToken = false,
    this.onHeadersChipTap,
    this.onAuthChipTap,
  });

  final HttpMethodType method;
  final String url;
  final String? urlError;
  final ValueChanged<HttpMethodType> onMethodChanged;
  final ValueChanged<String> onUrlChanged;
  final VoidCallback onSend;
  final int enabledHeaderCount;
  final bool attachAuthToken;
  final VoidCallback? onHeadersChipTap;
  final VoidCallback? onAuthChipTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MethodSelector(selectedMethod: method, onChanged: onMethodChanged),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            value: url,
            hint: AppStrings.urlHint,
            errorText: urlError,
            prefixIcon: EvaIcons.globe2Outline,
            monospace: true,
            showClearButton: true,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.send,
            onChanged: onUrlChanged,
            onSubmitted: (_) => onSend(),
          ),
          const SizedBox(height: AppSizes.md),
          AppButton.filled(
            label: AppStrings.sendRequest,
            icon: EvaIcons.paperPlaneOutline,
            tooltip: AppStrings.sendRequestTooltip,
            isExpanded: true,
            onPressed: onSend,
          ),
        ],
      ),
    );
  }
}
