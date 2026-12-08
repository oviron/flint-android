// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_CN locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'zh_CN';

  static String m0(count) => "更新后有 ${count} 个路由目标已不存在";

  static String m1(overlaid, conflicts) =>
      "按应用路由已更新：重新添加 ${overlaid} 条，保留你的 ${conflicts} 条";

  static String m2(count) => "${count} 天前";

  static String m3(label) => "确定删除选中的${label}吗？";

  static String m4(label) => "确定删除当前${label}吗？";

  static String m5(label) => "${label}详情";

  static String m6(app, route) => "${app} → ${route}";

  static String m7(count, group) => "${count} 个应用现在经「${group}」：订阅中已没有对应的场景或分组";

  static String m8(mode, count) => "${mode} · 已改 ${count} 个";

  static String m9(name) => "「${name}」及其规则将被删除。";

  static String m10(count) => "每 ${count} 分钟";

  static String m11(time) => "${time}修改";

  static String m12(count) => "${count} 个分组";

  static String m13(word) => "任何包含「${word}」的地址";

  static String m14(names) => "包括子域名：${names}";

  static String m15(names) => "用于 ${names}";

  static String m16(count) => "${count} 个列表";

  static String m17(error) => "无法读取配置：${error}";

  static String m18(mode) => "模式：${mode}";

  static String m19(names, count) => "${names} 等另外 ${count} 个";

  static String m20(first, second) => "${first} 和 ${second}";

  static String m21(count) => "${count} 个节点";

  static String m22(name) => "已添加：${name}";

  static String m23(mode) => "不经服务器，但仍在 VPN 隧道内。「${mode}」模式可将应用移出隧道。";

  static String m24(rule, route) => "${rule} → ${route}";

  static String m25(count) => "${count} 条规则";

  static String m26(error) => "内核未接受：${error}";

  static String m27(names) => "${names} 使用";

  static String m28(names) => "无法删除：${names} 正在使用";

  static String m29(count) => "场景：${count} 条规则";

  static String m30(count) => "场景 · ${count} 条规则";

  static String m31(count) => "${count} 个场景";

  static String m32(target) => "有备用 MATCH：${target}";

  static String m33(target) => "备用 MATCH：${target}。用于主目标无法承载的 UDP，可在 YAML 中修改。";

  static String m34(count) => "${count} 个订阅";

  static String m35(error) => "更新失败：${error}";

  static String m36(time) => "${time}更新";

  static String m37(names) => "${names} 使用";

  static String m38(names) => "使用者：${names}";

  static String m39(type) => "不符合「${type}」";

  static String m40(label) => "${label}不能为空";

  static String m41(label) => "${label}当前已存在";

  static String m42(upstream) => "基于 ${upstream} (GPL-3.0)，自 2026 年起独立修改 · 无担保";

  static String m43(name) => "打开分组 ${name}";

  static String m44(count) => "${count} 小时前";

  static String m45(ip) => "检测时会通过 HTTPS 将 ${ip} 发送给下方各服务，以查询其归属、风险和网络类型。";

  static String m46(version) => "内核 ${version}";

  static String m47(version) => "所选 ${version} 加载失败";

  static String m48(version) => "所选 ${version} 未能加载";

  static String m49(count) => "${count} 分钟前";

  static String m50(count) => "${count} 个月前";

  static String m51(ssid) => "Wi-Fi「${ssid}」";

  static String m52(label) => "暂无${label}";

  static String m53(label) => "${label}必须为数字";

  static String m54(name) => "当前经由 ${name}";

  static String m55(name) => "已固定 ${name}";

  static String m56(label) => "${label} 必须在 1024 到 49151 之间";

  static String m57(count) => "${count} 个分组";

  static String m58(count) => "${count} 个节点";

  static String m59(source) => "经由 ${source}";

  static String m60(count) => "${count} 个服务器";

  static String m61(count) => "已选择 ${count} 项";

  static String m62(code) => "服务器返回 HTTP ${code}";

  static String m63(count) => "${Intl.plural(count, other: '剩余${count}天')}";

  static String m64(count) => "${Intl.plural(count, other: '剩余${count}小时')}";

  static String m65(value) => "剩余${value}";

  static String m66(app) => "用 ${app} 的数据替换此处的全部数据？Android 权限按应用授予，之后会重新询问。";

  static String m67(app) => "从 ${app} 迁移";

  static String m68(version) => "Flint ${version} 可用";

  static String m69(version) => "更新到 ${version}";

  static String m70(label) => "${label}必须为URL";

  static String m71(count) => "${count} 年前";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("关于"),
    "account": MessageLookupByLibrary.simpleMessage("账号"),
    "actionApply": MessageLookupByLibrary.simpleMessage("应用"),
    "actionBack": MessageLookupByLibrary.simpleMessage("返回"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("取消"),
    "actionClear": MessageLookupByLibrary.simpleMessage("清除"),
    "actionClose": MessageLookupByLibrary.simpleMessage("关闭"),
    "actionDiscard": MessageLookupByLibrary.simpleMessage("不保存"),
    "actionDone": MessageLookupByLibrary.simpleMessage("完成"),
    "actionMore": MessageLookupByLibrary.simpleMessage("更多"),
    "actionReset": MessageLookupByLibrary.simpleMessage("重置"),
    "actionSave": MessageLookupByLibrary.simpleMessage("保存"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("撤销"),
    "add": MessageLookupByLibrary.simpleMessage("添加"),
    "addProfile": MessageLookupByLibrary.simpleMessage("添加配置"),
    "addRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "addedRules": MessageLookupByLibrary.simpleMessage("附加规则"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV服务器地址"),
    "addressTip": MessageLookupByLibrary.simpleMessage("请输入有效的WebDAV地址"),
    "advanced": MessageLookupByLibrary.simpleMessage("高级"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApplications": MessageLookupByLibrary.simpleMessage("所有应用"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允许应用绕过VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("开启后部分应用可绕过VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("局域网代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允许通过局域网访问代理"),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "appRoutingSearchHint": MessageLookupByLibrary.simpleMessage("搜索应用"),
    "appearance": MessageLookupByLibrary.simpleMessage("外观"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("追加系统DNS"),
    "appendSystemDnsTip": MessageLookupByLibrary.simpleMessage("强制为配置附加系统DNS"),
    "application": MessageLookupByLibrary.simpleMessage("应用程序"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改应用程序相关设置"),
    "auto": MessageLookupByLibrary.simpleMessage("自动"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "每天检查一次 GitHub 发布版本",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("切换节点时断开连接"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "更换代理节点时关闭现有连接，使新连接使用新节点",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("打开应用时连接"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("应用启动时立即建立隧道"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "若要在应用处于后台时自动切换，请始终允许访问位置信息。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage("备份与恢复"),
    "backupAndRestoreDesc": MessageLookupByLibrary.simpleMessage(
      "通过WebDAV或者文件同步数据",
    ),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "该备份来自更新版本的应用，请先更新本应用",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("备份成功"),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage("正在检查更新…"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除数据"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "comingSoon": MessageLookupByLibrary.simpleMessage("即将推出"),
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage("确定要清除所有数据？"),
    "confirmDeleteWebDAV": MessageLookupByLibrary.simpleMessage(
      "删除 WebDAV 配置？",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage("确定要强制崩溃核心？"),
    "connected": MessageLookupByLibrary.simpleMessage("已连接"),
    "connecting": MessageLookupByLibrary.simpleMessage("连接中..."),
    "connection": MessageLookupByLibrary.simpleMessage("连接"),
    "connections": MessageLookupByLibrary.simpleMessage("连接"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看当前连接数据"),
    "connectivity": MessageLookupByLibrary.simpleMessage("连通性："),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("内容主题"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage("控制全局附加规则"),
    "copy": MessageLookupByLibrary.simpleMessage("复制"),
    "copyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("复制成功"),
    "core": MessageLookupByLibrary.simpleMessage("内核"),
    "coreDesc": MessageLookupByLibrary.simpleMessage(
      "端口、IPv6、hosts、find-process、geodata loader、test URL",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心状态"),
    "crashReporting": MessageLookupByLibrary.simpleMessage("崩溃报告"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "creationTime": MessageLookupByLibrary.simpleMessage("创建时间"),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("仪表盘"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析DNS服务器"),
    "defaultText": MessageLookupByLibrary.simpleMessage("默认"),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delayTest": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "基于 mihomo 的 Android 代理客户端。开源、无广告、无遥测。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("目标地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目标地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目标IP ASN"),
    "details": m5,
    "detailsSection": MessageLookupByLibrary.simpleMessage("详细"),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方api，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "添加包含诊断操作的开发者屏幕。",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "diagnostics": MessageLookupByLibrary.simpleMessage("诊断"),
    "direct": MessageLookupByLibrary.simpleMessage("直连"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免责声明"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint 是基于 GNU GPL-3.0 许可发布的自由开源软件，按“原样”提供，不提供任何担保。请自行遵守适用法律法规。",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("已断开"),
    "dnsBehaviorSection": MessageLookupByLibrary.simpleMessage("行为"),
    "dnsCoreSection": MessageLookupByLibrary.simpleMessage("核心"),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新DNS相关设置"),
    "dnsFakeIpSection": MessageLookupByLibrary.simpleMessage("Fake-IP"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS劫持"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS模式"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("要覆写的键"),
    "dnsOverrideKeysAll": MessageLookupByLibrary.simpleMessage(
      "全部：用应用的 DNS 配置替换配置文件的",
    ),
    "dnsOverrideKeysNone": MessageLookupByLibrary.simpleMessage(
      "暂无：保持配置文件的 DNS 不变",
    ),
    "dnsOverrideKeysTip": MessageLookupByLibrary.simpleMessage(
      "只有勾选的键会替换配置文件的值。修改某项设置会自动勾选它的键。",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS 查询"),
    "dnsQueriesDesc": MessageLookupByLibrary.simpleMessage("核心处理的最近 DNS 查询"),
    "dnsServersSection": MessageLookupByLibrary.simpleMessage("服务器"),
    "dnsSourceAppFallback": MessageLookupByLibrary.simpleMessage(
      "配置文件没有自己的 DNS，因此使用下方设置",
    ),
    "dnsSourceAppOverride": MessageLookupByLibrary.simpleMessage(
      "下方选中的 DNS 键将覆盖配置文件",
    ),
    "dnsSourceProfile": MessageLookupByLibrary.simpleMessage(
      "配置文件已自带 DNS。开启后才会应用下方选中的键",
    ),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通过"),
    "download": MessageLookupByLibrary.simpleMessage("下载"),
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("优先于应用"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("添加条件"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("所有应用"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("比较内容"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("允许"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage("应用名称或包名"),
    "edAAppRouted": m6,
    "edAAppliesAtOnce": MessageLookupByLibrary.simpleMessage("立即生效，可在下方提示中撤销。"),
    "edAApps": MessageLookupByLibrary.simpleMessage("应用"),
    "edAAppsHiddenText": MessageLookupByLibrary.simpleMessage(
      "手机向 Flint 隐藏了部分应用。允许读取已安装应用列表即可全部显示。",
    ),
    "edAAppsHiddenTitle": MessageLookupByLibrary.simpleMessage("部分应用被隐藏"),
    "edAAppsMenu": MessageLookupByLibrary.simpleMessage("更多：系统应用、重置"),
    "edAAppsRerouted": m7,
    "edAAppsSummary": m8,
    "edAAutoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "edAAutoUpdateOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "edABothText": MessageLookupByLibrary.simpleMessage(
      "配置同时包含「仅这些」和「除这些外」。实际按去掉排除项的「仅这些」运行。请修正后再编辑。",
    ),
    "edABothTitle": MessageLookupByLibrary.simpleMessage("同时设置了两个应用列表"),
    "edAChangeInApps": MessageLookupByLibrary.simpleMessage("在「应用」中更改"),
    "edAChanged": MessageLookupByLibrary.simpleMessage("已修改"),
    "edACmpDomain": MessageLookupByLibrary.simpleMessage("仅此域名"),
    "edACmpKeyword": MessageLookupByLibrary.simpleMessage("包含词"),
    "edACmpRegex": MessageLookupByLibrary.simpleMessage("正则"),
    "edACmpSuffix": MessageLookupByLibrary.simpleMessage("包括子域名"),
    "edACompareAs": MessageLookupByLibrary.simpleMessage("地址比较方式"),
    "edACreate": MessageLookupByLibrary.simpleMessage("创建"),
    "edACustomInterval": MessageLookupByLibrary.simpleMessage("其他间隔…"),
    "edADeleteRule": MessageLookupByLibrary.simpleMessage("删除规则"),
    "edADeleteScenario": MessageLookupByLibrary.simpleMessage("删除场景"),
    "edADeleteScenarioText": m9,
    "edADiscardText": MessageLookupByLibrary.simpleMessage("规则未填完，无法保存。"),
    "edADiscardTitle": MessageLookupByLibrary.simpleMessage("不保存就离开？"),
    "edADropConditions": MessageLookupByLibrary.simpleMessage("去掉端口和网络"),
    "edAEditorSubtitleFile": MessageLookupByLibrary.simpleMessage("配置 · 本地文件"),
    "edAEditorSubtitleUrl": MessageLookupByLibrary.simpleMessage("配置 · 订阅链接"),
    "edAEvery6Hours": MessageLookupByLibrary.simpleMessage("每 6 小时"),
    "edAEveryDay": MessageLookupByLibrary.simpleMessage("每天一次"),
    "edAEveryHour": MessageLookupByLibrary.simpleMessage("每小时"),
    "edAEveryMinutes": m10,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("每周一次"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage("其他所有"),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage("继续按主规则"),
    "edAFile": MessageLookupByLibrary.simpleMessage("文件"),
    "edAFileChanged": m11,
    "edAFix": MessageLookupByLibrary.simpleMessage("修正"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage("地理数据库中没有规则里的分类或国家"),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("知道了"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("分组"),
    "edAGroupsCount": m12,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("仅此域名"),
    "edAHelpKeyword": m13,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("包括子域名"),
    "edAHelpSuffixKnown": m14,
    "edAIfNothingMatched": MessageLookupByLibrary.simpleMessage("如果都不匹配"),
    "edAKeepFileText": MessageLookupByLibrary.simpleMessage("否则下次订阅更新会替换此文件。"),
    "edAKeepFileTitle": MessageLookupByLibrary.simpleMessage("关闭自动更新？"),
    "edAListDomains": MessageLookupByLibrary.simpleMessage("域名"),
    "edAListInRules": MessageLookupByLibrary.simpleMessage("规则"),
    "edAListIps": MessageLookupByLibrary.simpleMessage("IP"),
    "edAListMixed": MessageLookupByLibrary.simpleMessage("混合"),
    "edAListOwnLink": MessageLookupByLibrary.simpleMessage("自定义链接"),
    "edAListPasted": MessageLookupByLibrary.simpleMessage("粘贴"),
    "edAListUsedIn": m15,
    "edAListsCount": m16,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "列表是来自链接的一组域名或 IP。规则中通过「按列表」使用。",
    ),
    "edALoadFailed": m17,
    "edAMatchWhen": MessageLookupByLibrary.simpleMessage("匹配条件"),
    "edAMinutes": MessageLookupByLibrary.simpleMessage("分钟"),
    "edAModeAll": MessageLookupByLibrary.simpleMessage("全部"),
    "edAModeAllHint": MessageLookupByLibrary.simpleMessage("所有应用都走 VPN。"),
    "edAModeExcept": MessageLookupByLibrary.simpleMessage("排除"),
    "edAModeExceptHint": MessageLookupByLibrary.simpleMessage(
      "除所选应用外，所有应用都走 VPN。",
    ),
    "edAModeSelected": MessageLookupByLibrary.simpleMessage("已选"),
    "edAModeSelectedHint": MessageLookupByLibrary.simpleMessage(
      "只有所选应用走 VPN，其余绕过。",
    ),
    "edAModeSwitched": m18,
    "edAMore": MessageLookupByLibrary.simpleMessage("更多"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("更精确"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage("端口、网络、比较方式"),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage("覆写、YAML、导出"),
    "edANamesMore": m19,
    "edANamesTwo": m20,
    "edANetAny": MessageLookupByLibrary.simpleMessage("任意"),
    "edANeverUpdated": MessageLookupByLibrary.simpleMessage("尚未更新"),
    "edANewList": MessageLookupByLibrary.simpleMessage("新列表"),
    "edANewRule": MessageLookupByLibrary.simpleMessage("新规则"),
    "edANewScenario": MessageLookupByLibrary.simpleMessage("新场景"),
    "edANoApps": MessageLookupByLibrary.simpleMessage("未找到应用"),
    "edANoLists": MessageLookupByLibrary.simpleMessage("配置中没有列表。请在「列表」页添加。"),
    "edANoLists2": MessageLookupByLibrary.simpleMessage("还没有列表"),
    "edANoResolve": MessageLookupByLibrary.simpleMessage("仅按 IP 匹配"),
    "edANoResolveHint": MessageLookupByLibrary.simpleMessage("不解析域名的 IP"),
    "edANoRules": MessageLookupByLibrary.simpleMessage("还没有规则"),
    "edANoRulesText": MessageLookupByLibrary.simpleMessage("所有流量都按「其他所有」处理。"),
    "edANoScenarioForCombined": MessageLookupByLibrary.simpleMessage(
      "组合规则不能发往场景",
    ),
    "edANoScenarios": MessageLookupByLibrary.simpleMessage("还没有场景"),
    "edANobodyUses": MessageLookupByLibrary.simpleMessage("没有应用使用"),
    "edANodes": MessageLookupByLibrary.simpleMessage("节点"),
    "edANodesCount": m21,
    "edANotFound": MessageLookupByLibrary.simpleMessage("该配置已不存在"),
    "edANotUsed": MessageLookupByLibrary.simpleMessage("未使用"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage("未找到"),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("全部条件"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("都不满足"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("任一条件"),
    "edAOtherType": MessageLookupByLibrary.simpleMessage("其他类型…"),
    "edAOverride": MessageLookupByLibrary.simpleMessage("覆写"),
    "edAPickApp": MessageLookupByLibrary.simpleMessage("选择应用"),
    "edAPickCategory": MessageLookupByLibrary.simpleMessage("选择分类"),
    "edAPickCountry": MessageLookupByLibrary.simpleMessage("选择国家"),
    "edAPortAny": MessageLookupByLibrary.simpleMessage("任意"),
    "edAPortInvalid": MessageLookupByLibrary.simpleMessage("1 到 65535"),
    "edAPresetAdded": m22,
    "edAPresetLan": MessageLookupByLibrary.simpleMessage("局域网"),
    "edAPresetQuic": MessageLookupByLibrary.simpleMessage("QUIC、STUN、DoT"),
    "edAPresetSystem": MessageLookupByLibrary.simpleMessage("系统服务"),
    "edAPresetTorrent": MessageLookupByLibrary.simpleMessage("BitTorrent"),
    "edAPresets": MessageLookupByLibrary.simpleMessage("预设"),
    "edAProfileName": MessageLookupByLibrary.simpleMessage("配置名称"),
    "edARename": MessageLookupByLibrary.simpleMessage("重命名"),
    "edAReplaceFile": MessageLookupByLibrary.simpleMessage("替换文件"),
    "edAResetApps": MessageLookupByLibrary.simpleMessage("重置"),
    "edAResetAppsConfirm": MessageLookupByLibrary.simpleMessage(
      "所有应用将恢复为模式的默认设置。",
    ),
    "edARouteBlock": MessageLookupByLibrary.simpleMessage("阻止"),
    "edARouteBlockHint": MessageLookupByLibrary.simpleMessage("应用将无法联网"),
    "edARouteByRules": MessageLookupByLibrary.simpleMessage("按规则"),
    "edARouteByRulesHint": MessageLookupByLibrary.simpleMessage("由规则和「其他所有」决定"),
    "edARouteDirectHint": MessageLookupByLibrary.simpleMessage("直连，不走隧道"),
    "edARouteDirectly": MessageLookupByLibrary.simpleMessage("直连"),
    "edARouteDirectlyHint": m23,
    "edARouteGroupHint": MessageLookupByLibrary.simpleMessage("经配置中的此分组"),
    "edARouteSheetCrumb": MessageLookupByLibrary.simpleMessage("应用流量的去向"),
    "edARouteVpnHint": MessageLookupByLibrary.simpleMessage("应用的全部流量经服务器"),
    "edARuleAdded": MessageLookupByLibrary.simpleMessage("规则已添加"),
    "edARuleDeleted": MessageLookupByLibrary.simpleMessage("规则已删除"),
    "edARuleMoved": MessageLookupByLibrary.simpleMessage("规则已移动"),
    "edARuleRouted": m24,
    "edARules": MessageLookupByLibrary.simpleMessage("规则"),
    "edARulesCount": m25,
    "edARulesHint": MessageLookupByLibrary.simpleMessage("从上到下检查，直到第一个匹配。"),
    "edASaveFailed": m26,
    "edAScenarioGoes": m27,
    "edAScenarioInUse": m28,
    "edAScenarioMenu": MessageLookupByLibrary.simpleMessage("更多：重命名、删除"),
    "edAScenarioName": MessageLookupByLibrary.simpleMessage("场景名称"),
    "edAScenarioRulesHint": m29,
    "edAScenarioSubtitle": m30,
    "edAScenariosCount": m31,
    "edAScenariosHint": MessageLookupByLibrary.simpleMessage(
      "场景是一组独立的规则，可作为应用或规则的「去向」。",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("搜索"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("搜索应用"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("搜索规则"),
    "edASegLists": MessageLookupByLibrary.simpleMessage("列表"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("场景"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("显示系统应用"),
    "edASpareMatch": m32,
    "edASpareMatchHint": m33,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("地址"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("按列表"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("订阅"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage("订阅链接"),
    "edASubscriptionsCount": m34,
    "edASwitch": MessageLookupByLibrary.simpleMessage("切换"),
    "edATurnOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "edATypeApp": MessageLookupByLibrary.simpleMessage("应用"),
    "edATypeAppPath": MessageLookupByLibrary.simpleMessage("应用路径"),
    "edATypeAppPathRegex": MessageLookupByLibrary.simpleMessage("正则应用路径"),
    "edATypeAppPathWildcard": MessageLookupByLibrary.simpleMessage("通配应用路径"),
    "edATypeAppRegex": MessageLookupByLibrary.simpleMessage("正则应用名"),
    "edATypeAppWildcard": MessageLookupByLibrary.simpleMessage("通配应用名"),
    "edATypeAsn": MessageLookupByLibrary.simpleMessage("网络运营商（ASN）"),
    "edATypeChip": MessageLookupByLibrary.simpleMessage("类型"),
    "edATypeComposite": MessageLookupByLibrary.simpleMessage("组合"),
    "edATypeCountry": MessageLookupByLibrary.simpleMessage("国家"),
    "edATypeDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "edATypeGeosite": MessageLookupByLibrary.simpleMessage("地理分类"),
    "edATypeIp": MessageLookupByLibrary.simpleMessage("IP 段"),
    "edATypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP 后缀"),
    "edATypeKeyword": MessageLookupByLibrary.simpleMessage("地址中的词"),
    "edATypeList": MessageLookupByLibrary.simpleMessage("列表"),
    "edATypeNetwork": MessageLookupByLibrary.simpleMessage("网络"),
    "edATypeOther": MessageLookupByLibrary.simpleMessage("规则"),
    "edATypePort": MessageLookupByLibrary.simpleMessage("端口"),
    "edATypeRegex": MessageLookupByLibrary.simpleMessage("正则地址"),
    "edATypeSrcAsn": MessageLookupByLibrary.simpleMessage("源运营商（ASN）"),
    "edATypeSrcCountry": MessageLookupByLibrary.simpleMessage("源国家"),
    "edATypeSrcIp": MessageLookupByLibrary.simpleMessage("源 IP"),
    "edATypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage("源 IP 后缀"),
    "edATypeSrcPort": MessageLookupByLibrary.simpleMessage("源端口"),
    "edATypeSuffix": MessageLookupByLibrary.simpleMessage("域名及子域名"),
    "edATypeUid": MessageLookupByLibrary.simpleMessage("用户 ID（UID）"),
    "edATypeWildcard": MessageLookupByLibrary.simpleMessage("通配域名"),
    "edAUpdateFailed": m35,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("立即更新"),
    "edAUpdatedAgo": m36,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("这不是链接"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "更新时，其场景、列表和分组会被替换，应用路由会保留。需要保留的规则请添加到「更多 → 覆写」。",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage("订阅会替换部分修改"),
    "edAUsedBy": m37,
    "edAUsedByTitle": m38,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage("不像地址、IP、国家或应用"),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage("地址、IP、国家或应用"),
    "edAValueNotType": m39,
    "edAWhat": MessageLookupByLibrary.simpleMessage("匹配"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(" · 按输入识别，可更改"),
    "edAWhere": MessageLookupByLibrary.simpleMessage("去向"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("编辑全局规则"),
    "editRule": MessageLookupByLibrary.simpleMessage("编辑规则"),
    "emptyTip": m40,
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "engine": MessageLookupByLibrary.simpleMessage("引擎"),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "existsTip": m41,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "expand": MessageLookupByLibrary.simpleMessage("标准"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("导出日志"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表现力"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("外部获取"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fakeip过滤"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fakeip范围"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上传配置文件"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage("所有连接"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "仅在配置文件 YAML 未指定 find-process-mode 时使用。对每个连接查找应用会增加耗电。",
    ),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage("仅在规则需要时"),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要强制重启核心吗？"),
    "forkOf": m42,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果缤纷"),
    "generalSettings": MessageLookupByLibrary.simpleMessage("通用设置"),
    "geoAutoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "geoDatabases": MessageLookupByLibrary.simpleMessage("地理数据库"),
    "geoDatabasesDesc": MessageLookupByLibrary.simpleMessage(
      "GeoIP、GeoSite、MMDB、ASN 更新",
    ),
    "geoUpdateDaily": MessageLookupByLibrary.simpleMessage("每天"),
    "geoUpdateEvery3Days": MessageLookupByLibrary.simpleMessage("每 3 天"),
    "geoUpdateOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "geoUpdateWeekly": MessageLookupByLibrary.simpleMessage("每周"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低内存模式"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("开启将使用Geo低内存加载器"),
    "global": MessageLookupByLibrary.simpleMessage("全局"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("前往配置脚本"),
    "groupNow": MessageLookupByLibrary.simpleMessage("当前"),
    "groupOpen": m43,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "应用在后台时不显示在最近任务列表中",
    ),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加Hosts"),
    "hoursAgo": m44,
    "iconStyle": MessageLookupByLibrary.simpleMessage("图标样式"),
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("从URL导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过URL导入"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("应用内日志缓冲"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "在日志页保留最近事件（内部缓冲，与 adb logcat 分开）",
    ),
    "inUse": MessageLookupByLibrary.simpleMessage("正在使用"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "备份中包含 WebDAV 凭据",
    ),
    "includeDavCredsInBackupDesc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。仅在信任备份存放的存储时开启。",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("长期有效"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("内网 IP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage("无效备份文件"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 地址"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("存在滥用举报"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("标记"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("所属组织"),
    "ipQualityCheck": MessageLookupByLibrary.simpleMessage("IP 质量检测"),
    "ipQualityCheckAction": MessageLookupByLibrary.simpleMessage("开始检测"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage("所有服务均未返回结果"),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("良好"),
    "ipQualityIntro": m45,
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("质量"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("一般"),
    "ipQualityResult": MessageLookupByLibrary.simpleMessage("结果"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("重试"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("有风险"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("服务"),
    "ipSourceFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage("IP 不一致"),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("未返回类型"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("请求过于频繁"),
    "ipType": MessageLookupByLibrary.simpleMessage("类型"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("商业"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("机房"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("移动网络"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("住宅"),
    "ipv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("开启后将可以接收IPv6流量"),
    "ja": MessageLookupByLibrary.simpleMessage("日语"),
    "justNow": MessageLookupByLibrary.simpleMessage("刚刚"),
    "key": MessageLookupByLibrary.simpleMessage("键"),
    "language": MessageLookupByLibrary.simpleMessage("语言"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("测量中"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("测试延迟"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("ms"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage("未测延迟"),
    "launchAndBackground": MessageLookupByLibrary.simpleMessage("启动与后台"),
    "layout": MessageLookupByLibrary.simpleMessage("布局"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage("法律声明"),
    "libActive": MessageLookupByLibrary.simpleMessage("使用中"),
    "libAvailable": MessageLookupByLibrary.simpleMessage("可用"),
    "libBundled": MessageLookupByLibrary.simpleMessage("内置（默认）"),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("内置"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("内置"),
    "libCore": m46,
    "libDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("不兼容（内核版本过旧）"),
    "libInstalled": MessageLookupByLibrary.simpleMessage("已安装"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("已安装"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("加载发行版失败"),
    "libLoadFailed": m47,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("需要更新应用"),
    "libNotAttached": m48,
    "libRefresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "libReset": MessageLookupByLibrary.simpleMessage("重置为内置"),
    "libRunning": MessageLookupByLibrary.simpleMessage("运行中"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("无法确定"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "切换将重新加载内核并断开当前连接。是否继续？",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage("切换内核版本"),
    "libUse": MessageLookupByLibrary.simpleMessage("使用"),
    "libraryVersion": MessageLookupByLibrary.simpleMessage("内核版本"),
    "libraryVersionDesc": MessageLookupByLibrary.simpleMessage(
      "下载并切换 mihomo 内核版本",
    ),
    "license": MessageLookupByLibrary.simpleMessage("许可证"),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "list": MessageLookupByLibrary.simpleMessage("列表"),
    "listen": MessageLookupByLibrary.simpleMessage("监听"),
    "local": MessageLookupByLibrary.simpleMessage("本地"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到本地"),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "为了识别您的Wi-Fi网络名称，Android需要位置权限。我们仅用于读取SSID，不会保存坐标。",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage("位置权限"),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "已授予权限，但设备的定位服务已关闭。请在系统设置中开启定位，以便读取 Wi-Fi 网络名称。",
    ),
    "loggingDesc": MessageLookupByLibrary.simpleMessage(
      "logcat 详细程度、文件输出、应用内缓冲",
    ),
    "loggingFileEnabled": MessageLookupByLibrary.simpleMessage("写入日志文件"),
    "loggingFileEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "追加到应用专属外部目录中按大小轮转的文件",
    ),
    "loggingFileLevel": MessageLookupByLibrary.simpleMessage("文件级别"),
    "loggingFileLevelDesc": MessageLookupByLibrary.simpleMessage("文件 sink 的过滤"),
    "loggingFilePathLabel": MessageLookupByLibrary.simpleMessage("文件路径"),
    "loggingFileRotationHint": MessageLookupByLibrary.simpleMessage(
      "5 MB 轮转,保留 5 个文件 (.log + .1 .. .4)",
    ),
    "loggingFileSection": MessageLookupByLibrary.simpleMessage("持久文件"),
    "loggingHintAdb": MessageLookupByLibrary.simpleMessage(
      "ADB 提示：adb pull <文件路径>（无需 root 即可拉取）",
    ),
    "loggingInAppSection": MessageLookupByLibrary.simpleMessage("应用内查看器"),
    "loggingLogcatLevel": MessageLookupByLibrary.simpleMessage("logcat 级别"),
    "loggingLogcatLevelDesc": MessageLookupByLibrary.simpleMessage(
      "常开 logcat sink 的过滤。查看：adb logcat -s libclash:V libclash-stderr:V proxy:V Flint:V flutter:V",
    ),
    "loggingLogcatSection": MessageLookupByLibrary.simpleMessage(
      "Android logcat (adb)",
    ),
    "loggingOpenViewer": MessageLookupByLibrary.simpleMessage("打开日志查看器"),
    "loggingSourceLevel": MessageLookupByLibrary.simpleMessage("来源日志级别"),
    "loggingSourceLevelDesc": MessageLookupByLibrary.simpleMessage(
      "mihomo 输出的最高详细度。下面的每个 sink 过滤不能高于此设置。",
    ),
    "loggingSourceSection": MessageLookupByLibrary.simpleMessage("来源"),
    "loggingTitle": MessageLookupByLibrary.simpleMessage("日志"),
    "logs": MessageLookupByLibrary.simpleMessage("日志"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("日志捕获记录"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "loose": MessageLookupByLibrary.simpleMessage("宽松"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("最小化而非退出"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "返回键将应用切换到后台而不是关闭",
    ),
    "minutesAgo": m49,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "monthsAgo": m50,
    "more": MessageLookupByLibrary.simpleMessage("更多"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析域名"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "按域名指定域名服务器，多个用逗号分隔",
    ),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改网络相关设置"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("网络检测"),
    "networkException": MessageLookupByLibrary.simpleMessage("网络异常，请检查连接后重试"),
    "networkRulesActionNoProfile": MessageLookupByLibrary.simpleMessage("不切换"),
    "networkRulesActionProfile": MessageLookupByLibrary.simpleMessage("配置"),
    "networkRulesActionShortLeave": MessageLookupByLibrary.simpleMessage("保持"),
    "networkRulesActionShortOff": MessageLookupByLibrary.simpleMessage("关"),
    "networkRulesActionShortOn": MessageLookupByLibrary.simpleMessage("开"),
    "networkRulesAdd": MessageLookupByLibrary.simpleMessage("添加规则"),
    "networkRulesAddCondition": MessageLookupByLibrary.simpleMessage("添加条件"),
    "networkRulesConditionAnyCellular": MessageLookupByLibrary.simpleMessage(
      "移动网络",
    ),
    "networkRulesConditionAnyEthernet": MessageLookupByLibrary.simpleMessage(
      "以太网",
    ),
    "networkRulesConditionAnyWifi": MessageLookupByLibrary.simpleMessage(
      "任意 Wi-Fi",
    ),
    "networkRulesConditionEdit": MessageLookupByLibrary.simpleMessage("编辑条件"),
    "networkRulesConditionNegate": MessageLookupByLibrary.simpleMessage(
      "非（取反）",
    ),
    "networkRulesConditionProfileIs": MessageLookupByLibrary.simpleMessage(
      "配置：",
    ),
    "networkRulesConditionWifiNamed": MessageLookupByLibrary.simpleMessage(
      "指定 Wi-Fi",
    ),
    "networkRulesConditionsLabel": MessageLookupByLibrary.simpleMessage("条件"),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage("删除此规则？"),
    "networkRulesDefaultActionTitle": MessageLookupByLibrary.simpleMessage(
      "当没有规则匹配时",
    ),
    "networkRulesDefaultLeave": MessageLookupByLibrary.simpleMessage("保持不变"),
    "networkRulesDefaultTurnOff": MessageLookupByLibrary.simpleMessage(
      "关闭 VPN",
    ),
    "networkRulesDefaultTurnOn": MessageLookupByLibrary.simpleMessage("开启 VPN"),
    "networkRulesDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "networkRulesDisable": MessageLookupByLibrary.simpleMessage("禁用"),
    "networkRulesEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "networkRulesEmpty": MessageLookupByLibrary.simpleMessage("添加第一条规则"),
    "networkRulesEnable": MessageLookupByLibrary.simpleMessage("启用网络规则"),
    "networkRulesEnableShort": MessageLookupByLibrary.simpleMessage("启用"),
    "networkRulesInvalidRule": MessageLookupByLibrary.simpleMessage(
      "不支持的条件，请更新应用",
    ),
    "networkRulesJoinAnd": MessageLookupByLibrary.simpleMessage("且"),
    "networkRulesJoinOr": MessageLookupByLibrary.simpleMessage("或"),
    "networkRulesMatchAll": MessageLookupByLibrary.simpleMessage("全部匹配"),
    "networkRulesMatchAny": MessageLookupByLibrary.simpleMessage("任一匹配"),
    "networkRulesNetNone": MessageLookupByLibrary.simpleMessage("无网络"),
    "networkRulesNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "networkRulesNetWifiNamed": m51,
    "networkRulesOverrideActive": MessageLookupByLibrary.simpleMessage(
      "手动选择将保留至网络变化",
    ),
    "networkRulesPermissionBanner": MessageLookupByLibrary.simpleMessage(
      "网络规则需要 Wi-Fi 权限以匹配 SSID",
    ),
    "networkRulesStatusLabel": MessageLookupByLibrary.simpleMessage("当前决策"),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage("网络规则"),
    "networkRulesVpnKeep": MessageLookupByLibrary.simpleMessage("保持"),
    "networkRulesVpnOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "networkRulesVpnOn": MessageLookupByLibrary.simpleMessage("开启"),
    "networkRulesWifiMatchContains": MessageLookupByLibrary.simpleMessage("包含"),
    "networkRulesWifiMatchExact": MessageLookupByLibrary.simpleMessage("精确"),
    "networkRulesWifiMatchPrefix": MessageLookupByLibrary.simpleMessage("前缀"),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("网络速度"),
    "networkType": MessageLookupByLibrary.simpleMessage("网络类型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noInfo": MessageLookupByLibrary.simpleMessage("暂无信息"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noProxy": MessageLookupByLibrary.simpleMessage("没有可用的代理"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析IP"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("没有配置文件,请先添加配置文件"),
    "nullTip": m52,
    "numberTip": m53,
    "onlyIcon": MessageLookupByLibrary.simpleMessage("仅图标"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "otherBuild": MessageLookupByLibrary.simpleMessage("其他构建"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆写"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆写DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "决定内核使用哪份 DNS：配置文件的还是应用的",
    ),
    "overrideMode": MessageLookupByLibrary.simpleMessage("覆写模式"),
    "overrideScript": MessageLookupByLibrary.simpleMessage("覆写脚本"),
    "palette": MessageLookupByLibrary.simpleMessage("调色板"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("有未应用的更改"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("允许"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("暂不允许"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage("需要权限"),
    "pinAction": MessageLookupByLibrary.simpleMessage("固定"),
    "pinNowVia": m54,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "pinned": MessageLookupByLibrary.simpleMessage("已固定"),
    "pinnedNode": m55,
    "pirateIcon": MessageLookupByLibrary.simpleMessage("弗林特船长图标"),
    "pirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "在系统支持的位置（启动器、启动画面、磁贴和通知）使用海盗图标",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定WebDAV"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portTip": m56,
    "powerConnect": MessageLookupByLibrary.simpleMessage("连接"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("断开连接"),
    "preferH3": MessageLookupByLibrary.simpleMessage("优先 H3"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("优先使用DOH的http/3"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "privacyAndSecurity": MessageLookupByLibrary.simpleMessage("隐私与安全"),
    "process": MessageLookupByLibrary.simpleMessage("进程"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileGroupCount": m57,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改,是否关闭自动更新 ",
    ),
    "profileNodeCount": m58,
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "project": MessageLookupByLibrary.simpleMessage("项目"),
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理链"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理域名服务器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析代理节点的域名"),
    "proxyNameserverPolicy": MessageLookupByLibrary.simpleMessage("代理域名服务器策略"),
    "proxyNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "按域名指定解析代理服务器的域名服务器，多个用逗号分隔",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("修剪缓存"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("纯黑模式"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "已识别二维码，但它不是订阅、链接或配置",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage("未在图片中找到二维码"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二维码"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描二维码获取配置文件"),
    "quickStartFailedBody": MessageLookupByLibrary.simpleMessage(
      "密钥已连接，但网页无法加载。",
    ),
    "quickStartFailedTitle": MessageLookupByLibrary.simpleMessage(
      "无法通过此密钥连接互联网",
    ),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("已导入"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage("粘贴的内容中未找到服务器"),
    "quickStartPasteHint": MessageLookupByLibrary.simpleMessage(
      "粘贴服务商发给你的链接、二维码或代码",
    ),
    "quickStartPasteKey": MessageLookupByLibrary.simpleMessage("粘贴你的密钥"),
    "quickStartTryAgain": MessageLookupByLibrary.simpleMessage("重试"),
    "quickStartUseDifferent": MessageLookupByLibrary.simpleMessage("换用其他密钥"),
    "quickStartVerified": MessageLookupByLibrary.simpleMessage("已验证"),
    "quickStartVerifying": MessageLookupByLibrary.simpleMessage("正在检查连接…"),
    "quickTileAdded": MessageLookupByLibrary.simpleMessage("磁贴已添加"),
    "quickTileCollapsePanel": MessageLookupByLibrary.simpleMessage(
      "点按后收起快捷设置面板",
    ),
    "quickTileCollapsePanelDesc": MessageLookupByLibrary.simpleMessage(
      "关闭后可在不收起面板的情况下切换磁贴",
    ),
    "quickTileDesc": MessageLookupByLibrary.simpleMessage("在手电筒旁添加 Flint 开关"),
    "quickTileManual": MessageLookupByLibrary.simpleMessage(
      "请从快捷设置编辑器添加：完全下拉通知栏，点按铅笔图标，将 Flint 拖入",
    ),
    "quickTileNotAdded": MessageLookupByLibrary.simpleMessage("未添加磁贴"),
    "quickTileTitle": MessageLookupByLibrary.simpleMessage("快捷设置磁贴"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir端口"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "releases": MessageLookupByLibrary.simpleMessage("Releases"),
    "remote": MessageLookupByLibrary.simpleMessage("远程"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到WebDAV"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("远程目标"),
    "request": MessageLookupByLibrary.simpleMessage("请求"),
    "requests": MessageLookupByLibrary.simpleMessage("请求"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("查看最近请求记录"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage("恢复默认设置？"),
    "resetSection": MessageLookupByLibrary.simpleMessage("重置"),
    "resetTip": MessageLookupByLibrary.simpleMessage("确定要重置吗?"),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage("CPU 时间"),
    "resourceUsageDesc": MessageLookupByLibrary.simpleMessage(
      "本应用实际消耗的 CPU、唤醒锁与流量",
    ),
    "resourceUsageExplainer": MessageLookupByLibrary.simpleMessage(
      "Android 的电池页面几乎看不到 VPN：经隧道转发的流量计入发起请求的应用而非隧道本身，而本应用在熄屏后就会释放唤醒锁。此处数字来自系统自身的按应用计数器。",
    ),
    "resourceUsageSinceBoot": MessageLookupByLibrary.simpleMessage("自设备启动起"),
    "resourceUsageSinceConnect": MessageLookupByLibrary.simpleMessage("自本次连接起"),
    "resourceUsageTitle": MessageLookupByLibrary.simpleMessage("资源占用"),
    "resourceUsageTraffic": MessageLookupByLibrary.simpleMessage("流量"),
    "resourceUsageTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 与移动网络，按系统计入本应用的口径",
    ),
    "resourceUsageUnavailable": MessageLookupByLibrary.simpleMessage(
      "系统未返回本应用的用量数据。",
    ),
    "resourceUsageWakeLock": MessageLookupByLibrary.simpleMessage("唤醒锁"),
    "resourceUsageWakeLockDesc": MessageLookupByLibrary.simpleMessage(
      "仅在亮屏时持有，进入 Doze 即释放",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage("统计区间"),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "本报告覆盖的电池供电时长",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("资源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部资源相关信息"),
    "resourcesUpToDate": MessageLookupByLibrary.simpleMessage("资源已是最新"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS连接跟随rules,需配置proxy-server-nameserver",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要重启核心吗？"),
    "restore": MessageLookupByLibrary.simpleMessage("恢复"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage("恢复所有数据"),
    "restoreException": MessageLookupByLibrary.simpleMessage("恢复异常"),
    "restoreFromFileDesc": MessageLookupByLibrary.simpleMessage("通过文件恢复数据"),
    "restoreFromWebDAVDesc": MessageLookupByLibrary.simpleMessage(
      "通过WebDAV恢复数据",
    ),
    "restoreOnlyProfiles": MessageLookupByLibrary.simpleMessage("仅恢复订阅"),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("恢复策略"),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage("兼容"),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage("覆盖"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage("恢复成功"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("路由地址"),
    "routeAddressBypassPrivateHint": MessageLookupByLibrary.simpleMessage(
      "Bypass private 模式下不使用",
    ),
    "routeAddressDesc": MessageLookupByLibrary.simpleMessage("配置监听路由地址"),
    "routeBlock": MessageLookupByLibrary.simpleMessage("拦截"),
    "routeDirect": MessageLookupByLibrary.simpleMessage("绕过 VPN"),
    "routeMode": MessageLookupByLibrary.simpleMessage("路由模式"),
    "routeMode_bypassPrivate": MessageLookupByLibrary.simpleMessage("绕过私有路由地址"),
    "routeMode_config": MessageLookupByLibrary.simpleMessage("使用配置"),
    "routeViaVpn": MessageLookupByLibrary.simpleMessage("走 VPN"),
    "routingAddList": MessageLookupByLibrary.simpleMessage("添加列表"),
    "routingAddServer": MessageLookupByLibrary.simpleMessage("添加服务器"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("高级"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage("无法应用更改"),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage("混合规则"),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage("IP 段"),
    "routingCreateGroup": MessageLookupByLibrary.simpleMessage("创建分组"),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "无法删除：仍在使用中。请先移除引用。",
    ),
    "routingEditGroup": MessageLookupByLibrary.simpleMessage("编辑分组"),
    "routingEditProxy": MessageLookupByLibrary.simpleMessage("编辑服务器"),
    "routingGroupAuto": MessageLookupByLibrary.simpleMessage("自动（最快）"),
    "routingGroupBehavior": MessageLookupByLibrary.simpleMessage("模式"),
    "routingGroupFailover": MessageLookupByLibrary.simpleMessage("故障转移"),
    "routingGroupFilter": MessageLookupByLibrary.simpleMessage("过滤器（正则）"),
    "routingGroupFilterHint": MessageLookupByLibrary.simpleMessage(
      "例如 main|premium",
    ),
    "routingGroupHidden": MessageLookupByLibrary.simpleMessage("隐藏"),
    "routingGroupInterval": MessageLookupByLibrary.simpleMessage("测试间隔（秒）"),
    "routingGroupLazy": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "routingGroupManual": MessageLookupByLibrary.simpleMessage("手动选择"),
    "routingGroupNameHint": MessageLookupByLibrary.simpleMessage("分组名称"),
    "routingGroupSource": MessageLookupByLibrary.simpleMessage("来源"),
    "routingGroupSourceServers": MessageLookupByLibrary.simpleMessage("选择服务器"),
    "routingGroupSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "来自订阅",
    ),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage("健康检查 URL"),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage("容差 (ms)"),
    "routingGroupVia": m59,
    "routingGroups": MessageLookupByLibrary.simpleMessage("分组"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage("无法读取该链接"),
    "routingListName": MessageLookupByLibrary.simpleMessage("列表名称"),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage("切换模式？"),
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("暂无分组"),
    "routingNoServers": MessageLookupByLibrary.simpleMessage("暂无服务器"),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage("每行一个域名"),
    "routingProxies": MessageLookupByLibrary.simpleMessage("代理"),
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "该高级分组请在 YAML 中编辑",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage("路由规则"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage("已添加服务器"),
    "routingServerCount": m60,
    "routingServerHint": MessageLookupByLibrary.simpleMessage("粘贴链接或订阅URL"),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "已跳过部分不支持类型的节点",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("按国家"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("通过链接"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage("粘贴域名"),
    "routingSubscription": MessageLookupByLibrary.simpleMessage("订阅"),
    "routingSubscriptionAdded": MessageLookupByLibrary.simpleMessage("已添加订阅"),
    "routingSubscriptionUrl": MessageLookupByLibrary.simpleMessage("订阅 URL"),
    "routingSwitchBodyAll": MessageLookupByLibrary.simpleMessage(
      "所有应用都将通过 VPN，没有例外。切换时连接会中断一秒。",
    ),
    "routingSwitchBodyAllExcept": MessageLookupByLibrary.simpleMessage(
      "除所选应用外，全部通过 VPN。切换时连接会中断一秒。",
    ),
    "routingSwitchBodyOnlySelected": MessageLookupByLibrary.simpleMessage(
      "只有所选应用通过 VPN，其余直连。切换时连接会中断一秒。",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("俄语"),
    "rule": MessageLookupByLibrary.simpleMessage("规则"),
    "ruleName": MessageLookupByLibrary.simpleMessage("规则名称"),
    "ruleNameOptional": MessageLookupByLibrary.simpleMessage("名称（可选）"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("规则提供者"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否保存更改？"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("保存更改？"),
    "script": MessageLookupByLibrary.simpleMessage("脚本"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "脚本模式，使用外部扩展脚本，提供一键覆写配置的能力",
    ),
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("脚本已更新"),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectedCountTitle": m61,
    "serverHttpError": m62,
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "shrink": MessageLookupByLibrary.simpleMessage("紧凑"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊规则"),
    "speed": MessageLookupByLibrary.simpleMessage("速度"),
    "stackMode": MessageLookupByLibrary.simpleMessage("栈模式"),
    "standard": MessageLookupByLibrary.simpleMessage("标准"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "标准模式，覆写基本配置，提供简单追加规则能力",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("关闭后将使用系统DNS"),
    "stop": MessageLookupByLibrary.simpleMessage("暂停"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "subDaysLeft": m63,
    "subExpired": MessageLookupByLibrary.simpleMessage("已过期"),
    "subHoursLeft": m64,
    "subRemaining": m65,
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("设置系统代理"),
    "tab": MessageLookupByLibrary.simpleMessage("标签页"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("选项卡动画"),
    "tabAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "标签页之间平滑滑动（仅限移动端布局）",
    ),
    "tabHome": MessageLookupByLibrary.simpleMessage("主页"),
    "tabServers": MessageLookupByLibrary.simpleMessage("服务器"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("设置"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("开启后允许TCP并发"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测速链接"),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主题色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("设置深色模式，调整色彩"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "tight": MessageLookupByLibrary.simpleMessage("紧凑"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tools": MessageLookupByLibrary.simpleMessage("工具"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "traffic": MessageLookupByLibrary.simpleMessage("流量"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "transferConfirm": m66,
    "transferFrom": m67,
    "transferFromDesc": MessageLookupByLibrary.simpleMessage(
      "此处的所有配置和设置将被替换为对方的数据",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage("数据已迁移"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("未知网络错误"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "upToDate": MessageLookupByLibrary.simpleMessage("已是最新版本"),
    "updateAvailable": m68,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage("检查更新失败"),
    "updateDownloading": MessageLookupByLibrary.simpleMessage("正在下载更新…"),
    "updateInstall": MessageLookupByLibrary.simpleMessage("安装"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage("安装更新失败"),
    "updateInstalling": MessageLookupByLibrary.simpleMessage("正在安装更新…"),
    "updateLater": MessageLookupByLibrary.simpleMessage("稍后"),
    "updateOpenSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "updatePermissionBody": MessageLookupByLibrary.simpleMessage(
      "Android 需要授予 Flint 安装未知应用的权限。请在设置中允许后返回。",
    ),
    "updatePermissionTitle": MessageLookupByLibrary.simpleMessage("允许安装应用"),
    "updateReleaseBuildsOnly": MessageLookupByLibrary.simpleMessage(
      "仅正式发布版本支持应用内更新",
    ),
    "updateTapToInstall": MessageLookupByLibrary.simpleMessage("点击查看并安装"),
    "updateToVersion": m69,
    "updates": MessageLookupByLibrary.simpleMessage("更新"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过URL获取配置文件"),
    "urlTip": m70,
    "useHosts": MessageLookupByLibrary.simpleMessage("使用Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系统Hosts"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("自定义"),
    "userAgentDesc": MessageLookupByLibrary.simpleMessage("更新订阅和提供者时发送"),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "仅限单行可打印 ASCII 字符",
    ),
    "userInterface": MessageLookupByLibrary.simpleMessage("用户界面"),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "通过VpnService自动路由系统所有流量",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "正在重新连接以应用更改。当前连接会短暂中断。",
    ),
    "vpnSettings": MessageLookupByLibrary.simpleMessage("VPN 设置"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV配置"),
    "yearsAgo": m71,
    "zh_CN": MessageLookupByLibrary.simpleMessage("中文简体"),
  };
}
