import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';

import '../model/home_menu_item.dart';
import '../viewmodel/home_cubit.dart';
import '../viewmodel/home_state.dart';
import '../widgets/common/home_app_bar.dart';
import '../widgets/common/welcome_section.dart';
import '../widgets/dashboard/quick_action_card.dart';
import '../widgets/dashboard/request_method_card.dart';
import '../widgets/recent/recent_requests_section.dart';

/// Main Home dashboard screen wired to [HomeCubit].
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.showBottomNavigation = true});

  final bool showBottomNavigation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeCubit>(
      create: (_) => sl<HomeCubit>()..loadRecentRequests(),
      child: _HomeView(showBottomNavigation: showBottomNavigation),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.showBottomNavigation});

  final bool showBottomNavigation;

  static const HomeMenuItem _newRequestItem = HomeMenuItem(
    id: 'new_request',
    title: AppStrings.newRequestTitle,
    subtitle: AppStrings.newRequestDescription,
    icon: EvaIcons.plusCircleOutline,
    routePath: AppRoutes.requestBuilder,
  );

  static const HomeMenuItem _historyItem = HomeMenuItem(
    id: 'history',
    title: AppStrings.requestHistoryTitle,
    subtitle: AppStrings.requestHistoryDescription,
    icon: EvaIcons.clockOutline,
    routePath: AppRoutes.history,
  );

  Future<void> _openRoute(
    BuildContext context,
    String route, {
    Object? extra,
    bool refreshOnReturn = true,
  }) async {
    await context.push(route, extra: extra);
    if (!context.mounted || !refreshOnReturn) return;
    await context.read<HomeCubit>().refresh();
  }

  void _openAction(BuildContext context, HomeMenuItem item) {
    if (item.routePath == AppRoutes.history ||
        item.routePath == AppRoutes.settings) {
      context.go(item.routePath);
      return;
    }
    _openRoute(context, item.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    return Scaffold(
      extendBody: true,
      appBar: HomeAppBar(onSettingsTap: () => context.go(AppRoutes.settings)),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSizes.lg,
              AppSizes.lg,
              AppSizes.lg,
              AppSizes.floatingNavBottomClearance +
                  MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              const WelcomeSection(),
              const SizedBox(height: AppSizes.xl),
              _QuickActionsSection(
                newRequestItem: _newRequestItem,
                historyItem: _historyItem,
                onSelectAction: (item) => _openAction(context, item),
              ),
              const SizedBox(height: AppSizes.xl),
              _MethodOverviewSection(
                onSelectMethod: (method) => _openRoute(
                  context,
                  AppRoutes.requestBuilder,
                  extra: method,
                ),
              ),
              const SizedBox(height: AppSizes.xl),
              BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  return RecentRequestsSection(
                    state: state,
                    onSeeAllTap: () => context.go(AppRoutes.history),
                    onCreateFirstRequest: () =>
                        _openRoute(context, AppRoutes.requestBuilder),
                    onRetry: cubit.refresh,
                    onSelectItem: (HistoryItem item) => _openRoute(
                      context,
                      AppRoutes.requestBuilder,
                      extra: item.request,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: showBottomNavigation
          ? const AppBottomNavigation(selectedIndex: 0)
          : null,
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({
    required this.newRequestItem,
    required this.historyItem,
    required this.onSelectAction,
  });

  final HomeMenuItem newRequestItem;
  final HomeMenuItem historyItem;
  final ValueChanged<HomeMenuItem> onSelectAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickActionsTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSizes.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final newCard = QuickActionCard(
              title: newRequestItem.title,
              description: newRequestItem.subtitle,
              icon: newRequestItem.icon,
              isPrimary: true,
              onTap: () => onSelectAction(newRequestItem),
            );
            final historyCard = QuickActionCard(
              title: historyItem.title,
              description: historyItem.subtitle,
              icon: historyItem.icon,
              onTap: () => onSelectAction(historyItem),
            );

            if (constraints.maxWidth < AppSizes.compactBreakpoint) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  newCard,
                  const SizedBox(height: AppSizes.md),
                  historyCard,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: newCard),
                const SizedBox(width: AppSizes.md),
                Expanded(child: historyCard),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MethodOverviewSection extends StatelessWidget {
  const _MethodOverviewSection({required this.onSelectMethod});

  final ValueChanged<HttpMethodType> onSelectMethod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.httpMethodsTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSizes.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < AppSizes.compactBreakpoint;
            final cards = HttpMethodType.values
                .map(
                  (method) => RequestMethodCard(
                    method: method,
                    subtitle: _methodSubtitle(method),
                    onTap: () => onSelectMethod(method),
                  ),
                )
                .toList();

            if (isCompact) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(child: cards[1]),
                    ],
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Row(
                    children: [
                      Expanded(child: cards[2]),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(child: cards[3]),
                    ],
                  ),
                ],
              );
            }

            return Row(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSizes.sm),
                  Expanded(child: cards[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  static String _methodSubtitle(HttpMethodType method) {
    return switch (method) {
      HttpMethodType.get => AppStrings.methodGetHint,
      HttpMethodType.post => AppStrings.methodPostHint,
      HttpMethodType.put => AppStrings.methodPutHint,
      HttpMethodType.delete => AppStrings.methodDeleteHint,
    };
  }
}
