import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'generated/common.freezed.dart';
part 'generated/common.g.dart';

final class NavigationItem {
  final Icon icon;
  final PageLabel label;
  final WidgetBuilder builder;
  final bool keep;
  final String? path;
  final bool visible;

  const NavigationItem({
    required this.icon,
    required this.label,
    required this.builder,
    this.keep = true,
    this.path,
    this.visible = true,
  });

  @override
  bool operator ==(Object other) =>
      other is NavigationItem &&
      other.icon == icon &&
      other.label == label &&
      other.builder == builder &&
      other.keep == keep &&
      other.path == path &&
      other.visible == visible;

  @override
  int get hashCode => Object.hash(icon, label, builder, keep, path, visible);
}

@freezed
abstract class Package with _$Package {
  const factory Package({
    required String packageName,
    required String label,
    required bool system,
    required bool internet,
    required int lastUpdateTime,
  }) = _Package;

  factory Package.fromJson(Map<String, Object?> json) =>
      _$PackageFromJson(json);
}

extension PackagesExt on List<Package> {
  List<Package> getViewList({
    required List<String> pinedList,
    required AccessSortType sortType,
    required bool isFilterSystemApp,
    required bool isFilterNonInternetApp,
  }) {
    return where(
      (item) =>
          (isFilterSystemApp ? item.system == false : true) &&
          (isFilterNonInternetApp ? item.internet == true : true),
    ).sorted((a, b) {
      final isSelectA = pinedList.contains(a.packageName);
      final isSelectB = pinedList.contains(b.packageName);

      if (isSelectA != isSelectB) {
        return isSelectA ? -1 : 1;
      }
      return switch (sortType) {
        AccessSortType.none => 0,
        AccessSortType.name => a.label.compareTo(b.label),
        AccessSortType.time => b.lastUpdateTime.compareTo(a.lastUpdateTime),
      };
    });
  }
}

@freezed
abstract class Metadata with _$Metadata {
  const factory Metadata({
    @Default(0) int uid,
    @Default('') String network,
    // The inbound the core took the connection from: «Tun», «HTTP», …
    @Default('') String type,
    @Default('') String sourceIP,
    @Default('') String sourcePort,
    @Default('') String destinationIP,
    @Default('') String destinationPort,
    @Default('') String host,
    DnsMode? dnsMode,
    @Default('') String process,
    @Default('') String processPath,
    @Default('') String remoteDestination,
    @Default([]) List<String> sourceGeoIP,
    @Default([]) List<String> destinationGeoIP,
    @Default('') String destinationIPASN,
    @Default('') String sourceIPASN,
    @Default('') String specialRules,
    @Default('') String specialProxy,
  }) = _Metadata;

  factory Metadata.fromJson(Map<String, Object?> json) =>
      _$MetadataFromJson(json);
}

@freezed
abstract class TrackerInfo with _$TrackerInfo {
  const factory TrackerInfo({
    required String id,
    @Default(0) int upload,
    @Default(0) int download,
    required DateTime start,
    required Metadata metadata,
    required List<String> chains,
    required String rule,
    required String rulePayload,
    int? downloadSpeed,
    int? uploadSpeed,
  }) = _TrackerInfo;

  factory TrackerInfo.fromJson(Map<String, Object?> json) =>
      _$TrackerInfoFromJson(json);
}

extension TrackerInfoExt on TrackerInfo {
  String get desc {
    var text = '${metadata.network}://';
    final ips = [
      metadata.host,
      metadata.destinationIP,
    ].where((ip) => ip.isNotEmpty);
    text += ips.join('/');
    text += ':${metadata.destinationPort}';
    return text;
  }

  String get progressText {
    final process = metadata.process;
    final uid = metadata.uid;
    if (uid != 0) {
      return '$process($uid)'.trim();
    }
    return process.trim();
  }
}

@freezed
abstract class DnsQuery with _$DnsQuery {
  const factory DnsQuery({
    required String domain,
    required String type,
    @Default([]) List<String> answers,
    @Default('') String rcode,
    @Default('') String error,
    @Default(0) int delay,
    required DateTime time,
  }) = _DnsQuery;

  factory DnsQuery.fromJson(Map<String, Object?> json) =>
      _$DnsQueryFromJson(json);
}

String _logDateTime(dynamic _) {
  return DateTime.now().showFull;
}

@freezed
abstract class Log with _$Log {
  const factory Log({
    @JsonKey(name: 'LogLevel') @Default(LogLevel.info) LogLevel logLevel,
    @JsonKey(name: 'Payload') @Default('') String payload,
    @JsonKey(fromJson: _logDateTime) required String dateTime,
  }) = _Log;

