import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/method_chip.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../viewmodel/response_viewer_args.dart';
import '../viewmodel/response_viewer_cubit.dart';
import '../viewmodel/response_viewer_state.dart';
import '../widgets/states/response_empty_view.dart';
import '../widgets/states/response_error_view.dart';
import '../widgets/states/response_loading_view.dart';
import '../widgets/summary/response_status_card.dart';
import '../widgets/summary/response_tab_bar.dart';
import '../widgets/tabs/response_body_view.dart';
import '../widgets/tabs/response_cookies_view.dart';
import '../widgets/tabs/response_headers_view.dart';
import '../widgets/tabs/response_info_view.dart';

enum _ResponseMenuAction { copyUrl, copyBody, retry, cancel }

/// Response Viewer screen executing the passed request and displaying status,
/// body, headers, cookies, and metadata.
class ResponseViewerPage extends StatelessWidget {
  const ResponseViewerPage({super.key, this.args});

  final ResponseViewerArgs? args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ResponseViewerCubit>(
      create: (_) {
        final cubit = sl<ResponseViewerCubit>();
        final initialArgs = args;
        if (initialArgs != null) {
          cubit.sendRequest(
            initialArgs.request,
            attachAuthToken: initialArgs.attachAuthToken,
          );
        }
        return cubit;
      },
      child: const _ResponseViewerView(),
    );
  }
}

class _ResponseViewerView extends StatefulWidget {
  const _ResponseViewerView();

  @override
  State<_ResponseViewerView> createState() => _ResponseViewerViewState();
}

class _ResponseViewerViewState extends State<_ResponseViewerView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: ResponseTab.values.length,
      vsync: this,
    );
    _tabController.addListener(_onTabSwipe);
  }

  void _onTabSwipe() {
    if (_tabController.indexIsChanging) return;
    final cubit = context.read<ResponseViewerCubit>();
    final targetTab = ResponseTab.values[_tabController.index];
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

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResponseViewerCubit>();

    return BlocListener<ResponseViewerCubit, ResponseViewerState>(
      listenWhen: (prev, curr) => prev.activeTab != curr.activeTab,
      listener: (context, state) {
        if (_tabController.index != state.activeTab.index) {
          _tabController.animateTo(state.activeTab.index);
        }
      },
      child: BlocBuilder<ResponseViewerCubit, ResponseViewerState>(
        builder: (context, state) {
          final request = state.request;

          return Scaffold(
            appBar: AppBar(
              leading: AppButton.icon(
                icon: EvaIcons.arrowBackOutline,
                tooltip: AppStrings.backTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const Text(AppStrings.responseTitle),
              actions: [
                if (request != null)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSizes.xs),
                    child: MethodChip(method: request.method, compact: true),
                  ),
                AppButton.icon(
                  icon: EvaIcons.refreshOutline,
                  tooltip: AppStrings.retryRequest,
                  onPressed: state.isLoading || request == null
                      ? null
                      : cubit.retryRequest,
                ),
                PopupMenuButton<_ResponseMenuAction>(
                  icon: const Icon(EvaIcons.moreVerticalOutline),
                  tooltip: AppStrings.moreActionsTooltip,
                  onSelected: (action) =>
                      _handleMenuAction(context, action, state),
                  itemBuilder: (context) => [
                    if (request != null)
                      const PopupMenuItem<_ResponseMenuAction>(
                        value: _ResponseMenuAction.copyUrl,
                        child: Text(AppStrings.copyUrl),
                      ),
                    if (state.hasResponse &&
                        !state.response!.isBinary &&
                        !state.response!.isEmptyBody)
                      const PopupMenuItem<_ResponseMenuAction>(
                        value: _ResponseMenuAction.copyBody,
                        child: Text(AppStrings.copyBody),
                      ),
                    if (state.isLoading)
                      const PopupMenuItem<_ResponseMenuAction>(
                        value: _ResponseMenuAction.cancel,
                        child: Text(AppStrings.cancelRequest),
                      )
                    else if (request != null)
                      const PopupMenuItem<_ResponseMenuAction>(
                        value: _ResponseMenuAction.retry,
                        child: Text(AppStrings.retryRequest),
                      ),
                  ],
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (request != null) _RequestSummaryStrip(request: request),
                  Expanded(child: _buildBody(context, state, cubit)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ResponseViewerState state,
    ResponseViewerCubit cubit,
  ) {
    return switch (state.status) {
      ResponseStatus.loading => ResponseLoadingView(
        onCancel: cubit.cancelRequest,
      ),
      ResponseStatus.error || ResponseStatus.cancelled => ResponseErrorView(
        message: state.errorMessage ?? AppStrings.errorTitle,
        failureType: state.failureType,
        onRetry: cubit.retryRequest,
      ),
      ResponseStatus.success when state.response != null => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResponseStatusCard(response: state.response!),
          const SizedBox(height: AppSizes.xs),
          ResponseTabBar(
            controller: _tabController,
            headerCount: state.responseHeaders.length,
            cookieCount: state.cookies.length,
            onTabSelected: cubit.setActiveTab,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                ResponseBodyView(
                  response: state.response!,
                  displayBody: state.displayBody,
                  bodyViewMode: state.bodyViewMode,
                  onBodyViewModeChanged: cubit.setBodyViewMode,
                ),
                ResponseHeadersView(headers: state.responseHeaders),
                ResponseCookiesView(cookies: state.cookies),
                ResponseInfoView(
                  response: state.response!,
                  request: state.request,
                ),
              ],
            ),
          ),
        ],
      ),
      ResponseStatus.initial ||
      ResponseStatus.success => const ResponseEmptyView(
        title: AppStrings.noResponseTitle,
        subtitle: AppStrings.noResponseSubtitle,
      ),
    };
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    _ResponseMenuAction action,
    ResponseViewerState state,
  ) async {
    final cubit = context.read<ResponseViewerCubit>();
    switch (action) {
      case _ResponseMenuAction.copyUrl:
        final url = state.request?.url;
        if (url != null) {
          await _copyText(context, url);
        }
      case _ResponseMenuAction.copyBody:
        if (state.hasResponse && state.displayBody.isNotEmpty) {
          await _copyText(context, state.displayBody);
        }
      case _ResponseMenuAction.retry:
        await cubit.retryRequest();
      case _ResponseMenuAction.cancel:
        cubit.cancelRequest();
    }
  }

  Future<void> _copyText(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }
}

class _RequestSummaryStrip extends StatelessWidget {
  const _RequestSummaryStrip({required this.request});

  final RequestModel request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.sm,
        AppSizes.lg,
        AppSizes.sm,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.md,
          AppSizes.xs,
          AppSizes.xs,
          AppSizes.xs,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: colorScheme.outlineVariant,
            width: AppSizes.borderThin,
          ),
        ),
        child: Row(
          children: [
            MethodChip(method: request.method, compact: true),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: Text(
                request.url,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.monospace(theme.textTheme.bodySmall),
              ),
            ),
            AppButton.icon(
              icon: EvaIcons.copyOutline,
              tooltip: AppStrings.copyUrlTooltip,
              onPressed: () => _copyUrl(context, request.url),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyUrl(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }
}
