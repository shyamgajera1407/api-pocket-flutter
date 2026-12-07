import 'package:flutter/material.dart';

import 'app_bottom_navigation.dart';

/// Top-level navigation shell that hosts swipeable [pages] inside a [PageView]
/// synchronized with [AppBottomNavigation].
class AppBottomNavigationShell extends StatefulWidget {
  const AppBottomNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onDestinationChanged,
    this.routerChild,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onDestinationChanged;

  /// Optional [ShellRoute] child navigator kept mounted offstage so GoRouter
  /// observers and route state remain intact.
  final Widget? routerChild;

  @override
  State<AppBottomNavigationShell> createState() =>
      _AppBottomNavigationShellState();
}

class _AppBottomNavigationShellState extends State<AppBottomNavigationShell> {
  static const Duration _pageTransitionDuration = Duration(milliseconds: 280);

  late final PageController _pageController;
  late final ValueNotifier<double> _pageProgress;
  late int _currentPageIndex;
  int? _programmaticTargetPage;

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.pages.isEmpty ? 0 : widget.pages.length - 1;
    final initialIndex = widget.selectedIndex.clamp(0, maxIndex);
    _currentPageIndex = initialIndex;
    _pageController = PageController(initialPage: initialIndex);
    _pageProgress = ValueNotifier<double>(initialIndex.toDouble());
    _pageController.addListener(_handlePageScroll);
  }

  @override
  void didUpdateWidget(covariant AppBottomNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pages.isEmpty) return;
    final target = widget.selectedIndex.clamp(0, widget.pages.length - 1);
    if (target != _currentPageIndex) {
      _animateToPage(target);
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_handlePageScroll);
    _pageController.dispose();
    _pageProgress.dispose();
    super.dispose();
  }

  void _handlePageScroll() {
    if (!_pageController.hasClients) return;
    final page = _pageController.page;
    if (page != null) {
      _pageProgress.value = page;
    }
  }

  void _animateToPage(int target) {
    _currentPageIndex = target;
    if (!_pageController.hasClients) {
      _pageProgress.value = target.toDouble();
      return;
    }

    final currentPage = _pageController.page;
    if (currentPage != null && (currentPage - target).abs() < 0.001) {
      _programmaticTargetPage = null;
      return;
    }

    _programmaticTargetPage = target;
    _pageController
        .animateToPage(
          target,
          duration: _pageTransitionDuration,
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          if (!mounted) return;
          if (_programmaticTargetPage == target) {
            _programmaticTargetPage = null;
          }
        });
  }

  void _handlePageChanged(int index) {
    final target = _programmaticTargetPage;
    if (target != null) {
      if (index == target) {
        _programmaticTargetPage = null;
      }
      return;
    }

    if (index == _currentPageIndex) return;
    setState(() {
      _currentPageIndex = index;
    });
    widget.onDestinationChanged(index);
  }

  void _handleDestinationSelected(int index) {
    if (widget.pages.isEmpty) return;
    final target = index.clamp(0, widget.pages.length - 1);
    if (target == _currentPageIndex) return;
    setState(() {
      _animateToPage(target);
    });
    widget.onDestinationChanged(target);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (widget.routerChild != null)
          Offstage(offstage: true, child: widget.routerChild),
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification &&
                notification.dragDetails != null) {
              _programmaticTargetPage = null;
            }
            return false;
          },
          child: PageView(
            key: const ValueKey('app_bottom_navigation_page_view'),
            controller: _pageController,
            physics: const PageScrollPhysics(),
            onPageChanged: _handlePageChanged,
            children: widget.pages,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AppBottomNavigation(
            selectedIndex: _currentPageIndex,
            pageProgress: _pageProgress,
            onDestinationSelected: _handleDestinationSelected,
          ),
        ),
      ],
    );
  }
}
