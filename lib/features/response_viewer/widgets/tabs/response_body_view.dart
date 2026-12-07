import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../viewmodel/response_viewer_state.dart';
import '../states/response_empty_view.dart';
import '../summary/response_action_bar.dart';

/// Displays response payloads with Pretty/Raw toggling, binary notices, and copy.
class ResponseBodyView extends StatelessWidget {
  const ResponseBodyView({
    super.key,
    required this.response,
    required this.displayBody,
    required this.bodyViewMode,
    required this.onBodyViewModeChanged,
  });

  final ResponseModel response;
  final String displayBody;
  final BodyViewMode bodyViewMode;
  final ValueChanged<BodyViewMode> onBodyViewModeChanged;

  @override
  Widget build(BuildContext context) {
    if (response.isBinary) {
      return _BinaryResponseNotice(response: response);
    }

    if (response.isEmptyBody) {
      return const ResponseEmptyView(
        title: AppStrings.emptyBodyTitle,
        subtitle: AppStrings.emptyBodySubtitle,
        icon: EvaIcons.fileOutline,
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResponseActionBar(
          copyLabel: AppStrings.copyBody,
          bodyViewMode: bodyViewMode,
          onBodyViewModeChanged: onBodyViewModeChanged,
          onCopy: () => _copyBody(context),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.lg,
              0,
              AppSizes.lg,
              AppSizes.lg,
            ),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                minHeight: AppSizes.bodyViewerMinHeight,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: colorScheme.outlineVariant,
                  width: AppSizes.borderThin,
                ),
              ),
              child: _ResponseBodyScroller(
                displayBody: displayBody,
                textStyle: AppTextTheme.monospace(theme.textTheme.bodySmall),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copyBody(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: displayBody));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }
}

class _ResponseBodyScroller extends StatefulWidget {
  const _ResponseBodyScroller({
    required this.displayBody,
    required this.textStyle,
  });

  final String displayBody;
  final TextStyle? textStyle;

  @override
  State<_ResponseBodyScroller> createState() => _ResponseBodyScrollerState();
}

class _ResponseBodyScrollerState extends State<_ResponseBodyScroller> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(AppSizes.md),
        child: SelectableText(widget.displayBody, style: widget.textStyle),
      ),
    );
  }
}

class _BinaryResponseNotice extends StatelessWidget {
  const _BinaryResponseNotice({required this.response});

  final ResponseModel response;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  EvaIcons.fileOutline,
                  size: AppSizes.emptyStateIconSize,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: AppSizes.md),
                Text(
                  AppStrings.binaryBodyTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  AppStrings.binaryBodySubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                Text(
                  '${AppStrings.contentTypeLabel}: '
                  '${response.contentType ?? AppStrings.unknownValue}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  '${AppStrings.sizeLabel}: ${response.formattedSize}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
