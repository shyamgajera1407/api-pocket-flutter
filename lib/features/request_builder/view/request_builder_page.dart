import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/features/response_viewer/response_viewer.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../viewmodel/request_builder_cubit.dart';
import '../viewmodel/request_builder_state.dart';
import '../widgets/auth/auth_tab.dart';
import '../widgets/body/body_editor.dart';
import '../widgets/headers/headers_editor.dart';
import '../widgets/url/url_input_bar.dart';

/// Main Request Builder screen wired to [RequestBuilderCubit].
class RequestBuilderPage extends StatelessWidget {
  const RequestBuilderPage({
    super.key,
    this.initialMethod,
    this.initialRequest,
  });

  final HttpMethodType? initialMethod;
  final RequestModel? initialRequest;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RequestBuilderCubit>(
      create: (_) {
        final cubit = sl<RequestBuilderCubit>();
        if (initialRequest != null) {
          cubit.loadFromRequest(initialRequest!);
        } else if (initialMethod != null) {
          cubit.setMethod(initialMethod!);
        }
        cubit.init();
        return cubit;
      },
      child: const _RequestBuilderView(),
    );
  }
}

class _RequestBuilderView extends StatefulWidget {
  const _RequestBuilderView();

  @override
  State<_RequestBuilderView> createState() => _RequestBuilderViewState();
}