  factory Log.app(String payload) {
    return Log(payload: payload, dateTime: _logDateTime(null));
  }

  factory Log.fromJson(Map<String, Object?> json) => _$LogFromJson(json);
}

final class TrackerInfosState {
  final List<TrackerInfo> trackerInfos;
  final String query;
  final ConnectionsSortType sortType;
  final String processFilter;

  const TrackerInfosState({
    this.trackerInfos = const [],
    this.query = '',
    this.sortType = ConnectionsSortType.none,
    this.processFilter = '',
  });

  TrackerInfosState copyWith({
    List<TrackerInfo>? trackerInfos,
    String? query,
    ConnectionsSortType? sortType,
    String? processFilter,
  }) => TrackerInfosState(
    trackerInfos: trackerInfos ?? this.trackerInfos,
    query: query ?? this.query,
    sortType: sortType ?? this.sortType,
    processFilter: processFilter ?? this.processFilter,
  );
}

extension TrackerInfosStateExt on TrackerInfosState {
  List<String> get availableProcesses => connectionProcesses(trackerInfos);

  String get resolvedProcessFilter =>
      resolveProcessFilter(processFilter, availableProcesses);

  List<TrackerInfo> get list {
    final lowerQuery = query.toLowerCase().trim();
    final lowQuery = query.toLowerCase();
    final effectiveProcessFilter = resolvedProcessFilter;
    final filtered = trackerInfos.where((trackerInfo) {
      final chains = trackerInfo.chains;
      final process = trackerInfo.metadata.process;
      final networkText = trackerInfo.metadata.network.toLowerCase();
      final hostText = trackerInfo.metadata.host.toLowerCase();
      final destinationIPText = trackerInfo.metadata.destinationIP
          .toLowerCase();
      final processText = trackerInfo.metadata.process.toLowerCase();
      final chainsText = chains.join('').toLowerCase();
      final matchesProcessFilter =
          effectiveProcessFilter.isEmpty || process == effectiveProcessFilter;
      return matchesProcessFilter &&
          (networkText.contains(lowerQuery) ||
              hostText.contains(lowerQuery) ||
              destinationIPText.contains(lowQuery) ||
              processText.contains(lowerQuery) ||
              chainsText.contains(lowerQuery));
    }).toList();
    int traffic(TrackerInfo t) => t.upload + t.download;
    int speed(TrackerInfo t) => (t.uploadSpeed ?? 0) + (t.downloadSpeed ?? 0);
    return switch (sortType) {
      ConnectionsSortType.none => filtered,
      ConnectionsSortType.traffic =>
        filtered..sort((a, b) => traffic(b).compareTo(traffic(a))),
      ConnectionsSortType.speed =>
        filtered..sort((a, b) => speed(b).compareTo(speed(a))),
    };
  }
}

const defaultDavFileName = 'backup.zip';

@freezed
abstract class DAVProps with _$DAVProps {
  const factory DAVProps({
    required String uri,
    required String user,
    required String password,
    @Default(defaultDavFileName) String fileName,
  }) = _DAVProps;

  factory DAVProps.fromJson(Map<String, Object?> json) =>
      _$DAVPropsFromJson(json);
}

final class FileInfo {
  final int size;
  final DateTime lastModified;

  const FileInfo({required this.size, required this.lastModified});

  @override
  bool operator ==(Object other) =>
      other is FileInfo &&
      other.size == size &&
      other.lastModified == lastModified;

  @override
  int get hashCode => Object.hash(size, lastModified);
}

extension FileInfoExt on FileInfo {
  String get desc =>
      '${size.traffic.show}  ·  ${lastModified.lastUpdateTimeDesc}';
}

@freezed
abstract class VersionInfo with _$VersionInfo {
  const factory VersionInfo({
    @Default('') String clashName,
    @Default('') String version,
  }) = _VersionInfo;

  factory VersionInfo.fromJson(Map<String, Object?> json) =>
      _$VersionInfoFromJson(json);
}

@freezed
abstract class Traffic with _$Traffic {
  const factory Traffic({@Default(0) num up, @Default(0) num down}) = _Traffic;

  factory Traffic.fromJson(Map<String, Object?> json) =>
      _$TrafficFromJson(json);
}

extension TrafficExt on Traffic {
  String get speedText {
    return '↑ ${up.traffic.show}/s   ↓ ${down.traffic.show}/s';
  }

  String get desc {
    return '${up.traffic.show} ↑ ${down.traffic.show} ↓';
  }

