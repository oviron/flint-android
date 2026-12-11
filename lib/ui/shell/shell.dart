import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tabs.dart';

/// The app around its tabs: the pages, the bottom bar, and the back button
/// that leaves the app from a tab.
class AppShell extends ConsumerWidget {
  /// The tabs to show; tests swap in light pages.
  @visibleForTesting
  final List<ShellTab> tabs;

  /// Leaves the app from a tab; tests watch it instead.
  @visibleForTesting
  final Future<void> Function()? onLeave;

  const AppShell({super.key, this.tabs = shellTabs, this.onLeave});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ShellBack(
      onLeave:
          onLeave ?? () => ref.read(appControllerProvider).handleBackOrExit(),
      child: Material(
        color: context.iskra.bg,
        child: Consumer(
          builder: (context, ref, child) {
            final page = ref.watch(currentPageLabelProvider);
            final systemUiOverlayStyle = ref.read(
              systemUiOverlayStyleStateProvider,
            );
            final l10n = AppLocalizations.of(context);
            final bottomNavigationBar = IskraNavBar(
              items: [
                for (final tab in tabs)
                  IskraNavItem(icon: tab.icon, label: tab.title(l10n)),
              ],
              selectedIndex: _tabIndex(tabs, page),
              onSelected: (index) {
                ref.read(currentPageLabelProvider.notifier).value =
                    tabs[index].page;
              },
            );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: systemUiOverlayStyle.copyWith(
                systemNavigationBarColor: context.iskra.bg,
              ),
              child: Column(
                children: [
                  Flexible(
                    flex: 1,
                    child: MediaQuery.removePadding(
                      removeTop: false,
                      removeBottom: true,
                      removeLeft: true,
                      removeRight: true,
                      context: context,
                      child: child!,
                    ),
                  ),
                  MediaQuery.removePadding(
                    removeTop: true,
                    removeBottom: false,
                    removeLeft: true,
                    removeRight: true,
                    context: context,
                    child: bottomNavigationBar,
                  ),
                ],
              ),
            );
          },
          child: _HomePageView(
            tabs: tabs,
            pageBuilder: (_, index) {
              final tab = tabs[index];
              return _Keep(keep: tab.keep, child: tab.builder(context));
            },
          ),
        ),
      ),
    );
  }
}

// The tab a page label belongs to; the first one for any other label.
int _tabIndex(List<ShellTab> tabs, PageLabel page) {
  final index = tabs.indexWhere((tab) => tab.page == page);
  return index == -1 ? 0 : index;
}

class _HomePageView extends ConsumerStatefulWidget {
  final List<ShellTab> tabs;
  final IndexedWidgetBuilder pageBuilder;

  const _HomePageView({required this.tabs, required this.pageBuilder});

  @override
  ConsumerState createState() => _HomePageViewState();
}

class _HomePageViewState extends ConsumerState<_HomePageView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _tabIndex(widget.tabs, ref.read(currentPageLabelProvider)),
    );
    ref.listenManual(currentPageLabelProvider, (prev, next) {
      if (prev != next) {
        _toPage(next);
      }
    });
  }

  Future<void> _toPage(PageLabel pageLabel) async {
    if (!mounted) {
      return;
    }
    final index = widget.tabs.indexWhere((tab) => tab.page == pageLabel);
    if (index == -1) {
      return;
    }
    if (!IskraMotion.reduced(context)) {
      await _pageController.animateToPage(
        index,
        duration: kTabScrollDuration,
        curve: Curves.easeOut,
      );
    } else {
      _pageController.jumpToPage(index);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.tabs.length,
      itemBuilder: widget.pageBuilder,
    );
  }
}

/// Back closes what is open over the tab, or leaves the app from it.
class _ShellBack extends ConsumerWidget {
  final Future<void> Function() onLeave;
  final Widget child;

  const _ShellBack({required this.onLeave, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final pageLabel = ref.read(currentPageLabelProvider);
        final tab = GlobalObjectKey(pageLabel).currentContext ?? context;
        if (Navigator.canPop(tab)) {
          Navigator.of(tab).pop();
        } else if (!ref.read(backBlockProvider)) {
          // A tab that took this press itself, such as Servers closing its
          // search, holds the block until every handler has heard it.
          await onLeave();
        }
      },
      child: child,
    );
  }
}

/// Keeps a tab's state while another is shown, when [keep].
class _Keep extends StatefulWidget {
  final bool keep;
  final Widget child;

  const _Keep({required this.keep, required this.child});

  @override
  State<_Keep> createState() => _KeepState();
}

class _KeepState extends State<_Keep> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => widget.keep;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
