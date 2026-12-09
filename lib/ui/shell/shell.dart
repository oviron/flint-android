import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/common.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The bottom bar names the tabs by what they hold: Home, Servers, Settings.
IskraNavItem _tab(AppLocalizations l10n, PageLabel label) => switch (label) {
  PageLabel.dashboard => IskraNavItem(
    icon: IskraIcons.power,
    label: l10n.tabHome,
  ),
  PageLabel.proxies => IskraNavItem(
    icon: IskraIcons.server,
    label: l10n.tabServers,
  ),
  _ => IskraNavItem(icon: IskraIcons.settings, label: l10n.tabSettings),
};

/// The app around its tabs: the pages, the bottom bar, and the back button
/// that leaves the app from a tab.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return _ShellBack(
      child: Material(
        color: context.iskra.bg,
        child: Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(navigationStateProvider);
            final systemUiOverlayStyle = ref.read(
              systemUiOverlayStyleStateProvider,
            );
            final navigationItems = state.navigationItems;
            final bottomNavigationBar = IskraNavBar(
              items: [
                for (final item in navigationItems)
                  _tab(AppLocalizations.of(context), item.label),
              ],
              selectedIndex: state.currentIndex,
              onSelected: (index) {
                ref.read(currentPageLabelProvider.notifier).value =
                    navigationItems[index].label;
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
          child: Consumer(
            builder: (_, ref, _) {
              final navigationItems = ref
                  .watch(currentNavigationItemsStateProvider)
                  .value;
              return _HomePageView(
                navigationItems: navigationItems,
                pageBuilder: (_, index) {
                  final navigationItem = navigationItems[index];
                  return _Keep(
                    keep: navigationItem.keep,
                    child: navigationItem.builder(context),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HomePageView extends ConsumerStatefulWidget {
  final IndexedWidgetBuilder pageBuilder;
  final List<NavigationItem> navigationItems;

  const _HomePageView({
    required this.pageBuilder,
    required this.navigationItems,
  });

  @override
  ConsumerState createState() => _HomePageViewState();
}

class _HomePageViewState extends ConsumerState<_HomePageView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _pageIndex);
    ref.listenManual(currentPageLabelProvider, (prev, next) {
      if (prev != next) {
        _toPage(next);
      }
    });
  }

  @override
  void didUpdateWidget(covariant _HomePageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationItems.length != widget.navigationItems.length) {
      _updatePageController();
    }
  }

  int get _pageIndex {
    final pageLabel = ref.read(currentPageLabelProvider);
    return widget.navigationItems.indexWhere((item) => item.label == pageLabel);
  }

  Future<void> _toPage(
    PageLabel pageLabel, [
    bool ignoreAnimateTo = false,
  ]) async {
    if (!mounted) {
      return;
    }
    final index = widget.navigationItems.indexWhere(
      (item) => item.label == pageLabel,
    );
    if (index == -1) {
      return;
    }
    if (!ignoreAnimateTo && !IskraMotion.reduced(context)) {
      await _pageController.animateToPage(
        index,
        duration: kTabScrollDuration,
        curve: Curves.easeOut,
      );
    } else {
      _pageController.jumpToPage(index);
    }
  }

  void _updatePageController() {
    final pageLabel = ref.read(currentPageLabelProvider);
    _toPage(pageLabel, true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = ref.watch(
      currentNavigationItemsStateProvider.select((state) => state.value.length),
    );
    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return widget.pageBuilder(context, index);
      },
    );
  }
}

/// Back closes what is open over the tab, or leaves the app from it.
class _ShellBack extends ConsumerWidget {
  final Widget child;

  const _ShellBack({required this.child});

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
        } else {
          await appController.handleBackOrExit();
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
