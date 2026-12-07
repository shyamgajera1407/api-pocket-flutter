import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../viewmodel/response_cookie.dart';
import '../states/response_empty_view.dart';

/// Displays parsed `Set-Cookie` items with masked values by default.
class ResponseCookiesView extends StatelessWidget {
  const ResponseCookiesView({super.key, required this.cookies});

  final List<ResponseCookie> cookies;

  @override
  Widget build(BuildContext context) {
    if (cookies.isEmpty) {
      return const ResponseEmptyView(
        title: AppStrings.emptyCookiesTitle,
        subtitle: AppStrings.emptyCookiesSubtitle,
        icon: EvaIcons.shieldOutline,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSizes.lg),
      itemCount: cookies.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
      itemBuilder: (context, index) => _CookieCard(cookie: cookies[index]),
    );
  }
}

class _CookieCard extends StatefulWidget {
  const _CookieCard({required this.cookie});

  final ResponseCookie cookie;

  @override
  State<_CookieCard> createState() => _CookieCardState();
}

class _CookieCardState extends State<_CookieCard> {
  static const String _maskedValue = '••••••••••••';
  bool _isRevealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cookie = widget.cookie;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.md,
          AppSizes.sm,
          AppSizes.xs,
          AppSizes.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    cookie.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                AppButton.icon(
                  icon: _isRevealed
                      ? EvaIcons.eyeOffOutline
                      : EvaIcons.eyeOutline,
                  tooltip: _isRevealed
                      ? AppStrings.hideCookieValueTooltip
                      : AppStrings.showCookieValueTooltip,
                  onPressed: () => setState(() => _isRevealed = !_isRevealed),
                ),
                AppButton.icon(
                  icon: EvaIcons.copyOutline,
                  tooltip: AppStrings.copyCookieTooltip,
                  onPressed: () => _copyValue(context, cookie.value),
                ),
              ],
            ),
            SelectableText(
              _isRevealed ? cookie.value : _maskedValue,
              style: AppTextTheme.monospace(theme.textTheme.bodySmall),
            ),
            if (cookie.domain != null ||
                cookie.path != null ||
                cookie.expires != null ||
                cookie.isSecure ||
                cookie.isHttpOnly) ...[
              const SizedBox(height: AppSizes.sm),
              Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.xs,
                children: [
                  if (cookie.domain != null)
                    _AttributeBadge(
                      label:
                          '${AppStrings.cookieDomainLabel}: ${cookie.domain}',
                    ),
                  if (cookie.path != null)
                    _AttributeBadge(
                      label: '${AppStrings.cookiePathLabel}: ${cookie.path}',
                    ),
                  if (cookie.expires != null)
                    _AttributeBadge(
                      label:
                          '${AppStrings.cookieExpiresLabel}: ${cookie.expires}',
                    ),
                  if (cookie.isSecure)
                    const _AttributeBadge(
                      label: AppStrings.cookieSecureChip,
                      highlighted: true,
                    ),
                  if (cookie.isHttpOnly)
                    const _AttributeBadge(
                      label: AppStrings.cookieHttpOnlyChip,
                      highlighted: true,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _copyValue(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }
}

class _AttributeBadge extends StatelessWidget {
  const _AttributeBadge({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: highlighted
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
