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

  static String m6(key, name) => "“${name}”的 ${key}：正则表达式有误";

  static String m7(name, section) => "列表“${name}”的类型不适用于 ${section} 设置";

  static String m8(key, name, reason) => "节点“${name}”的 ${key}：${reason}";

  static String m9(line) => "规则“${line}”缺少目标";

  static String m10(group) => "无法删除：分组 ${group} 将变为空，而规则引用了它";

  static String m11(node) => "无法删除：节点 ${node} 通过该组连接";

  static String m12(number) => "无法删除：规则 ${number} 引用了该组";

  static String m13(scenario) => "无法删除：场景 ${scenario} 引用了该组";

  static String m14(section) => "无法删除：配置的 ${section} 设置引用了它";

  static String m15(name, node) => "无法删除：节点 ${node} 通过 ${name} 连接";

  static String m16(name) => "无法删除：${name} 被“其余全部”使用";

  static String m17(name, number) => "无法删除：${name} 被规则 ${number} 使用";

  static String m18(name, scenario) => "无法删除：${name} 被场景 ${scenario} 使用";

  static String m19(group) => "无法删除：覆写中的“经由 VPN”规则通过分组 ${group}";

  static String m20(seconds) => "每 ${seconds} 秒检查一次";

  static String m21(profile) => "${profile} · 生成的配置";

  static String m22(error) => "核心未接受：${error}";

  static String m23(names) => "循环引用：${names}";

  static String m24(next) => "这是当前使用的配置：${next} 将成为当前配置。此操作无法撤销。";

  static String m25(name) => "删除 ${name}？";

  static String m26(profile) => "删除 ${profile}？";

  static String m27(count) => "删除 (${count})";

  static String m28(name) => "已删除：${name}";

  static String m29(name) => "场景 ${name}";

  static String m30(name) => "复制 ${name}";

  static String m31(name) => "已添加副本：${name}";

  static String m32(count) => "${count} 个条目";

  static String m33(profile) => "将 ${profile} 保存到文件";

  static String m34(profile) => "${profile} · 用于此配置";

  static String m35(name) => "来自订阅 ${name}";

  static String m36(count) => "${count} 个分组";

  static String m37(profile) => "分组 · ${profile}";

  static String m38(field) => "隐藏 ${field}";

  static String m39(section) => "此类型不适用：配置的 ${section} 设置使用了该列表";

  static String m40(number) => "无法重命名：规则 ${number} 以只能在 YAML 中修改的方式引用了该列表";

  static String m41(scenario) => "无法重命名：场景 ${scenario} 以只能在 YAML 中修改的方式引用了该列表";

  static String m42(profile) => "${profile} · 规则";

  static String m43(number) => "无法删除：规则 ${number} 使用了该列表";

  static String m44(scenario) => "无法删除：场景 ${scenario} 使用了该列表";

  static String m45(name) => "配置中没有名为“${name}”的项";

  static String m46(mode) => "模式 ${mode}";

  static String m47(name) => "更多：${name}";

  static String m48(profile) => "添加到 ${profile}";

  static String m49(count) => "${count} 个节点";

  static String m50(profile) => "节点 · ${profile}";

  static String m51(count) => "已添加 ${count} 个节点";

  static String m52(mode) => "更新后仍保留的自定义规则 · ${mode}";

  static String m53(path) => "路径 ${path}";

  static String m54(mask) => "密钥和 short-id：${mask}";

  static String m55(name) => "从分组中移除 ${name}";

  static String m56(count) => "已删除 ${count} 条规则";

  static String m57(field) => "显示 ${field}";

  static String m58(ago) => "更新于 ${ago}";

  static String m59(number) => "规则 ${number}";

  static String m60(dest) => "规则 → ${dest}";

  static String m61(name, dest) => "场景 ${name} → ${dest}";

  static String m62(text, count) => "${text} 等另外 ${count} 处";

  static String m63(profile) => "${profile} · 编辑";

  static String m64(label) => "${label}不能为空";

  static String m65(label) => "${label}当前已存在";

  static String m66(upstream) => "基于 ${upstream} (GPL-3.0)，自 2026 年起独立修改 · 无担保";

  static String m67(name) => "打开分组 ${name}";

  static String m68(count) => "${count} 小时前";

  static String m69(ip) => "检测时会通过 HTTPS 将 ${ip} 发送给下方各服务，以查询其归属、风险和网络类型。";

  static String m70(version) => "内核 ${version}";

  static String m71(version) => "所选 ${version} 加载失败";

  static String m72(version) => "所选 ${version} 未能加载";

  static String m73(count) => "${count} 分钟前";

  static String m74(count) => "${count} 个月前";

  static String m75(ssid) => "Wi-Fi「${ssid}」";

  static String m76(label) => "暂无${label}";

  static String m77(label) => "${label}必须为数字";

  static String m78(name) => "当前经由 ${name}";

  static String m79(name) => "已固定 ${name}";

  static String m80(label) => "${label} 必须在 1024 到 49151 之间";

  static String m81(count) => "${count} 个分组";

  static String m82(count) => "${count} 个节点";

  static String m83(count) => "${count} 条规则";

  static String m84(count) => "${count} 个列表";

  static String m85(count) => "${count} 个场景";

  static String m86(count) => "${count} 条规则";

  static String m87(count) => "${count} 个服务器";

  static String m88(count) => "已选择 ${count} 项";

  static String m89(code) => "服务器返回 HTTP ${code}";

  static String m90(count) => "${Intl.plural(count, other: '剩余${count}天')}";

  static String m91(count) => "${Intl.plural(count, other: '剩余${count}小时')}";

  static String m92(value) => "剩余${value}";

  static String m93(app) => "用 ${app} 的数据替换此处的全部数据？Android 权限按应用授予，之后会重新询问。";

  static String m94(app) => "从 ${app} 迁移";

  static String m95(version) => "Flint ${version} 可用";

  static String m96(version) => "更新到 ${version}";

  static String m97(label) => "${label}必须为URL";

  static String m98(count) => "${count} 年前";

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
    "appListRestrictedBody": MessageLookupByLibrary.simpleMessage(
      "此手机向 Flint 隐藏了部分已安装应用。请在 Flint 的权限中允许“获取已安装应用列表”以显示全部应用。",
    ),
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
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔（分钟）"),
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
    "edBAdd": MessageLookupByLibrary.simpleMessage("添加"),
    "edBAddByLink": MessageLookupByLibrary.simpleMessage("粘贴链接或订阅 URL"),
    "edBAddByLinkSub": MessageLookupByLibrary.simpleMessage(
      "vless://、ss://、trojan://… 订阅会添加其全部节点",
    ),
    "edBAddByQr": MessageLookupByLibrary.simpleMessage("二维码"),
    "edBAddByQrSub": MessageLookupByLibrary.simpleMessage("用相机扫描"),
    "edBAddManually": MessageLookupByLibrary.simpleMessage("手动"),
    "edBAddManuallySub": MessageLookupByLibrary.simpleMessage("填写地址、端口和密钥"),
    "edBAddNode": MessageLookupByLibrary.simpleMessage("添加节点"),
    "edBAddSubscription": MessageLookupByLibrary.simpleMessage("添加订阅"),
    "edBAddToGroup": MessageLookupByLibrary.simpleMessage("添加到分组"),
    "edBAlsoNodes": MessageLookupByLibrary.simpleMessage("另含节点"),
    "edBApplyRefused": MessageLookupByLibrary.simpleMessage(
      "此修改后配置未能启动，仍在运行之前的配置",
    ),
    "edBApplyRefusedKeptNewer": MessageLookupByLibrary.simpleMessage(
      "此修改后配置未能启动，且文件在此期间已更新：保留新文件",
    ),
    "edBBadFilter": m6,
    "edBBadListKind": m7,
    "edBBadNode": m8,
    "edBBadRule": m9,
    "edBBlockedCascade": m10,
    "edBBlockedGroupChain": m11,
    "edBBlockedGroupFallback": MessageLookupByLibrary.simpleMessage(
      "无法删除：“其余全部”引用了该组",
    ),
    "edBBlockedGroupRule": m12,
    "edBBlockedGroupScenario": m13,
    "edBBlockedLast": MessageLookupByLibrary.simpleMessage("无法删除：配置将没有节点或分组"),
    "edBBlockedSection": m14,
    "edBBlockedServerChain": m15,
    "edBBlockedServerFallback": m16,
    "edBBlockedServerRule": m17,
    "edBBlockedServerScenario": m18,
    "edBBlockedVpnRules": m19,
    "edBCheckDefault": MessageLookupByLibrary.simpleMessage("默认检查间隔"),
    "edBCheckEvery": m20,
    "edBCommaList": MessageLookupByLibrary.simpleMessage("用逗号分隔多个值"),
    "edBCompiledSubtitle": m21,
    "edBContentsDomains": MessageLookupByLibrary.simpleMessage("域名"),
    "edBContentsDomainsHint": MessageLookupByLibrary.simpleMessage(
      "每行一个域名；子域名也会匹配",
    ),
    "edBContentsIpHint": MessageLookupByLibrary.simpleMessage("每行一个 IP 地址或子网"),
    "edBContentsMixed": MessageLookupByLibrary.simpleMessage("混合"),
    "edBContentsMixedHint": MessageLookupByLibrary.simpleMessage(
      "每行一条规则，例如 DOMAIN-SUFFIX,example.com",
    ),
    "edBCopied": MessageLookupByLibrary.simpleMessage("已复制"),
    "edBCopy": MessageLookupByLibrary.simpleMessage("复制"),
    "edBCoreRefused": m22,
    "edBCreateGroup": MessageLookupByLibrary.simpleMessage("创建分组"),
    "edBCycle": m23,
    "edBDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "edBDeleteActiveProfileText": m24,
    "edBDeleteConfirm": m25,
    "edBDeleteLastProfileText": MessageLookupByLibrary.simpleMessage(
      "这是唯一的配置：VPN 将关闭。此操作无法撤销。",
    ),
    "edBDeleteProfile": MessageLookupByLibrary.simpleMessage("删除配置"),
    "edBDeleteProfileSubtitle": MessageLookupByLibrary.simpleMessage("会先确认"),
    "edBDeleteProfileText": MessageLookupByLibrary.simpleMessage(
      "配置及其设置将被删除，且无法撤销。",
    ),
    "edBDeleteProfileTitle": m26,
    "edBDeleteSelected": m27,
    "edBDeleted": m28,
    "edBDestScenario": m29,
    "edBDuplicate": MessageLookupByLibrary.simpleMessage("复制"),
    "edBDuplicateNode": m30,
    "edBDuplicated": m31,
    "edBEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "edBEntryCount": m32,
    "edBErrEntries": MessageLookupByLibrary.simpleMessage("请至少添加一个条目"),
    "edBErrFilter": MessageLookupByLibrary.simpleMessage("正则表达式有误"),
    "edBErrLink": MessageLookupByLibrary.simpleMessage("请输入链接"),
    "edBErrName": MessageLookupByLibrary.simpleMessage("请输入名称"),
    "edBErrNameTaken": MessageLookupByLibrary.simpleMessage("该名称已被使用"),
    "edBErrNoMembers": MessageLookupByLibrary.simpleMessage("请至少添加一个节点"),
    "edBErrNoSubscription": MessageLookupByLibrary.simpleMessage("请至少添加一个订阅"),
    "edBErrPort": MessageLookupByLibrary.simpleMessage("端口范围为 1 到 65535"),
    "edBErrRealityKey": MessageLookupByLibrary.simpleMessage(
      "Reality 密钥应为 43 个 base64url 字符",
    ),
    "edBErrRequired": MessageLookupByLibrary.simpleMessage("此协议需要填写"),
    "edBErrServer": MessageLookupByLibrary.simpleMessage("请输入地址"),
    "edBErrShortId": MessageLookupByLibrary.simpleMessage(
      "short-id 应为最多 16 位、偶数个十六进制数字",
    ),
    "edBErrSsKey": MessageLookupByLibrary.simpleMessage("密钥与此加密方式不匹配"),
    "edBErrUnsupported": MessageLookupByLibrary.simpleMessage("核心不支持此值"),
    "edBExport": MessageLookupByLibrary.simpleMessage("导出"),
    "edBExportSubtitle": m33,
    "edBExported": MessageLookupByLibrary.simpleMessage("已保存到文件"),
    "edBFieldCipher": MessageLookupByLibrary.simpleMessage("加密方式"),
    "edBFieldCongestion": MessageLookupByLibrary.simpleMessage("拥塞控制"),
    "edBFieldDown": MessageLookupByLibrary.simpleMessage("下载速度"),
    "edBFieldFingerprint": MessageLookupByLibrary.simpleMessage("指纹"),
    "edBFieldMode": MessageLookupByLibrary.simpleMessage("模式"),
    "edBFieldName": MessageLookupByLibrary.simpleMessage("名称"),
    "edBFieldNetwork": MessageLookupByLibrary.simpleMessage("网络"),
    "edBFieldObfs": MessageLookupByLibrary.simpleMessage("混淆"),
    "edBFieldObfsPassword": MessageLookupByLibrary.simpleMessage("混淆密码"),
    "edBFieldPacketEncoding": MessageLookupByLibrary.simpleMessage("数据包编码"),
    "edBFieldPassword": MessageLookupByLibrary.simpleMessage("密码"),
    "edBFieldPath": MessageLookupByLibrary.simpleMessage("路径"),
    "edBFieldPort": MessageLookupByLibrary.simpleMessage("端口"),
    "edBFieldRealityKey": MessageLookupByLibrary.simpleMessage("公钥"),
    "edBFieldServer": MessageLookupByLibrary.simpleMessage("地址"),
    "edBFieldServiceName": MessageLookupByLibrary.simpleMessage("服务名称"),
    "edBFieldSkipCert": MessageLookupByLibrary.simpleMessage("跳过证书验证"),
    "edBFieldSni": MessageLookupByLibrary.simpleMessage("服务器名称 (SNI)"),
    "edBFieldType": MessageLookupByLibrary.simpleMessage("类型"),
    "edBFieldUdpRelay": MessageLookupByLibrary.simpleMessage("UDP 中继模式"),
    "edBFieldUp": MessageLookupByLibrary.simpleMessage("上传速度"),
    "edBFind": MessageLookupByLibrary.simpleMessage("查找"),
    "edBFineTune": MessageLookupByLibrary.simpleMessage("细节设置"),
    "edBForThisProfile": m34,
    "edBFromSubscription": m35,
    "edBGlobalRules": MessageLookupByLibrary.simpleMessage("适用于所有配置的规则"),
    "edBGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage("还没有通用规则"),
    "edBGlobalRulesSubtitle": MessageLookupByLibrary.simpleMessage("设置 › 高级"),
    "edBGroupChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "打开期间分组已更改（订阅已更新？）。请重新打开",
    ),
    "edBGroupCount": m36,
    "edBGroupMember": MessageLookupByLibrary.simpleMessage("分组"),
    "edBGroupMenu": MessageLookupByLibrary.simpleMessage("更多：复制、删除"),
    "edBGroupSubtitle": m37,
    "edBGroupYamlSubtitle": MessageLookupByLibrary.simpleMessage("分组 · YAML"),
    "edBGroupsEmpty": MessageLookupByLibrary.simpleMessage("还没有分组"),
    "edBGroupsEmptyText": MessageLookupByLibrary.simpleMessage(
      "分组为规则选择节点：自动选择或由您选择",
    ),
    "edBGroupsTitle": MessageLookupByLibrary.simpleMessage("分组"),
    "edBHideField": m38,
    "edBHowToPick": MessageLookupByLibrary.simpleMessage("如何选择节点"),
    "edBLinkField": MessageLookupByLibrary.simpleMessage("链接或 URL"),
    "edBListByLink": MessageLookupByLibrary.simpleMessage("通过链接"),
    "edBListChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "打开期间列表已更改（订阅已更新？）。请重新打开",
    ),
    "edBListContents": MessageLookupByLibrary.simpleMessage("包含内容"),
    "edBListEntries": MessageLookupByLibrary.simpleMessage("条目"),
    "edBListEntriesHint": MessageLookupByLibrary.simpleMessage("每行一个"),
    "edBListFromFile": MessageLookupByLibrary.simpleMessage("来自文件"),
    "edBListKindBlocked": m39,
    "edBListLink": MessageLookupByLibrary.simpleMessage("链接"),
    "edBListLoadFile": MessageLookupByLibrary.simpleMessage("从文件加载"),
    "edBListLocalFile": MessageLookupByLibrary.simpleMessage("配置旁的文件"),
    "edBListLocalFileHint": MessageLookupByLibrary.simpleMessage(
      "条目保存在文件中；此处只能更改内容类型",
    ),
    "edBListMixedMrs": MessageLookupByLibrary.simpleMessage(
      ".mrs 文件只能包含域名或 IP，请选择其中一种",
    ),
    "edBListNotLoaded": MessageLookupByLibrary.simpleMessage("连接此配置后统计"),
    "edBListRenameBlockedRule": m40,
    "edBListRenameBlockedScenario": m41,
    "edBListSource": MessageLookupByLibrary.simpleMessage("来源"),
    "edBListSubtitle": m42,
    "edBListTitle": MessageLookupByLibrary.simpleMessage("列表"),
    "edBListUsedByRule": m43,
    "edBListUsedByScenario": m44,
    "edBMissingReference": m45,
    "edBModeAuto": MessageLookupByLibrary.simpleMessage("自动"),
    "edBModeAutoHint": MessageLookupByLibrary.simpleMessage("自动选择延迟最低的节点"),
    "edBModeFallback": MessageLookupByLibrary.simpleMessage("备用"),
    "edBModeFallbackHint": MessageLookupByLibrary.simpleMessage("按顺序使用第一个可用节点"),
    "edBModeManual": MessageLookupByLibrary.simpleMessage("手动"),
    "edBModeManualHint": MessageLookupByLibrary.simpleMessage(
      "在“服务器”标签页中由您选择节点",
    ),
    "edBModeScript": MessageLookupByLibrary.simpleMessage("脚本"),
    "edBModeStandard": MessageLookupByLibrary.simpleMessage("标准"),
    "edBModeValue": m46,
    "edBMoreFor": m47,
    "edBMoreOptions": MessageLookupByLibrary.simpleMessage("更多选项"),
    "edBMoreTitle": MessageLookupByLibrary.simpleMessage("更多"),
    "edBMoveDown": MessageLookupByLibrary.simpleMessage("下移"),
    "edBMoveUp": MessageLookupByLibrary.simpleMessage("上移"),
    "edBNewGroup": MessageLookupByLibrary.simpleMessage("新分组"),
    "edBNewList": MessageLookupByLibrary.simpleMessage("新列表"),
    "edBNewNode": MessageLookupByLibrary.simpleMessage("新节点"),
    "edBNoSubscriptions": MessageLookupByLibrary.simpleMessage("此配置没有订阅"),
    "edBNodeAddCrumb": m48,
    "edBNodeChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "打开期间节点已更改（订阅已更新？）。请重新打开",
    ),
    "edBNodeCount": m49,
    "edBNodeSubtitle": m50,
    "edBNodeYamlSubtitle": MessageLookupByLibrary.simpleMessage("节点 · YAML"),
    "edBNodesAdded": m51,
    "edBNodesEmpty": MessageLookupByLibrary.simpleMessage("还没有节点"),
    "edBNodesEmptyText": MessageLookupByLibrary.simpleMessage(
      "粘贴链接或订阅，或手动填写节点",
    ),
    "edBNodesSearchHint": MessageLookupByLibrary.simpleMessage("搜索节点"),
    "edBNodesTitle": MessageLookupByLibrary.simpleMessage("节点"),
    "edBNoneYet": MessageLookupByLibrary.simpleMessage("暂无"),
    "edBNotSavedTitle": MessageLookupByLibrary.simpleMessage("未保存"),
    "edBNotSet": MessageLookupByLibrary.simpleMessage("未设置"),
    "edBNotUsed": MessageLookupByLibrary.simpleMessage("尚未使用"),
    "edBNothingFound": MessageLookupByLibrary.simpleMessage("未找到"),
    "edBNothingToAdd": MessageLookupByLibrary.simpleMessage("所有项目都已在分组中"),
    "edBOnUpdateApps": MessageLookupByLibrary.simpleMessage("应用路由"),
    "edBOnUpdateReplace": MessageLookupByLibrary.simpleMessage("会被替换"),
    "edBOnUpdateReplaced": MessageLookupByLibrary.simpleMessage(
      "来自订阅的节点、分组、规则、场景和列表（包括您的修改）",
    ),
    "edBOnUpdateRules": MessageLookupByLibrary.simpleMessage("此页面上的规则"),
    "edBOnUpdateStay": MessageLookupByLibrary.simpleMessage("保留"),
    "edBOnUpdateTitle": MessageLookupByLibrary.simpleMessage("通过链接更新时"),
    "edBOpenNodeYaml": MessageLookupByLibrary.simpleMessage("打开节点的 YAML"),
    "edBOverride": MessageLookupByLibrary.simpleMessage("覆写"),
    "edBOverrideSubtitle": m52,
    "edBOwnRules": MessageLookupByLibrary.simpleMessage("自定义规则"),
    "edBPathValue": m53,
    "edBProfileChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "保存期间配置已更改。请重新打开并重做修改",
    ),
    "edBRealitySubtitle": m54,
    "edBRedoStep": MessageLookupByLibrary.simpleMessage("重做"),
    "edBRefreshList": MessageLookupByLibrary.simpleMessage("更新列表"),
    "edBRemoveFromGroup": m55,
    "edBResult": MessageLookupByLibrary.simpleMessage("结果"),
    "edBRuleBadValue": MessageLookupByLibrary.simpleMessage("与该类型不匹配"),
    "edBRuleDeleted": MessageLookupByLibrary.simpleMessage("规则已删除"),
    "edBRuleEdit": MessageLookupByLibrary.simpleMessage("规则"),
    "edBRuleMoved": MessageLookupByLibrary.simpleMessage("规则已移动"),
    "edBRuleNew": MessageLookupByLibrary.simpleMessage("新规则"),
    "edBRuleType": MessageLookupByLibrary.simpleMessage("规则类型"),
    "edBRuleValue": MessageLookupByLibrary.simpleMessage("地址、IP、国家或应用"),
    "edBRuleWhere": MessageLookupByLibrary.simpleMessage("发往"),
    "edBRulesDeleted": m56,
    "edBSaved": MessageLookupByLibrary.simpleMessage("已保存"),
    "edBScriptHint": MessageLookupByLibrary.simpleMessage(
      "脚本会收到组装好的配置并可以修改它。配置本身不会改变。",
    ),
    "edBScriptPickAnother": MessageLookupByLibrary.simpleMessage(
      "所选脚本无法使用，此模式尚未启用。请选择其他脚本",
    ),
    "edBScripts": MessageLookupByLibrary.simpleMessage("脚本"),
    "edBScriptsEmpty": MessageLookupByLibrary.simpleMessage("还没有脚本"),
    "edBScriptsManage": MessageLookupByLibrary.simpleMessage("管理脚本"),
    "edBSectionTls": MessageLookupByLibrary.simpleMessage("加密"),
    "edBSelect": MessageLookupByLibrary.simpleMessage("选择"),
    "edBSelectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "edBShow": MessageLookupByLibrary.simpleMessage("显示"),
    "edBShowField": m57,
    "edBSourcePick": MessageLookupByLibrary.simpleMessage("选择节点"),
    "edBSourceSubscription": MessageLookupByLibrary.simpleMessage("来自订阅"),
    "edBStandardHint": MessageLookupByLibrary.simpleMessage(
      "您的规则会添加到配置中，并在配置自身的规则之前匹配。配置本身不会改变。",
    ),
    "edBSubscriptionsSection": MessageLookupByLibrary.simpleMessage("来自订阅"),
    "edBTransport": MessageLookupByLibrary.simpleMessage("传输"),
    "edBUndoConflict": MessageLookupByLibrary.simpleMessage("无法撤销：配置之后已被更改"),
    "edBUndoStep": MessageLookupByLibrary.simpleMessage("撤销一步"),
    "edBUnknownType": MessageLookupByLibrary.simpleMessage(
      "表单不支持该协议：其余字段请在 YAML 中编辑",
    ),
    "edBUpdatedAgo": m58,
    "edBUsed": MessageLookupByLibrary.simpleMessage("使用位置"),
    "edBUsedInRule": m59,
    "edBUsedInRules": m60,
    "edBUsedInScenario": m61,
    "edBUsedMore": m62,
    "edBYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "edBYamlEditing": m63,
    "edBYamlMenu": MessageLookupByLibrary.simpleMessage("更多：复制、导出"),
    "edBYamlNotMap": MessageLookupByLibrary.simpleMessage("需要 YAML 映射"),
    "edBYamlSubtitle": MessageLookupByLibrary.simpleMessage("查看和编辑整个配置"),
    "edBYamlUpdateWarning": MessageLookupByLibrary.simpleMessage(
      "通过链接更新会覆盖修改。需要保留的请放到",
    ),
    "edBYamlUpdateWarningLink": MessageLookupByLibrary.simpleMessage("覆写"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editRule": MessageLookupByLibrary.simpleMessage("编辑规则"),
    "emptyTip": m64,
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "engine": MessageLookupByLibrary.simpleMessage("引擎"),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "existsTip": m65,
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
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("文件有修改，是否保存修改"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage("所有连接"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "仅在配置文件 YAML 未指定 find-process-mode 时使用。对每个连接查找应用会增加耗电。",
    ),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage("仅在规则需要时"),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要强制重启核心吗？"),
    "forkOf": m66,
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
    "groupNow": MessageLookupByLibrary.simpleMessage("当前"),
    "groupOpen": m67,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "应用在后台时不显示在最近任务列表中",
    ),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加Hosts"),
    "hoursAgo": m68,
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
    "ipQualityIntro": m69,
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
    "libCore": m70,
    "libDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("不兼容（内核版本过旧）"),
    "libInstalled": MessageLookupByLibrary.simpleMessage("已安装"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("已安装"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("加载发行版失败"),
    "libLoadFailed": m71,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("需要更新应用"),
    "libNotAttached": m72,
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
    "minutesAgo": m73,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "monthsAgo": m74,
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
    "networkRulesNetWifiNamed": m75,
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
    "nullTip": m76,
    "numberTip": m77,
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
    "overrideScript": MessageLookupByLibrary.simpleMessage("覆写脚本"),
    "palette": MessageLookupByLibrary.simpleMessage("调色板"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("有未应用的更改"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("允许"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("暂不允许"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage("需要权限"),
    "pinAction": MessageLookupByLibrary.simpleMessage("固定"),
    "pinNowVia": m78,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "pinned": MessageLookupByLibrary.simpleMessage("已固定"),
    "pinnedNode": m79,
    "pirateIcon": MessageLookupByLibrary.simpleMessage("弗林特船长图标"),
    "pirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "在系统支持的位置（启动器、启动画面、磁贴和通知）使用海盗图标",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定WebDAV"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portTip": m80,
    "powerConnect": MessageLookupByLibrary.simpleMessage("连接"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("断开连接"),
    "preferH3": MessageLookupByLibrary.simpleMessage("优先 H3"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("优先使用DOH的http/3"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "privacyAndSecurity": MessageLookupByLibrary.simpleMessage("隐私与安全"),
    "process": MessageLookupByLibrary.simpleMessage("进程"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入有效间隔时间格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入自动更新间隔时间"),
    "profileGroupCount": m81,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改,是否关闭自动更新 ",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置名称",
    ),
    "profileNodeCount": m82,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效配置URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置URL",
    ),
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
    "routingAddCondition": MessageLookupByLibrary.simpleMessage("添加条件"),
    "routingAddList": MessageLookupByLibrary.simpleMessage("添加列表"),
    "routingAddPreset": MessageLookupByLibrary.simpleMessage("添加预设"),
    "routingAddRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("高级"),
    "routingAppBypass": MessageLookupByLibrary.simpleMessage("绕过 VPN"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage("无法应用更改"),
    "routingApps": MessageLookupByLibrary.simpleMessage("应用"),
    "routingAppsSectionChanged": MessageLookupByLibrary.simpleMessage("已更改"),
    "routingAppsSectionRest": MessageLookupByLibrary.simpleMessage("其余 · 默认"),
    "routingAppsSubtitle": MessageLookupByLibrary.simpleMessage("哪些应用如何使用VPN"),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage("混合规则"),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage("IP 段"),
    "routingBlock": MessageLookupByLibrary.simpleMessage("屏蔽"),
    "routingBothBannerBody": MessageLookupByLibrary.simpleMessage(
      "此配置同时设置了 include 和 exclude 列表，将作为 include 减 exclude 的白名单运行。规范化后方可编辑。",
    ),
    "routingBothNormalize": MessageLookupByLibrary.simpleMessage("规范化"),
    "routingCheckedTopToBottom": MessageLookupByLibrary.simpleMessage("自上而下匹配"),
    "routingConditions": MessageLookupByLibrary.simpleMessage("条件"),
    "routingConnection": MessageLookupByLibrary.simpleMessage("连接"),
    "routingCountryOther": MessageLookupByLibrary.simpleMessage("其他代码"),
    "routingCountryOtherHint": MessageLookupByLibrary.simpleMessage(
      "ISO 代码或 geo 标签 (如 private)",
    ),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "无法删除：仍在使用中。请先移除引用。",
    ),
    "routingEverythingElse": MessageLookupByLibrary.simpleMessage("其他所有"),
    "routingGlobalRules": MessageLookupByLibrary.simpleMessage("全局规则"),
    "routingGlobalRulesCount": m83,
    "routingGroupFilter": MessageLookupByLibrary.simpleMessage("过滤器（正则）"),
    "routingGroupFilterHint": MessageLookupByLibrary.simpleMessage(
      "例如 main|premium",
    ),
    "routingGroupHidden": MessageLookupByLibrary.simpleMessage("隐藏"),
    "routingGroupInterval": MessageLookupByLibrary.simpleMessage("测试间隔（秒）"),
    "routingGroupLazy": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage("健康检查 URL"),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage("容差 (ms)"),
    "routingGroups": MessageLookupByLibrary.simpleMessage("分组"),
    "routingGroupsSubtitle": MessageLookupByLibrary.simpleMessage("如何选择服务器"),
    "routingHideSystemApps": MessageLookupByLibrary.simpleMessage("隐藏系统应用"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage("无法读取该链接"),
    "routingListByCountry": MessageLookupByLibrary.simpleMessage("按国家"),
    "routingListCount": m84,
    "routingListFromLink": MessageLookupByLibrary.simpleMessage("自定义链接"),
    "routingListName": MessageLookupByLibrary.simpleMessage("列表名称"),
    "routingListPasted": MessageLookupByLibrary.simpleMessage("已粘贴的域名"),
    "routingLists": MessageLookupByLibrary.simpleMessage("列表"),
    "routingLogicAll": MessageLookupByLibrary.simpleMessage("全部满足"),
    "routingLogicAny": MessageLookupByLibrary.simpleMessage("任一满足"),
    "routingLogicNone": MessageLookupByLibrary.simpleMessage("均不满足"),
    "routingLogicOperator": MessageLookupByLibrary.simpleMessage("匹配条件"),
    "routingMatchValueHint": MessageLookupByLibrary.simpleMessage(
      "域名、IP 段、国家或应用",
    ),
    "routingMatcherApp": MessageLookupByLibrary.simpleMessage("应用"),
    "routingMatcherAppPath": MessageLookupByLibrary.simpleMessage("应用路径"),
    "routingMatcherAppPathRegex": MessageLookupByLibrary.simpleMessage(
      "应用路径正则",
    ),
    "routingMatcherAppPathWildcard": MessageLookupByLibrary.simpleMessage(
      "应用路径通配符",
    ),
    "routingMatcherAppRegex": MessageLookupByLibrary.simpleMessage("应用名正则"),
    "routingMatcherAppWildcard": MessageLookupByLibrary.simpleMessage("应用名通配符"),
    "routingMatcherAsn": MessageLookupByLibrary.simpleMessage("网络运营商 (ASN)"),
    "routingMatcherCatApp": MessageLookupByLibrary.simpleMessage("应用 / 进程"),
    "routingMatcherCatConnection": MessageLookupByLibrary.simpleMessage("连接"),
    "routingMatcherCatDestIp": MessageLookupByLibrary.simpleMessage("目标 IP"),
    "routingMatcherCatDomain": MessageLookupByLibrary.simpleMessage("域名 / 网站"),
    "routingMatcherCatSource": MessageLookupByLibrary.simpleMessage("来源"),
    "routingMatcherDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "routingMatcherDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "域名关键词",
    ),
    "routingMatcherDomainRegex": MessageLookupByLibrary.simpleMessage("域名正则"),
    "routingMatcherDomainSuffix": MessageLookupByLibrary.simpleMessage("域名后缀"),
    "routingMatcherDomainWildcard": MessageLookupByLibrary.simpleMessage(
      "域名通配符",
    ),
    "routingMatcherDstPort": MessageLookupByLibrary.simpleMessage("目标端口"),
    "routingMatcherGeoip": MessageLookupByLibrary.simpleMessage("国家 (GeoIP)"),
    "routingMatcherGeosite": MessageLookupByLibrary.simpleMessage("地理分类"),
    "routingMatcherIp": MessageLookupByLibrary.simpleMessage("IP 范围"),
    "routingMatcherIpSuffix": MessageLookupByLibrary.simpleMessage("IP 后缀"),
    "routingMatcherIpV6": MessageLookupByLibrary.simpleMessage("IP 段 (IPv6)"),
    "routingMatcherNetwork": MessageLookupByLibrary.simpleMessage(
      "网络（tcp/udp）",
    ),
    "routingMatcherSrcAsn": MessageLookupByLibrary.simpleMessage("来源 ASN"),
    "routingMatcherSrcGeoip": MessageLookupByLibrary.simpleMessage("来源国家"),
    "routingMatcherSrcIp": MessageLookupByLibrary.simpleMessage("来源 IP 段"),
    "routingMatcherSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "来源 IP 后缀",
    ),
    "routingMatcherSrcPort": MessageLookupByLibrary.simpleMessage("来源端口"),
    "routingMatcherType": MessageLookupByLibrary.simpleMessage("匹配方式"),
    "routingMatcherUid": MessageLookupByLibrary.simpleMessage("用户 ID (UID)"),
    "routingModeAll": MessageLookupByLibrary.simpleMessage("全部"),
    "routingModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "所有应用都通过 VPN，没有按应用设置的例外。",
    ),
    "routingModeAllExcept": MessageLookupByLibrary.simpleMessage("排除"),
    "routingModeAllExceptDesc": MessageLookupByLibrary.simpleMessage(
      "除所选应用外，全部通过 VPN。",
    ),
    "routingModeOnlySelected": MessageLookupByLibrary.simpleMessage("所选"),
    "routingModeOnlySelectedDesc": MessageLookupByLibrary.simpleMessage(
      "只有所选应用通过 VPN，其余不通过。",
    ),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage("切换模式？"),
    "routingNewScenario": MessageLookupByLibrary.simpleMessage("新建场景"),
    "routingNoLists": MessageLookupByLibrary.simpleMessage("暂无列表"),
    "routingNoResolveOff": MessageLookupByLibrary.simpleMessage("先解析域名"),
    "routingNoResolveOffDesc": MessageLookupByLibrary.simpleMessage(
      "匹配前先查询 IP",
    ),
    "routingNoResolveOn": MessageLookupByLibrary.simpleMessage("仅匹配 IP"),
    "routingNoResolveOnDesc": MessageLookupByLibrary.simpleMessage(
      "不解析域名 (no-resolve)",
    ),
    "routingNoResolveTitle": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "routingNoScenarios": MessageLookupByLibrary.simpleMessage("暂无场景"),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage("每行一个域名"),
    "routingPickList": MessageLookupByLibrary.simpleMessage("选择列表"),
    "routingPresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent 直连",
    ),
    "routingPresetBlockQuicStunDot": MessageLookupByLibrary.simpleMessage(
      "屏蔽 QUIC / STUN / DoT",
    ),
    "routingPresetLanDirect": MessageLookupByLibrary.simpleMessage("局域网直连"),
    "routingPresetPickerTitle": MessageLookupByLibrary.simpleMessage("规则预设"),
    "routingPresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "系统服务直连",
    ),
    "routingProxies": MessageLookupByLibrary.simpleMessage("代理"),
    "routingProxiesSubtitle": MessageLookupByLibrary.simpleMessage("服务器和订阅"),
    "routingRename": MessageLookupByLibrary.simpleMessage("重命名"),
    "routingRuleByList": MessageLookupByLibrary.simpleMessage("按列表"),
    "routingRuleByMatcher": MessageLookupByLibrary.simpleMessage("按条件"),
    "routingRuleCombined": MessageLookupByLibrary.simpleMessage("组合条件"),
    "routingRules": MessageLookupByLibrary.simpleMessage("路由规则"),
    "routingScenarioCount": m85,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage("场景名称"),
    "routingScenarioRuleCount": m86,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("场景"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("搜索"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("发送到"),
    "routingServerCount": m87,
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "已跳过部分不支持类型的节点",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("按国家"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("通过链接"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage("粘贴域名"),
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
    "routingViaVpn": MessageLookupByLibrary.simpleMessage("经 VPN"),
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
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("脚本已更新"),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectedCountTitle": m88,
    "serverHttpError": m89,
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
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("关闭后将使用系统DNS"),
    "stop": MessageLookupByLibrary.simpleMessage("暂停"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "subDaysLeft": m90,
    "subExpired": MessageLookupByLibrary.simpleMessage("已过期"),
    "subHoursLeft": m91,
    "subRemaining": m92,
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
    "transferConfirm": m93,
    "transferFrom": m94,
    "transferFromDesc": MessageLookupByLibrary.simpleMessage(
      "此处的所有配置和设置将被替换为对方的数据",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage("数据已迁移"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("未知网络错误"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "upToDate": MessageLookupByLibrary.simpleMessage("已是最新版本"),
    "updateAvailable": m95,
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
    "updateToVersion": m96,
    "updates": MessageLookupByLibrary.simpleMessage("更新"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过URL获取配置文件"),
    "urlTip": m97,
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
    "yearsAgo": m98,
    "zh_CN": MessageLookupByLibrary.simpleMessage("中文简体"),
  };
}
