import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flutter/material.dart';

import 'connection/connections.dart';
import 'connection/requests.dart';
import 'dashboard/dashboard.dart';
import 'dns_queries.dart';
import 'logs.dart';
import 'profiles/profiles.dart';
import 'proxies/proxies.dart';

/// The tabs of the bottom bar, in order: Home, Servers, Settings. Every other
/// page is pushed over them.
const homeTabs = [PageLabel.dashboard, PageLabel.proxies, PageLabel.tools];

/// The page to push for [label]; null for a tab, which switches in place,
/// and for a page that is hidden.
NavigationItem? pushedPageFor(List<NavigationItem> items, PageLabel label) {
  if (homeTabs.contains(label)) return null;
  return items.where((item) => item.label == label && item.visible).firstOrNull;
}

class Navigation {
  static Navigation? _instance;

  List<NavigationItem> getItems({bool inAppLogsEnabled = false}) {
    return [
      NavigationItem(
        keep: false,
        icon: const Icon(Icons.space_dashboard),
        label: PageLabel.dashboard,
        builder: (_) =>
            const DashboardView(key: GlobalObjectKey(PageLabel.dashboard)),
      ),
      NavigationItem(
        icon: const Icon(Icons.article),
        label: PageLabel.proxies,
        builder: (_) =>
            const ProxiesView(key: GlobalObjectKey(PageLabel.proxies)),
      ),
      NavigationItem(
        icon: const Icon(Icons.folder),
        label: PageLabel.profiles,
        builder: (_) =>
            const ProfilesView(key: GlobalObjectKey(PageLabel.profiles)),
      ),
      NavigationItem(
        icon: const Icon(Icons.view_timeline),
        label: PageLabel.requests,
        builder: (_) =>
            const RequestsView(key: GlobalObjectKey(PageLabel.requests)),
        isMore: true,
      ),
      NavigationItem(
        icon: const Icon(Icons.ballot),
        label: PageLabel.connections,
        builder: (_) =>
            const ConnectionsView(key: GlobalObjectKey(PageLabel.connections)),
        isMore: true,
      ),
      NavigationItem(
        icon: const Icon(Icons.dns_outlined),
        label: PageLabel.dnsQueries,
        builder: (_) =>
            const DnsQueriesView(key: GlobalObjectKey(PageLabel.dnsQueries)),
        isMore: true,
      ),
      NavigationItem(
        icon: const Icon(Icons.adb),
        label: PageLabel.logs,
        builder: (_) => const LogsView(key: GlobalObjectKey(PageLabel.logs)),
        isMore: true,
        visible: inAppLogsEnabled,
      ),
      NavigationItem(
        icon: const Icon(Icons.construction),
        label: PageLabel.tools,
        builder: (_) =>
            const SettingsView(key: GlobalObjectKey(PageLabel.tools)),
      ),
    ];
  }

  Navigation._internal();

  factory Navigation() {
    _instance ??= Navigation._internal();
    return _instance!;
  }
}

final navigation = Navigation();