  num get speed => up + down;
}

final class TrafficShow {
  final String value;
  final String unit;

  const TrafficShow({required this.value, required this.unit});

  @override
  bool operator ==(Object other) =>
      other is TrafficShow && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);
}

extension TrafficShowExt on TrafficShow {
  /// «4,2 МБ»: the number and the unit as the app's language writes them.
  String get show {
    final label = switch (unit.trim()) {
      'B' => appLocalizations.sizeUnitB,
      'KB' => appLocalizations.sizeUnitKb,
      'MB' => appLocalizations.sizeUnitMb,
      'GB' => appLocalizations.sizeUnitGb,
      _ => appLocalizations.sizeUnitTb,
    };
    final number = NumberFormat(
      '0.#',
      Intl.getCurrentLocale(),
    ).format(double.parse(value));
    return '$number $label';
  }
}

@freezed
abstract class Proxy with _$Proxy {
  const factory Proxy({
    required String name,
    required String type,
    String? now,
  }) = _Proxy;

  factory Proxy.fromJson(Map<String, Object?> json) => _$ProxyFromJson(json);
}

@freezed
abstract class Group with _$Group {
  const factory Group({
    required GroupType type,
    @Default([]) List<Proxy> all,
    String? now,
    bool? hidden,
    String? testUrl,
    @Default('') String icon,
    required String name,
  }) = _Group;

  factory Group.fromJson(Map<String, Object?> json) => _$GroupFromJson(json);
}

extension GroupsExt on List<Group> {
  Group? getGroup(String groupName) {
    final index = indexWhere((element) => element.name == groupName);
    return index != -1 ? this[index] : null;
  }

  /// Whether any group leads to a real server. A profile of only DIRECT,
  /// REJECT and groups is valid: its traffic follows the rules directly.
  bool get hasProxy => any(
    (g) => g.all.any(
      (p) => !const [
        'Selector',
        'URLTest',
        'Fallback',
        'LoadBalance',
        'Relay',
        'Direct',
        'Reject',
        'Pass',
      ].contains(p.type),
    ),
  );
}

extension GroupExt on Group {
  String get realNow => now ?? '';

  String getCurrentSelectedName(String proxyName) {
    if (type.isComputedSelected) {
      return realNow.isNotEmpty ? realNow : proxyName;
    }
    return proxyName.isNotEmpty ? proxyName : realNow;
  }
}

final class IpInfo {
  final String ip;
  final String countryCode;

  const IpInfo({required this.ip, required this.countryCode});

  @override
  bool operator ==(Object other) =>
      other is IpInfo && other.ip == ip && other.countryCode == countryCode;

  @override
  int get hashCode => Object.hash(ip, countryCode);

  // Sentinel for default-route REJECT, emitted by libmihomo's probe action.
  // Not an ISO-3166 code; longer than 2 chars to rule out any collision.
  static const rejectedCountryCode = 'REJECT';
  static IpInfo rejected() =>
      const IpInfo(ip: '', countryCode: rejectedCountryCode);

  static IpInfo fromIpInfoIoJson(Map<String, dynamic> json) {
    return switch (json) {
      {'ip': final String ip, 'country': final String country} => IpInfo(
        ip: ip,
        countryCode: country,
      ),
      _ => throw const FormatException('invalid json'),
    };
  }

  static IpInfo fromIpApiCoJson(Map<String, dynamic> json) {
    return switch (json) {
      {'ip': final String ip, 'country_code': final String countryCode} =>
        IpInfo(ip: ip, countryCode: countryCode),
      _ => throw const FormatException('invalid json'),
    };
  }

  static IpInfo fromIpSbJson(Map<String, dynamic> json) {
    return switch (json) {
      {'ip': final String ip, 'country_code': final String countryCode} =>
        IpInfo(ip: ip, countryCode: countryCode),
      _ => throw const FormatException('invalid json'),
    };
  }

  static IpInfo fromIpWhoIsJson(Map<String, dynamic> json) {
    return switch (json) {
      {'ip': final String ip, 'country_code': final String countryCode} =>
        IpInfo(ip: ip, countryCode: countryCode),
      _ => throw const FormatException('invalid json'),
    };
  }

  static IpInfo fromMyIpJson(Map<String, dynamic> json) {
    return switch (json) {
      {'ip': final String ip, 'cc': final String countryCode} => IpInfo(
        ip: ip,
        countryCode: countryCode,
      ),
      _ => throw const FormatException('invalid json'),
    };
  }

