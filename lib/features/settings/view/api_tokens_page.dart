import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../viewmodel/api_tokens_cubit.dart';
import '../viewmodel/api_tokens_state.dart';
import '../widgets/states/settings_confirm_dialog.dart';
import '../widgets/states/settings_error_view.dart';
import '../widgets/states/settings_loading_view.dart';
import '../widgets/tokens/api_token_list_card.dart';
import '../widgets/tokens/token_input_bottom_sheet.dart';

/// Dedicated screen displaying all saved API tokens with AppBar add action
/// opening a modal bottom sheet.
class ApiTokensPage extends StatelessWidget {
  const ApiTokensPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ApiTokensCubit>(
      create: (_) => sl<ApiTokensCubit>()..loadTokens(),
      child: const _ApiTokensView(),
    );
  }
}

class _ApiTokensView extends StatelessWidget {
  const _ApiTokensView();

  Future<void> _openTokenBottomSheet(
    BuildContext context, {
    ApiTokenModel? existing,
  }) async {
    final result = await TokenInputBottomSheet.show(
      context,
      isUpdate: existing != null,
      initialTitle: existing?.title,
      initialToken: existing?.token,
    );
    if (result == null || !context.mounted) return;
    await context.read<ApiTokensCubit>().saveToken(
      id: existing?.id,
      title: result.title,
      token: result.token,
    );
  }

  Future<void> _copyToken(BuildContext context, ApiTokenModel token) async {
    await Clipboard.setData(ClipboardData(text: token.token));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }

  Future<void> _confirmDelete(BuildContext context, ApiTokenModel token) async {
    final confirmed = await SettingsConfirmDialog.show(
      context,
      title: AppStrings.deleteTokenTitle,
      message: AppStrings.deleteTokenMessage,
      confirmLabel: AppStrings.removeAction,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<ApiTokensCubit>().deleteToken(token.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocListener<ApiTokensCubit, ApiTokensState>(
      listenWhen: (prev, curr) =>
          curr.feedbackMessage != null &&
          curr.feedbackMessage != prev.feedbackMessage,
      listener: (context, state) {
        final message = state.feedbackMessage;
        if (message == null) return;
        AppTopMessage.show(
          context,
          message: message,
          isError: state.feedbackIsError,
        );
        context.read<ApiTokensCubit>().clearFeedback();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.savedTokensTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                AppStrings.savedTokensSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            AppButton.icon(
              icon: EvaIcons.plusCircleOutline,
              tooltip: AppStrings.addTokenAction,
              foregroundColor: colorScheme.primary,
              onPressed: () => _openTokenBottomSheet(context),
            ),
            const SizedBox(width: AppSizes.xs),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<ApiTokensCubit, ApiTokensState>(
            builder: (context, state) {
              final cubit = context.read<ApiTokensCubit>();

              if (state.isLoading || state.status == ApiTokensStatus.initial) {
                return const SettingsLoadingView();
              }

              if (state.hasError) {
                return SettingsErrorView(
                  message:
                      state.errorMessage ?? AppStrings.failedToLoadSettings,
                  onRetry: cubit.loadTokens,
                );
              }

              if (state.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: AppSizes.emptyStateIconSize + AppSizes.lg,
                          height: AppSizes.emptyStateIconSize + AppSizes.lg,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusLg,
                            ),
                          ),
                          child: Icon(
                            EvaIcons.shieldOffOutline,
                            size: AppSizes.emptyStateIconSize,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),
                        Text(
                          AppStrings.noTokensSavedTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          AppStrings.noTokensSavedDescription,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xl),
                        AppButton.filled(
                          label: AppStrings.addTokenAction,
                          icon: EvaIcons.plusCircleOutline,
                          onPressed: () => _openTokenBottomSheet(context),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: cubit.loadTokens,
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  itemCount: state.tokens.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.md),
                  itemBuilder: (context, index) {
                    final token = state.tokens[index];
                    return ApiTokenListCard(
                      token: token,
                      isBusy: state.isSubmitting,
                      onCopy: () => _copyToken(context, token),
                      onSetActive: () => cubit.setActiveToken(token.id),
                      onEdit: () =>
                          _openTokenBottomSheet(context, existing: token),
                      onDelete: () => _confirmDelete(context, token),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
