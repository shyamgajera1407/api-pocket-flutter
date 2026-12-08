import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/core/theme/theme_cubit.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../viewmodel/settings_cubit.dart';
import '../viewmodel/settings_state.dart';
import '../widgets/common/settings_app_bar.dart';
import '../widgets/common/settings_overview_card.dart';
import '../widgets/guide/app_guide_section.dart';
import '../widgets/sections/about_section.dart';
import '../widgets/sections/app_preferences_section.dart';
import '../widgets/sections/appearance_section.dart';
import '../widgets/states/settings_confirm_dialog.dart';
import '../widgets/states/settings_error_view.dart';
import '../widgets/states/settings_loading_view.dart';
import '../widgets/tokens/api_token_section.dart';
import '../widgets/tokens/token_input_bottom_sheet.dart';

/// Settings screen for appearance, secure API token management, preferences,
/// and application details.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.showBottomNavigation = true});

  final bool showBottomNavigation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (_) => sl<SettingsCubit>()..loadSettings(),
      child: _SettingsView(showBottomNavigation: showBottomNavigation),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView({required this.showBottomNavigation});

  final bool showBottomNavigation;

  void _syncGlobalTheme(BuildContext context, ThemeMode mode) {
    try {
      context.read<ThemeCubit>().setThemeMode(mode);
    } catch (_) {
      // Standalone widget tests may mount SettingsPage without ThemeCubit.
    }
  }

  Future<void> _openTokenBottomSheet(BuildContext context) async {
    final result = await TokenInputBottomSheet.show(context);
    if (result == null || !context.mounted) return;
    await context.read<SettingsCubit>().saveNamedToken(
      title: result.title,
      token: result.token,
    );
  }

  Future<void> _openAllTokens(BuildContext context) async {
    await context.push(AppRoutes.apiTokens);
    if (!context.mounted) return;
    await context.read<SettingsCubit>().refresh();
  }

  Future<void> _confirmRemoveToken(BuildContext context) async {
    final confirmed = await SettingsConfirmDialog.show(
      context,
      title: AppStrings.deleteTokenTitle,
      message: AppStrings.deleteTokenMessage,
      confirmLabel: AppStrings.removeAction,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<SettingsCubit>().deleteToken();
  }

  Future<void> _confirmClearHistory(BuildContext context) async {
    final confirmed = await SettingsConfirmDialog.show(
      context,
      title: AppStrings.clearAllHistoryTitle,
      message: AppStrings.clearHistorySettingsMessage,
      confirmLabel: AppStrings.clearAction,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<SettingsCubit>().clearHistory();
  }

  Future<void> _confirmResetPreferences(BuildContext context) async {
    final confirmed = await SettingsConfirmDialog.show(
      context,
      title: AppStrings.resetPreferencesDialogTitle,
      message: AppStrings.resetPreferencesDialogMessage,
      confirmLabel: AppStrings.resetAction,
      isDestructive: false,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<SettingsCubit>().resetPreferences();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsCubit, SettingsState>(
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
            context.read<SettingsCubit>().clearFeedback();
          },
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (prev, curr) =>
              prev.status == SettingsStatus.loaded &&
              curr.status == SettingsStatus.loaded &&
              prev.themeMode != curr.themeMode,
          listener: (context, state) =>
              _syncGlobalTheme(context, state.themeMode),
        ),
      ],
      child: Scaffold(
        extendBody: true,
        appBar: const SettingsAppBar(),
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              final cubit = context.read<SettingsCubit>();

              if (state.isLoading || state.status == SettingsStatus.initial) {
                return const SettingsLoadingView();
              }

              if (state.hasError) {
                return SettingsErrorView(
                  message:
                      state.errorMessage ?? AppStrings.failedToLoadSettings,
                  onRetry: cubit.refresh,
                );
              }

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.md,
                  AppSizes.lg,
                  AppSizes.floatingNavBottomClearance +
                      MediaQuery.viewPaddingOf(context).bottom,
                ),
                children: [
                  SettingsOverviewCard(
                    themeMode: state.themeMode,
                    hasToken: state.hasToken,
                  ),
                  const SizedBox(height: AppSizes.xl),
                  AppearanceSection(
                    selectedMode: state.themeMode,
                    isBusy: state.isSubmitting,
                    onDarkModeChanged: cubit.setDarkMode,
                  ),
                  const SizedBox(height: AppSizes.xl),
                  ApiTokenSection(
                    hasToken: state.hasToken,
                    tokenCount: state.tokenCount,
                    activeTokenTitle: state.activeTokenTitle,
                    isBusy: state.isSubmitting,
                    onAddToken: () => _openTokenBottomSheet(context),
                    onViewAllTokens: () => _openAllTokens(context),
                    onRemoveToken: () => _confirmRemoveToken(context),
                  ),
                  const SizedBox(height: AppSizes.xl),
                  AppPreferencesSection(
                    maskTokenInHistory: state.maskTokenInHistory,
                    requestTimeoutSeconds: state.settings.requestTimeoutSeconds,
                    isBusy: state.isSubmitting,
                    onMaskTokenInHistoryChanged: cubit.setMaskTokenInHistory,
                    onRequestTimeoutChanged: cubit.setRequestTimeoutSeconds,
                    onClearHistoryTap: () => _confirmClearHistory(context),
                    onResetPreferencesTap: () =>
                        _confirmResetPreferences(context),
                  ),
                  const SizedBox(height: AppSizes.xl),
                  AppGuideSection(
                    onOpenGuide: () async {
                      await context.push(AppRoutes.appGuide);
                      if (!context.mounted) return;
                      await context.read<SettingsCubit>().refresh();
                    },
                  ),
                  const SizedBox(height: AppSizes.xl),
                  const AboutSection(),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: showBottomNavigation
            ? const AppBottomNavigation(selectedIndex: 2)
            : null,
      ),
    );
  }
}