  static IpInfo fromIpAPIJson(Map<String, dynamic> json) {
    return switch (json) {
      {'query': final String ip, 'countryCode': final String countryCode} =>
        IpInfo(ip: ip, countryCode: countryCode),
      _ => throw const FormatException('invalid json'),
    };
  }

  static IpInfo fromIdentMeJson(Map<String, dynamic> json) {
    return switch (json) {
      {'ip': final String ip, 'cc': final String countryCode} => IpInfo(
        ip: ip,
        countryCode: countryCode,
      ),
      _ => throw const FormatException('invalid json'),
    };
  }
}

extension IpInfoStatus on IpInfo {
  bool get isRejected => countryCode == IpInfo.rejectedCountryCode;
}

final class Result<T> {
  final T? data;
  final ResultType type;
  final String message;

  const Result({required this.data, required this.type, required this.message});

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is Result<T> &&
      const DeepCollectionEquality().equals(other.data, data) &&
      other.type == type &&
      other.message == message;

  @override
  int get hashCode =>
      Object.hash(const DeepCollectionEquality().hash(data), type, message);

  factory Result.success(T data) =>
      Result(data: data, type: ResultType.success, message: '');

  factory Result.error(String message) =>
      Result(data: null, type: ResultType.error, message: message);
}

extension ResultExt on Result<dynamic> {
  bool get isError => type == ResultType.error;

  bool get isSuccess => type == ResultType.success;
}

@freezed
abstract class Script with _$Script {
  const factory Script({
    required int id,
    required String label,
    required DateTime lastUpdateTime,
  }) = _Script;

  factory Script.fromJson(Map<String, Object?> json) => _$ScriptFromJson(json);

  factory Script.create({required String label}) {
    return Script(
      id: snowflake.id,
      label: label,
      lastUpdateTime: DateTime.now(),
    );
  }
}

extension ScriptsExt on List<Script> {
  Script? get(int? id) {
    if (id == null) {
      return null;
    }
    final index = indexWhere((script) => script.id == id);
    if (index != -1) {
      return this[index];
    }
    return null;
  }
}

Future<String> getScriptRemoteUrlPath(int id) {
  return appPath.getScriptPath('$id.url.json');
}

extension ScriptExt on Script {
  String get fileName => '$id.js';

  Future<String> get path async => await appPath.getScriptPath(id.toString());

  Future<String> get remoteUrlPath async => getScriptRemoteUrlPath(id);

  Future<String?> get remoteUrl async {
    final file = File(await remoteUrlPath);
    if (!await file.exists()) {
      return null;
    }
    try {
      final data = json.decode(await file.readAsString());
      if (data is Map) {
        return data['url'] as String?;
      }
    } catch (_) {
      // Malformed sidecar; fall through to null.
    }
    return null;
  }

  Future<void> saveRemoteUrl(String url) async {
    final file = File(await remoteUrlPath);
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    await file.writeAsString(json.encode({'url': url}));
  }

  Future<void> clearRemoteUrl() async {
    final file = File(await remoteUrlPath);
    await file.safeDelete();
  }

  String get updatingKey => 'script_$id';

  Future<String?> get content async {
    final file = File(await path);
    if (await file.exists()) {
      return file.readAsString();
    }
    return null;
  }

  Future<Script> save(String content) async {
    final file = File(await path);
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    await file.writeAsString(content);
    return copyWith(lastUpdateTime: DateTime.now());
  }

  Future<Script> saveWithPath(String copyPath) async {
    final file = File(await path);
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    await File(copyPath).copy(copyPath);
    return copyWith(lastUpdateTime: DateTime.now());
  }
}

final class DelayState {
  final int delay;
  final bool group;

  const DelayState({required this.delay, required this.group});

  @override
  bool operator ==(Object other) =>
      other is DelayState && other.delay == delay && other.group == group;

  @override
  int get hashCode => Object.hash(delay, group);
}

extension DelayStateExt on DelayState {
  int get priority {
    if (delay > 0) return 0;
    if (delay == 0) return 1;
    return 2;
  }

  int compareTo(DelayState other) {
    if (priority != other.priority) {
      return priority.compareTo(other.priority);
    }
    if (delay != other.delay) {
      return delay.compareTo(other.delay);
    }
    if (group && !other.group) return -1;
    if (!group && other.group) return 1;
    return 0;
  }
}

final class UpdatingMessage {
  final String label;
  final String message;

  const UpdatingMessage({required this.label, required this.message});

  @override
  bool operator ==(Object other) =>
      other is UpdatingMessage &&
      other.label == label &&
      other.message == message;

  @override
  int get hashCode => Object.hash(label, message);
}