class _RequestBuilderViewState extends State<_RequestBuilderView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: RequestBuilderTab.values.length,
      vsync: this,
    );
    _tabController.addListener(_onTabSwipe);
  }

  void _onTabSwipe() {
    if (_tabController.indexIsChanging) return;
    final cubit = context.read<RequestBuilderCubit>();
    final targetTab = RequestBuilderTab.values[_tabController.index];
    if (cubit.state.activeTab != targetTab) {
      cubit.setActiveTab(targetTab);
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabSwipe)
      ..dispose();
    super.dispose();
  }

  void _onSendPressed(BuildContext context) {
    final cubit = context.read<RequestBuilderCubit>();
    final request = cubit.buildRequest();
    if (request == null) return;
    context.push(
      AppRoutes.responseViewer,
      extra: ResponseViewerArgs(
        request: request,
        attachAuthToken: cubit.state.attachAuthToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestBuilderCubit>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocListener<RequestBuilderCubit, RequestBuilderState>(
      listenWhen: (prev, curr) => prev.activeTab != curr.activeTab,
      listener: (context, state) {
        if (_tabController.index != state.activeTab.index) {
          _tabController.animateTo(state.activeTab.index);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.newRequestTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            AppButton.icon(
              icon: EvaIcons.refreshOutline,
              tooltip: AppStrings.resetRequest,
              onPressed: cubit.reset,
            ),
            AppButton.icon(
              icon: EvaIcons.clockOutline,
              tooltip: AppStrings.historyTooltip,
              onPressed: () => context.push(AppRoutes.requestHistory),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final urlBar = Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.sm,
                  AppSizes.lg,
                  AppSizes.md,
                ),
                child: BlocBuilder<RequestBuilderCubit, RequestBuilderState>(
                  buildWhen: (prev, curr) =>
                      prev.method != curr.method ||
                      prev.url != curr.url ||
                      prev.urlError != curr.urlError ||
                      prev.headers != curr.headers ||
                      prev.attachAuthToken != curr.attachAuthToken,
                  builder: (context, state) {
                    return UrlInputBar(
                      method: state.method,
                      url: state.url,
                      urlError: state.urlError,
                      enabledHeaderCount: state.enabledHeaderCount,
                      attachAuthToken: state.attachAuthToken,
                      onMethodChanged: cubit.setMethod,
                      onUrlChanged: cubit.setUrl,
                      onSend: () => _onSendPressed(context),
                      onHeadersChipTap: () =>
                          cubit.setActiveTab(RequestBuilderTab.headers),
                      onAuthChipTap: () =>
                          cubit.setActiveTab(RequestBuilderTab.auth),
                    );
                  },
                ),
              );

              final tabBar = Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.xs),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                      color: colorScheme.outlineVariant,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: BlocBuilder<RequestBuilderCubit, RequestBuilderState>(
                    buildWhen: (prev, curr) =>
                        prev.headers != curr.headers ||
                        prev.attachAuthToken != curr.attachAuthToken,
                    builder: (context, state) {
                      final headerCount = state.enabledHeaderCount;
                      final headersLabel = headerCount > 0
                          ? '${AppStrings.headersTab} ($headerCount)'
                          : AppStrings.headersTab;

                      return TabBar(
                        controller: _tabController,
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusSm,
                          ),
                        ),
                        labelColor: colorScheme.onPrimaryContainer,
                        unselectedLabelColor: colorScheme.onSurfaceVariant,
                        labelStyle: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        onTap: (index) =>
                            cubit.setActiveTab(RequestBuilderTab.values[index]),
                        tabs: [
                          Tab(text: headersLabel),
                          const Tab(text: AppStrings.bodyTab),
                          const Tab(text: AppStrings.authTab),
                        ],
                      );
                    },
                  ),
                ),
              );

              final tabViews = TabBarView(
                controller: _tabController,
                children: [
                  BlocBuilder<RequestBuilderCubit, RequestBuilderState>(
                    buildWhen: (prev, curr) =>
                        prev.headers != curr.headers ||
                        prev.headerErrors != curr.headerErrors,
                    builder: (context, state) {
                      return HeadersEditor(
                        headers: state.headers,
                        headerErrors: state.headerErrors,
                        onAddHeader: cubit.addHeader,
                        onAddQuickHeader: (key, value) =>
                            cubit.addQuickHeader(key: key, value: value),
                        onToggleHeader: cubit.toggleHeader,
                        onUpdateHeader: cubit.updateHeader,
                        onRemoveHeader: cubit.removeHeader,
                      );
                    },
                  ),
                  BlocBuilder<RequestBuilderCubit, RequestBuilderState>(
                    buildWhen: (prev, curr) =>
                        prev.isBodyEditable != curr.isBodyEditable ||
                        prev.body != curr.body ||
                        prev.bodyError != curr.bodyError,
                    builder: (context, state) {
                      return BodyEditor(
                        isBodyEditable: state.isBodyEditable,
                        body: state.body,
                        bodyError: state.bodyError,
                        onBodyChanged: cubit.setBody,
                        onFormat: cubit.formatBody,
                        onClear: cubit.clearBody,
                      );
                    },
                  ),
                  BlocBuilder<RequestBuilderCubit, RequestBuilderState>(
                    buildWhen: (prev, curr) =>
                        prev.attachAuthToken != curr.attachAuthToken ||
                        prev.hasToken != curr.hasToken ||
                        prev.headers != curr.headers,
                    builder: (context, state) {
                      final hasManualAuthHeader = state.headers.any(
                        (h) =>
                            h.isEnabled &&
                            h.key.trim().toLowerCase() == 'authorization',
                      );
                      return AuthTab(
                        attachAuthToken: state.attachAuthToken,
                        hasToken: state.hasToken,
                        hasManualAuthHeader: hasManualAuthHeader,
                        onToggleAttachToken: cubit.setAttachAuthToken,
                        onOpenSettings: () async {
                          await context.push(AppRoutes.apiTokens);
                          if (!context.mounted) return;
                          await cubit.init();
                        },
                      );
                    },
                  ),
                ],
              );

              // Fall back to a scrollable layout when height is constrained
              // (e.g., compact phones with the software keyboard open).
              if (constraints.maxHeight < 460) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      urlBar,
                      tabBar,
                      SizedBox(height: 320, child: tabViews),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  urlBar,
                  tabBar,
                  Expanded(child: tabViews),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
