import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../viewmodel/history_cubit.dart';
import '../viewmodel/history_state.dart';
import '../widgets/common/history_app_bar.dart';
import '../widgets/filters/history_filter_bar.dart';
import '../widgets/filters/history_search_field.dart';
import '../widgets/list/history_date_group.dart';
import '../widgets/states/delete_history_dialog.dart';
import '../widgets/states/history_empty_view.dart';
import '../widgets/states/history_error_view.dart';
import '../widgets/states/history_loading_view.dart';

/// Request History screen wired to [HistoryCubit].
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, this.showBottomNavigation = true});

  final bool showBottomNavigation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryCubit>(
      create: (_) => sl<HistoryCubit>()..loadHistory(),
      child: _HistoryView(showBottomNavigation: showBottomNavigation),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.showBottomNavigation});

  final bool showBottomNavigation;

  Future<void> _openRequestBuilder(
    BuildContext context, {
    HistoryItem? item,
  }) async {
    await context.push(AppRoutes.requestBuilder, extra: item?.request);
    if (!context.mounted) return;
    await context.read<HistoryCubit>().refresh();
  }

  Future<void> _confirmDeleteItem(
    BuildContext context,
    HistoryItem item,
  ) async {
    final confirmed = await DeleteHistoryDialog.show(
      context,
      title: AppStrings.deleteItemTitle,
      message: AppStrings.deleteItemMessage,
      confirmLabel: AppStrings.deleteRequest,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<HistoryCubit>().deleteItem(item.id);
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await DeleteHistoryDialog.show(
      context,
      title: AppStrings.clearAllHistoryTitle,
      message: AppStrings.clearAllHistoryMessage,
      confirmLabel: AppStrings.clearAction,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<HistoryCubit>().clearAll();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        final cubit = context.read<HistoryCubit>();

        return Scaffold(
          extendBody: true,
          appBar: HistoryAppBar(
            canClearAll: state.canClearAll,
            onClearAllTap: () => _confirmClearAll(context),
          ),
          body: SafeArea(
            bottom: false,
            child: _buildBody(context, state, cubit),
          ),
          bottomNavigationBar: showBottomNavigation
              ? const AppBottomNavigation(selectedIndex: 1)
              : null,
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    HistoryState state,
    HistoryCubit cubit,
  ) {
    if (state.isLoading) {
      return const HistoryLoadingView();
    }

    if (state.hasError) {
      return HistoryErrorView(
        message: state.errorMessage ?? AppStrings.failedToLoadHistory,
        onRetry: cubit.refresh,
      );
    }

    if (state.isEmpty) {
      return HistoryEmptyView(
        isFilteredEmpty: false,
        onCreateNewRequest: () => _openRequestBuilder(context),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.sm,
            AppSizes.lg,
            AppSizes.sm,
          ),
          child: HistorySearchField(
            query: state.searchQuery,
            onChanged: cubit.search,
          ),
        ),
        HistoryFilterBar(
          selectedFilter: state.selectedFilter,
          onFilterSelected: cubit.setFilter,
        ),
        const SizedBox(height: AppSizes.sm),
        Expanded(
          child: state.isFilteredEmpty
              ? HistoryEmptyView(
                  isFilteredEmpty: true,
                  onClearFilters: cubit.clearFilters,
                )
              : RefreshIndicator(
                  onRefresh: cubit.refresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.lg,
                      AppSizes.lg,
                      AppSizes.lg,
                      AppSizes.floatingNavBottomClearance +
                          MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    itemCount: state.groupedItems.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSizes.xl),
                    itemBuilder: (context, index) {
                      final group = state.groupedItems[index];
                      return HistoryDateGroupView(
                        group: group,
                        onItemTap: (item) =>
                            _openRequestBuilder(context, item: item),
                        onDeleteItem: (item) =>
                            _confirmDeleteItem(context, item),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
