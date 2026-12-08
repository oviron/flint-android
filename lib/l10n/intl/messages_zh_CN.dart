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

  static String m5(count) => "${Intl.plural(count, other: '${count} 个活动')}";

  static String m6(rule, profile) => "将规则「${rule}」添加到 ${profile} 并立即应用。可以撤销。";

  static String m7(rule, profile) =>
      "将规则「${rule}」添加到 ${profile} 的覆写中，订阅更新后仍保留，并立即应用。可以撤销。";

  static String m8(rule, profile) =>
      "将规则「${rule}」添加到 ${profile} 的文件并立即应用。该配置由脚本构建，因此规则仅在下次订阅更新前有效。可以撤销。";

  static String m9(rcode) => "无地址 (${rcode})";

  static String m10(hours, minutes) => "${hours} 小时 ${minutes} 分钟";

  static String m11(minutes, seconds) => "${minutes} 分 ${seconds} 秒";

  static String m12(seconds) => "${seconds} 秒";

  static String m13(count) => "历史中 ${count} 个";

  static String m14(level) => "级别：${level}";

  static String m15(memory, ip) => "内存 ${memory} · 本地 IP ${ip}";

  static String m16(rule) => "已添加规则：${rule}";

  static String m17(rule) => "已添加规则，至下次订阅更新前有效：${rule}";

  static String m18(error) => "核心未接受该规则：${error}";

  static String m19(address) => "${address} 的规则";

  static String m20(rule) => "规则已保存，但「${rule}」在前，可能会先匹配此地址。";

  static String m21(rule) => "不会生效：「${rule}」会先匹配。请在配置或覆写中修改或删除该规则。";

  static String m22(order) => "排序：${order}";

  static String m23(date) => "${date} 开始";

  static String m24(time) => "今天 ${time} 开始";

  static String m25(error) => "无法撤销：${error}";

  static String m26(app, route) => "${app} → ${route}";

  static String m27(count, group) => "${count} 个应用现在经「${group}」：订阅中已没有对应的场景或分组";

  static String m28(mode, count) => "${mode} · 已改 ${count} 个";

  static String m29(name) => "「${name}」及其规则将被删除。";

  static String m30(count) => "每 ${count} 分钟";

  static String m31(time) => "${time}修改";

  static String m32(count) => "${count} 个分组";

  static String m33(word) => "任何包含「${word}」的地址";

  static String m34(names) => "包括子域名：${names}";

  static String m35(names) => "用于 ${names}";

  static String m36(count) => "${count} 个列表";

  static String m37(error) => "无法读取配置：${error}";

  static String m38(mode) => "模式：${mode}";

  static String m39(names, count) => "${names} 等另外 ${count} 个";

  static String m40(first, second) => "${first} 和 ${second}";

  static String m41(count) => "${count} 个节点";

  static String m42(name) => "已添加：${name}";

  static String m43(mode) => "不经服务器，但仍在 VPN 隧道内。「${mode}」模式可将应用移出隧道。";

  static String m44(rule, route) => "${rule} → ${route}";

  static String m45(count) => "${count} 条规则";

  static String m46(error) => "内核未接受：${error}";

  static String m47(names) => "${names} 使用";

  static String m48(names) => "无法删除：${names} 正在使用";

  static String m49(count) => "场景：${count} 条规则";

  static String m50(count) => "场景 · ${count} 条规则";

  static String m51(count) => "${count} 个场景";

  static String m52(target) => "有备用 MATCH：${target}";

  static String m53(target) => "备用 MATCH：${target}。用于主目标无法承载的 UDP，可在 YAML 中修改。";

  static String m54(count) => "${count} 个订阅";

  static String m55(error) => "更新失败：${error}";

  static String m56(time) => "${time}更新";

  static String m57(names) => "${names} 使用";

  static String m58(names) => "使用者：${names}";

  static String m59(type) => "不符合「${type}」";

  static String m60(label) => "${label}不能为空";

  static String m61(label) => "${label}当前已存在";

  static String m62(upstream) => "基于 ${upstream} (GPL-3.0)，自 2026 年起独立修改 · 无担保";

  static String m63(name) => "打开分组 ${name}";

  static String m64(count) => "${count} 天前";

  static String m65(count) => "${count} 小时前";

  static String m66(count) => "${count} 分钟前";

  static String m67(name) => "服务器 ${name} 没有响应。";

  static String m68(version) => "当前内核 ${version}（已下载）。";

  static String m69(next) => "这是当前配置。${next} 将成为当前配置。";

  static String m70(name) => "删除 ${name}？";

  static String m71(name) => "隧道已开启，但 ${name} 没有响应。配置已保存，可以稍后重试。";

  static String m72(name) => "代理端口在运行，但 ${name} 没有响应。配置已保存，可以稍后重试。";

  static String m73(name) => "首次连接到 ${name}";

  static String m74(name) => "分组 ${name}";

  static String m75(count) => "${count} 个分组";

  static String m76(name) => "Wi‑Fi ${name}";

  static String m77(count) => "${count} 个节点";

  static String m78(port) => "端口 ${port} 正在运行";

  static String m79(name) => "${name} 的操作";

  static String m80(reason, kept) => "内核未接受该配置：${reason} · 仍使用 ${kept}";

  static String m81(used, total) => "${used} / ${total}";

  static String m82(date) => "有效期至 ${date}";

  static String m83(time) => "隧道已开启 · ${time}";

  static String m84(reason) => "未更新：${reason}";

  static String m85(when) => "更新于 ${when}";

  static String m86(when) => "更新于 ${when}";

  static String m87(count) => "${count} 小时前";

  static String m88(ip) => "检测时会通过 HTTPS 将 ${ip} 发送给下方各服务，以查询其归属、风险和网络类型。";

  static String m89(version) => "所选 ${version} 加载失败";

  static String m90(version) => "所选 ${version} 未能加载";

  static String m91(count) => "${count} 分钟前";

  static String m92(count) => "${count} 个月前";

  static String m93(ssid) => "Wi-Fi「${ssid}」";

  static String m94(label) => "暂无${label}";

  static String m95(label) => "${label}必须为数字";

  static String m96(name) => "当前经由 ${name}";

  static String m97(name) => "已固定 ${name}";

  static String m98(label) => "${label} 必须在 1024 到 49151 之间";

  static String m99(count) => "${count} 个分组";

  static String m100(count) => "${count} 个节点";

  static String m101(source) => "经由 ${source}";

  static String m102(count) => "${count} 个服务器";

  static String m103(count) => "已选择 ${count} 项";

  static String m104(code) => "服务器返回 HTTP ${code}";

  static String m105(mode) => "路由模式：${mode}";

  static String m106(count) => "${Intl.plural(count, other: '${count} 个节点')}";

  static String m107(name) => "固定 ${name}";

  static String m108(pin) => "已固定 ${pin}";

  static String m109(pin, now) => "已固定 ${pin} · 当前经由 ${now}";

  static String m110(name) => "${name} 已更新";

  static String m111(name) => "${name} 已从文件加载";

  static String m112(count, n) => "${Intl.plural(count, other: '${n} 个节点')}";

  static String m113(used, total, left) =>
      "已用 ${used} / 共 ${total} · 剩余 ${left}";

  static String m114(count, n) => "${Intl.plural(count, other: '${n} 条规则')}";

  static String m115(ago) => "${ago}更新";

  static String m116(held, total) =>
      "内核只接受了 ${total} 条中的 ${held} 条，因此未加载文件并已恢复原文件";

  static String m117(count) =>
      "${Intl.plural(count, other: '位于 ${count} 个分组')}";

  static String m118(order) => "排序：${order}";

  static String m119(name) => "取消固定 ${name}";

  static String m120(count) => "${Intl.plural(count, other: '剩余${count}天')}";

  static String m121(count) => "${Intl.plural(count, other: '剩余${count}小时')}";

  static String m122(value) => "剩余${value}";

  static String m123(app) => "用 ${app} 的数据替换此处的全部数据？Android 权限按应用授予，之后会重新询问。";

  static String m124(app) => "从 ${app} 迁移";

  static String m125(version) => "Flint ${version} 可用";

  static String m126(version) => "更新到 ${version}";

  static String m127(label) => "${label}必须为URL";

  static String m128(count) => "${count} 年前";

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
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("仪表盘"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析DNS服务器"),
    "defaultText": MessageLookupByLibrary.simpleMessage("默认"),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "基于 mihomo 的 Android 代理客户端。开源、无广告、无遥测。",
    ),
    "detailsSection": MessageLookupByLibrary.simpleMessage("详细"),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方api，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "添加包含诊断操作的开发者屏幕。",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "diagActiveCount": m5,
    "diagAddRuleHint": m6,
    "diagAddRuleHintOverride": m7,
    "diagAddRuleHintUntilUpdate": m8,
    "diagAllLevels": MessageLookupByLibrary.simpleMessage("所有级别"),
    "diagApp": MessageLookupByLibrary.simpleMessage("应用"),
    "diagAppRoute": MessageLookupByLibrary.simpleMessage("应用路由"),
    "diagAppUnknown": MessageLookupByLibrary.simpleMessage("未知"),
    "diagAppUnknownAlways": MessageLookupByLibrary.simpleMessage(
      "应用未知：核心未找到进程",
    ),
    "diagAppUnknownOff": MessageLookupByLibrary.simpleMessage("应用未知：进程查找已关闭"),
    "diagAppUnknownStrict": MessageLookupByLibrary.simpleMessage(
      "应用未知：仅在规则需要时才查找进程",
    ),
    "diagApplyFailed": MessageLookupByLibrary.simpleMessage(
      "核心未应用含此规则的配置，配置已恢复原样。已打开的连接可能已中断。",
    ),
    "diagAutoScroll": MessageLookupByLibrary.simpleMessage("自动滚动"),
    "diagBatteryText": MessageLookupByLibrary.simpleMessage(
      "系统把隧道流量计入发起它的应用，而 Flint 在屏幕熄灭后立即释放唤醒锁。这里的数字来自系统自身的计数器。",
    ),
    "diagBatteryTitle": MessageLookupByLibrary.simpleMessage(
      "为什么电池用量里几乎看不到 VPN",
    ),
    "diagBlocked": MessageLookupByLibrary.simpleMessage("已阻止 (REJECT)"),
    "diagChain": MessageLookupByLibrary.simpleMessage("链路"),
    "diagCheckRun": MessageLookupByLibrary.simpleMessage("检查"),
    "diagCheckTitle": MessageLookupByLibrary.simpleMessage("检查"),
    "diagChecking": MessageLookupByLibrary.simpleMessage("正在检查…"),
    "diagCloseAll": MessageLookupByLibrary.simpleMessage("全部关闭"),
    "diagCloseConnection": MessageLookupByLibrary.simpleMessage("关闭连接"),
    "diagConnectionClosed": MessageLookupByLibrary.simpleMessage("连接已关闭"),
    "diagDnsClear": MessageLookupByLibrary.simpleMessage("清除 DNS 日志"),
    "diagDnsEmptyText": MessageLookupByLibrary.simpleMessage(
      "核心开始解析域名后，查询会显示在这里。",
    ),
    "diagDnsEmptyTitle": MessageLookupByLibrary.simpleMessage("没有 DNS 查询"),
    "diagDnsFail": MessageLookupByLibrary.simpleMessage("无响应"),
    "diagDnsMode": MessageLookupByLibrary.simpleMessage("DNS 模式"),
    "diagDnsNoAddress": m9,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("有响应"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m10,
    "diagDurationMinutes": m11,
    "diagDurationSeconds": m12,
    "diagExportDebugLog": MessageLookupByLibrary.simpleMessage("导出 debug.log"),
    "diagExportMissing": MessageLookupByLibrary.simpleMessage(
      "没有 debug.log：“日志记录”中的写入文件已关闭。",
    ),
    "diagExportShown": MessageLookupByLibrary.simpleMessage("导出显示的日志"),
    "diagExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "diagFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "diagFakeIpHint": MessageLookupByLibrary.simpleMessage(
      "198.18.x.x 是 fake-ip 模式的替代地址，真实地址由服务器解析。",
    ),
    "diagFilterApp": MessageLookupByLibrary.simpleMessage("筛选：应用"),
    "diagHistory": MessageLookupByLibrary.simpleMessage("历史"),
    "diagHistoryCount": m13,
    "diagHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "核心运行期间处理的连接会显示在这里。",
    ),
    "diagHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage("历史为空"),
    "diagInternet": MessageLookupByLibrary.simpleMessage("通过 VPN 的互联网"),
    "diagInternetDirect": MessageLookupByLibrary.simpleMessage("不经代理的互联网"),
    "diagInternetUnknown": MessageLookupByLibrary.simpleMessage("互联网（路由未知）"),
    "diagIpQuality": MessageLookupByLibrary.simpleMessage("IP 质量"),
    "diagIpQualityOpen": MessageLookupByLibrary.simpleMessage("打开"),
    "diagJustNow": MessageLookupByLibrary.simpleMessage("刚刚"),
    "diagLogLevel": m14,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("暂无日志"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("开启"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "开启后可查看核心的运行情况。详细级别和写入文件在“日志记录”中设置。",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage("日志记录已关闭"),
    "diagMemoryAndIp": m15,
    "diagModeDirect": MessageLookupByLibrary.simpleMessage(
      "在“不走代理”模式下配置规则不生效。请在“按规则”模式下为此地址添加规则。",
    ),
    "diagModeGlobal": MessageLookupByLibrary.simpleMessage(
      "在“全部走代理”模式下配置规则不生效。请在“按规则”模式下为此地址添加规则。",
    ),
    "diagNoActiveOffText": MessageLookupByLibrary.simpleMessage(
      "VPN 已关闭。已关闭的连接保存在历史中。",
    ),
    "diagNoActiveOnText": MessageLookupByLibrary.simpleMessage("已关闭的连接保存在历史中。"),
    "diagNoActiveTitle": MessageLookupByLibrary.simpleMessage("没有活动连接"),
    "diagNoAnswer": MessageLookupByLibrary.simpleMessage("无应答"),
    "diagNoProfile": MessageLookupByLibrary.simpleMessage("没有可添加规则的活动配置。"),
    "diagNotChecked": MessageLookupByLibrary.simpleMessage("尚未检查"),
    "diagNothingFound": MessageLookupByLibrary.simpleMessage("未找到"),
    "diagOpenHistory": MessageLookupByLibrary.simpleMessage("打开历史"),
    "diagProfileChanged": MessageLookupByLibrary.simpleMessage(
      "检查规则期间配置已更改，未保存任何内容。请重试。",
    ),
    "diagResourcesSub": MessageLookupByLibrary.simpleMessage("CPU、唤醒锁、流量"),
    "diagRestartConfirm": MessageLookupByLibrary.simpleMessage("重启"),
    "diagRestartCore": MessageLookupByLibrary.simpleMessage("重启核心"),
    "diagRestartCoreSub": MessageLookupByLibrary.simpleMessage(
      "连接会中断，Flint 会重新连接",
    ),
    "diagRestartText": MessageLookupByLibrary.simpleMessage(
      "连接会中断，Flint 会重新连接。",
    ),
    "diagRestartTitle": MessageLookupByLibrary.simpleMessage("重启核心？"),
    "diagRoute": MessageLookupByLibrary.simpleMessage("去向"),
    "diagRule": MessageLookupByLibrary.simpleMessage("规则"),
    "diagRuleAdded": m16,
    "diagRuleAddedUntilUpdate": m17,
    "diagRuleFailed": m18,
    "diagRuleFor": m19,
    "diagRuleMaybe": m20,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "规则未进入核心配置：配置的覆写脚本将其移除了。",
    ),
    "diagRuleShadowed": m21,
    "diagSearchConnections": MessageLookupByLibrary.simpleMessage("地址或应用"),
    "diagSearchDns": MessageLookupByLibrary.simpleMessage("域名"),
    "diagSearchLogs": MessageLookupByLibrary.simpleMessage("日志中的文本"),
    "diagServerAddress": MessageLookupByLibrary.simpleMessage(
      "这是 VPN 服务器的地址：这样的规则会切断连接。",
    ),
    "diagSortSpeed": MessageLookupByLibrary.simpleMessage("按速度"),
    "diagSortTime": MessageLookupByLibrary.simpleMessage("按时间"),
    "diagSortTooltip": m22,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("按流量"),
    "diagStartedOn": m23,
    "diagStartedToday": m24,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("此地址"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("回到最新记录"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("流量"),
    "diagUndoFailed": m25,
    "diagVpnOff": MessageLookupByLibrary.simpleMessage("VPN 已关闭"),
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
    "edAAppRouted": m26,
    "edAAppliesAtOnce": MessageLookupByLibrary.simpleMessage("立即生效，可在下方提示中撤销。"),
    "edAApps": MessageLookupByLibrary.simpleMessage("应用"),
    "edAAppsHiddenText": MessageLookupByLibrary.simpleMessage(
      "手机向 Flint 隐藏了部分应用。允许读取已安装应用列表即可全部显示。",
    ),
    "edAAppsHiddenTitle": MessageLookupByLibrary.simpleMessage("部分应用被隐藏"),
    "edAAppsMenu": MessageLookupByLibrary.simpleMessage("更多：系统应用、重置"),
    "edAAppsRerouted": m27,
    "edAAppsSummary": m28,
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
    "edADeleteScenarioText": m29,
    "edADiscardText": MessageLookupByLibrary.simpleMessage("规则未填完，无法保存。"),
    "edADiscardTitle": MessageLookupByLibrary.simpleMessage("不保存就离开？"),
    "edADropConditions": MessageLookupByLibrary.simpleMessage("去掉端口和网络"),
    "edAEditorSubtitleFile": MessageLookupByLibrary.simpleMessage("配置 · 本地文件"),
    "edAEditorSubtitleUrl": MessageLookupByLibrary.simpleMessage("配置 · 订阅链接"),
    "edAEvery6Hours": MessageLookupByLibrary.simpleMessage("每 6 小时"),
    "edAEveryDay": MessageLookupByLibrary.simpleMessage("每天一次"),
    "edAEveryHour": MessageLookupByLibrary.simpleMessage("每小时"),
    "edAEveryMinutes": m30,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("每周一次"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage("其他所有"),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage("继续按主规则"),
    "edAFile": MessageLookupByLibrary.simpleMessage("文件"),
    "edAFileChanged": m31,
    "edAFix": MessageLookupByLibrary.simpleMessage("修正"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage("地理数据库中没有规则里的分类或国家"),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("知道了"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("分组"),
    "edAGroupsCount": m32,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("仅此域名"),
    "edAHelpKeyword": m33,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("包括子域名"),
    "edAHelpSuffixKnown": m34,
    "edAIfNothingMatched": MessageLookupByLibrary.simpleMessage("如果都不匹配"),
    "edAKeepFileText": MessageLookupByLibrary.simpleMessage("否则下次订阅更新会替换此文件。"),
    "edAKeepFileTitle": MessageLookupByLibrary.simpleMessage("关闭自动更新？"),
    "edAListDomains": MessageLookupByLibrary.simpleMessage("域名"),
    "edAListInRules": MessageLookupByLibrary.simpleMessage("规则"),
    "edAListIps": MessageLookupByLibrary.simpleMessage("IP"),
    "edAListMixed": MessageLookupByLibrary.simpleMessage("混合"),
    "edAListOwnLink": MessageLookupByLibrary.simpleMessage("自定义链接"),
    "edAListPasted": MessageLookupByLibrary.simpleMessage("粘贴"),
    "edAListUsedIn": m35,
    "edAListsCount": m36,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "列表是来自链接的一组域名或 IP。规则中通过「按列表」使用。",
    ),
    "edALoadFailed": m37,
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
    "edAModeSwitched": m38,
    "edAMore": MessageLookupByLibrary.simpleMessage("更多"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("更精确"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage("端口、网络、比较方式"),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage("覆写、YAML、导出"),
    "edANamesMore": m39,
    "edANamesTwo": m40,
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
    "edANodesCount": m41,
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
    "edAPresetAdded": m42,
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
    "edARouteDirectlyHint": m43,
    "edARouteGroupHint": MessageLookupByLibrary.simpleMessage("经配置中的此分组"),
    "edARouteSheetCrumb": MessageLookupByLibrary.simpleMessage("应用流量的去向"),
    "edARouteVpnHint": MessageLookupByLibrary.simpleMessage("应用的全部流量经服务器"),
    "edARuleAdded": MessageLookupByLibrary.simpleMessage("规则已添加"),
    "edARuleDeleted": MessageLookupByLibrary.simpleMessage("规则已删除"),
    "edARuleMoved": MessageLookupByLibrary.simpleMessage("规则已移动"),
    "edARuleRouted": m44,
    "edARules": MessageLookupByLibrary.simpleMessage("规则"),
    "edARulesCount": m45,
    "edARulesHint": MessageLookupByLibrary.simpleMessage("从上到下检查，直到第一个匹配。"),
    "edASaveFailed": m46,
    "edAScenarioGoes": m47,
    "edAScenarioInUse": m48,
    "edAScenarioMenu": MessageLookupByLibrary.simpleMessage("更多：重命名、删除"),
    "edAScenarioName": MessageLookupByLibrary.simpleMessage("场景名称"),
    "edAScenarioRulesHint": m49,
    "edAScenarioSubtitle": m50,
    "edAScenariosCount": m51,
    "edAScenariosHint": MessageLookupByLibrary.simpleMessage(
      "场景是一组独立的规则，可作为应用或规则的「去向」。",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("搜索"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("搜索应用"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("搜索规则"),
    "edASegLists": MessageLookupByLibrary.simpleMessage("列表"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("场景"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("显示系统应用"),
    "edASpareMatch": m52,
    "edASpareMatchHint": m53,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("地址"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("按列表"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("订阅"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage("订阅链接"),
    "edASubscriptionsCount": m54,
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
    "edAUpdateFailed": m55,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("立即更新"),
    "edAUpdatedAgo": m56,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("这不是链接"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "更新时，其场景、列表和分组会被替换，应用路由会保留。需要保留的规则请添加到「更多 → 覆写」。",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage("订阅会替换部分修改"),
    "edAUsedBy": m57,
    "edAUsedByTitle": m58,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage("不像地址、IP、国家或应用"),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage("地址、IP、国家或应用"),
    "edAValueNotType": m59,
    "edAWhat": MessageLookupByLibrary.simpleMessage("匹配"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(" · 按输入识别，可更改"),
    "edAWhere": MessageLookupByLibrary.simpleMessage("去向"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("编辑全局规则"),
    "editRule": MessageLookupByLibrary.simpleMessage("编辑规则"),
    "emptyTip": m60,
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "engine": MessageLookupByLibrary.simpleMessage("引擎"),
    "existsTip": m61,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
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
    "forkOf": m62,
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
    "groupOpen": m63,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "应用在后台时不显示在最近任务列表中",
    ),
    "homeActive": MessageLookupByLibrary.simpleMessage("当前"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("添加"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("通过链接添加"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("添加配置"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("正在添加配置…"),
    "homeAgoDays": m64,
    "homeAgoHours": m65,
    "homeAgoJustNow": MessageLookupByLibrary.simpleMessage("刚刚"),
    "homeAgoMinutes": m66,
    "homeAllServers": MessageLookupByLibrary.simpleMessage("所有服务器"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("允许"),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage("配置未能及时应用"),
    "homeApplying": MessageLookupByLibrary.simpleMessage("正在应用…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("正在应用…"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage("取消连接"),
    "homeCheckFailedText": m67,
    "homeCheckFailedTitle": MessageLookupByLibrary.simpleMessage("通过 VPN 无法上网"),
    "homeCheckingFirst": MessageLookupByLibrary.simpleMessage("正在检查…"),
    "homeCheckingInternet": MessageLookupByLibrary.simpleMessage("正在检查网络…"),
    "homeClipboardHasLink": MessageLookupByLibrary.simpleMessage("剪贴板中有链接"),
    "homeClipboardNote": MessageLookupByLibrary.simpleMessage("仅在此窗口打开时读取剪贴板。"),
    "homeClipboardText": MessageLookupByLibrary.simpleMessage("配置文本"),
    "homeConnectManual": MessageLookupByLibrary.simpleMessage("手动开启，直到网络变化"),
    "homeConnected": MessageLookupByLibrary.simpleMessage("已连接"),
    "homeConnecting": MessageLookupByLibrary.simpleMessage("正在连接…"),
    "homeCopyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "homeCoreDownloaded": m68,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage("内核未能启动"),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("内核"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage("恢复内置"),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("重启"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "homeDeleteActiveText": m69,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "这是最后一个配置：VPN 将关闭。",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage("配置及其文件将被永久删除。"),
    "homeDeleteTitle": m70,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("诊断"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("拖动"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("空配置"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage("自行添加节点和规则"),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("新配置"),
    "homeErrCheckText": m71,
    "homeErrCheckTextPort": m72,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage("服务器无响应"),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage("无法识别链接"),
    "homeErrNoReplyText": MessageLookupByLibrary.simpleMessage("内核恢复响应后请重试。"),
    "homeErrNoReplyTitle": MessageLookupByLibrary.simpleMessage(
      "内核未响应 — 配置已保存",
    ),
    "homeErrPermText": MessageLookupByLibrary.simpleMessage(
      "配置已保存。请允许 Flint 创建 VPN 连接。",
    ),
    "homeErrPermTitle": MessageLookupByLibrary.simpleMessage(
      "Android 未允许开启 VPN",
    ),
    "homeExport": MessageLookupByLibrary.simpleMessage("导出"),
    "homeExported": MessageLookupByLibrary.simpleMessage("配置已保存"),
    "homeFile": MessageLookupByLibrary.simpleMessage("文件"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage("手机上的 YAML 配置"),
    "homeFirstConnect": m73,
    "homeGroupAuto": MessageLookupByLibrary.simpleMessage("自动"),
    "homeGroupBalance": MessageLookupByLibrary.simpleMessage("负载均衡"),
    "homeGroupFallback": MessageLookupByLibrary.simpleMessage("备用"),
    "homeGroupManual": MessageLookupByLibrary.simpleMessage("手动"),
    "homeGroupRelay": MessageLookupByLibrary.simpleMessage("链式"),
    "homeGroupSection": m74,
    "homeGroups": m75,
    "homeLater": MessageLookupByLibrary.simpleMessage("稍后"),
    "homeLink": MessageLookupByLibrary.simpleMessage("链接"),
    "homeLinkCopied": MessageLookupByLibrary.simpleMessage("链接已复制"),
    "homeLinkField": MessageLookupByLibrary.simpleMessage("链接或订阅地址"),
    "homeLinkFieldHint": MessageLookupByLibrary.simpleMessage(
      "vless://, https://…",
    ),
    "homeLinkHint": MessageLookupByLibrary.simpleMessage("手动输入订阅地址"),
    "homeLinkInvalid": MessageLookupByLibrary.simpleMessage("这里没有可识别的链接或配置"),
    "homeManualProfile": MessageLookupByLibrary.simpleMessage("手动选择的配置："),
    "homeManualTitle": MessageLookupByLibrary.simpleMessage("手动，直到网络变化"),
    "homeManualVpnOff": MessageLookupByLibrary.simpleMessage("VPN 已违背规则关闭："),
    "homeManualVpnOn": MessageLookupByLibrary.simpleMessage("VPN 已违背规则开启："),
    "homeModeDirect": MessageLookupByLibrary.simpleMessage("不使用代理"),
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage("直连，隧道保持开启"),
    "homeModeGlobal": MessageLookupByLibrary.simpleMessage("全部走代理"),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage("经由所选节点"),
    "homeModeRule": MessageLookupByLibrary.simpleMessage("按规则"),
    "homeModeRuleHint": MessageLookupByLibrary.simpleMessage("按配置文件设定"),
    "homeMoveDown": MessageLookupByLibrary.simpleMessage("下移"),
    "homeMoveUp": MessageLookupByLibrary.simpleMessage("上移"),
    "homeNetworkCellular": MessageLookupByLibrary.simpleMessage("移动数据"),
    "homeNetworkEthernet": MessageLookupByLibrary.simpleMessage("以太网"),
    "homeNetworkNone": MessageLookupByLibrary.simpleMessage("无网络"),
    "homeNetworkWifi": m76,
    "homeNetworkWifiUnnamed": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "homeNoGroups": MessageLookupByLibrary.simpleMessage("配置加载后将显示分组"),
    "homeNoGroupsToPick": MessageLookupByLibrary.simpleMessage("没有可选的分组"),
    "homeNoInternet": MessageLookupByLibrary.simpleMessage("无网络"),
    "homeNoServersNotice": MessageLookupByLibrary.simpleMessage(
      "配置中没有服务器 — 流量将按规则直连",
    ),
    "homeNodes": m77,
    "homeOff": MessageLookupByLibrary.simpleMessage("已断开"),
    "homeOnboardText": MessageLookupByLibrary.simpleMessage(
      "订阅或服务器链接。Flint 会自动识别格式。",
    ),
    "homeOnboardTitle": MessageLookupByLibrary.simpleMessage("添加配置"),
    "homeOpenDiagnostics": MessageLookupByLibrary.simpleMessage("打开诊断"),
    "homeOtherLink": MessageLookupByLibrary.simpleMessage("换一个链接"),
    "homeOtherWays": MessageLookupByLibrary.simpleMessage("或使用其他方式"),
    "homePasteAndConnect": MessageLookupByLibrary.simpleMessage("粘贴并连接"),
    "homePasteClipboard": MessageLookupByLibrary.simpleMessage("从剪贴板粘贴"),
    "homePortOnlyLink": MessageLookupByLibrary.simpleMessage(
      "VPN 已关闭 · “仅端口”模式",
    ),
    "homePortWorks": m78,
    "homeProfileActions": m79,
    "homeProfileRefused": m80,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("配置"),
    "homeQr": MessageLookupByLibrary.simpleMessage("二维码"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("用相机扫描"),
    "homeQuota": m81,
    "homeQuotaUntil": m82,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("正在恢复…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage("隧道已断开，正在重新连接"),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "homeRetry": MessageLookupByLibrary.simpleMessage("重试"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("路由"),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage("已被网络规则关闭："),
    "homeServer": MessageLookupByLibrary.simpleMessage("服务器"),
    "homeStepDone": MessageLookupByLibrary.simpleMessage("完成"),
    "homeStepFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "homeStepGranted": MessageLookupByLibrary.simpleMessage("已授予"),
    "homeStepInternet": MessageLookupByLibrary.simpleMessage("通过 VPN 上网"),
    "homeStepInternetProxy": MessageLookupByLibrary.simpleMessage("通过代理上网"),
    "homeStepLink": MessageLookupByLibrary.simpleMessage("已识别链接"),
    "homeStepLinkFailed": MessageLookupByLibrary.simpleMessage("无法识别"),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("无响应"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("没有服务器"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("未应用"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("未授予"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("无需"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage("Android 权限"),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("仅端口"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("进行中"),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("隧道"),
    "homeStepTunnelUp": MessageLookupByLibrary.simpleMessage("已开启"),
    "homeStepWaiting": MessageLookupByLibrary.simpleMessage("等待中"),
    "homeStopPort": MessageLookupByLibrary.simpleMessage("停止代理端口"),
    "homeTapManual": MessageLookupByLibrary.simpleMessage("点击开启，直到网络变化"),
    "homeTapToConnect": MessageLookupByLibrary.simpleMessage("点击连接"),
    "homeTunnelOnFor": m83,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("全部更新"),
    "homeUpdateFailed": m84,
    "homeUpdatedAgo": m85,
    "homeUpdatedAgoTitle": m86,
    "homeVerified": MessageLookupByLibrary.simpleMessage("已通过 VPN 验证"),
    "homeWaitingConsent": MessageLookupByLibrary.simpleMessage("等待 Android 授权"),
    "homeWaitingConsentHint": MessageLookupByLibrary.simpleMessage(
      "请在 Android 窗口中确认 VPN 连接",
    ),
    "homeYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加Hosts"),
    "hoursAgo": m87,
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("从URL导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过URL导入"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("应用内日志缓冲"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "在日志页保留最近事件（内部缓冲，与 adb logcat 分开）",
    ),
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
    "ipQualityIntro": m88,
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
    "libDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("不兼容（内核版本过旧）"),
    "libInstalled": MessageLookupByLibrary.simpleMessage("已安装"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("已安装"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("加载发行版失败"),
    "libLoadFailed": m89,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("需要更新应用"),
    "libNotAttached": m90,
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
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("最小化而非退出"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "返回键将应用切换到后台而不是关闭",
    ),
    "minutesAgo": m91,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "monthsAgo": m92,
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
    "networkRulesNetWifiNamed": m93,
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
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noInfo": MessageLookupByLibrary.simpleMessage("暂无信息"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noProxy": MessageLookupByLibrary.simpleMessage("没有可用的代理"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析IP"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("没有配置文件,请先添加配置文件"),
    "nullTip": m94,
    "numberTip": m95,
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
    "pinNowVia": m96,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "pinnedNode": m97,
    "pirateIcon": MessageLookupByLibrary.simpleMessage("弗林特船长图标"),
    "pirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "在系统支持的位置（启动器、启动画面、磁贴和通知）使用海盗图标",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定WebDAV"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portTip": m98,
    "powerConnect": MessageLookupByLibrary.simpleMessage("连接"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("断开连接"),
    "preferH3": MessageLookupByLibrary.simpleMessage("优先 H3"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("优先使用DOH的http/3"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "privacyAndSecurity": MessageLookupByLibrary.simpleMessage("隐私与安全"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileGroupCount": m99,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改,是否关闭自动更新 ",
    ),
    "profileNodeCount": m100,
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "project": MessageLookupByLibrary.simpleMessage("项目"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理域名服务器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析代理节点的域名"),
    "proxyNameserverPolicy": MessageLookupByLibrary.simpleMessage("代理域名服务器策略"),
    "proxyNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "按域名指定解析代理服务器的域名服务器，多个用逗号分隔",
    ),
    "pruneCache": MessageLookupByLibrary.simpleMessage("修剪缓存"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("纯黑模式"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "已识别二维码，但它不是订阅、链接或配置",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage("未在图片中找到二维码"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二维码"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描二维码获取配置文件"),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("已导入"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage("粘贴的内容中未找到服务器"),
    "quickStartPasteHint": MessageLookupByLibrary.simpleMessage(
      "粘贴服务商发给你的链接、二维码或代码",
    ),
    "quickStartPasteKey": MessageLookupByLibrary.simpleMessage("粘贴你的密钥"),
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
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage("恢复默认设置？"),
    "resetSection": MessageLookupByLibrary.simpleMessage("重置"),
    "resetTip": MessageLookupByLibrary.simpleMessage("确定要重置吗?"),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage("CPU 时间"),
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
    "routingGroupVia": m101,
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
    "routingServerCount": m102,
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
    "selectedCountTitle": m103,
    "serverHttpError": m104,
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源IP"),
    "srvAllServers": MessageLookupByLibrary.simpleMessage("所有服务器"),
    "srvCollapseAll": MessageLookupByLibrary.simpleMessage("折叠所有分组"),
    "srvDirectText": MessageLookupByLibrary.simpleMessage(
      "流量直接连接，不经过服务器。在切换模式之前不会使用分组。",
    ),
    "srvEmptyText": MessageLookupByLibrary.simpleMessage(
      "在主页添加配置后，其分组和节点会显示在这里。",
    ),
    "srvEmptyTitle": MessageLookupByLibrary.simpleMessage("还没有服务器"),
    "srvGroupsJump": MessageLookupByLibrary.simpleMessage("分组"),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage("点按延迟即可单独测试该节点。"),
    "srvModeChip": m105,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("不走代理"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage("全部走代理"),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("按规则"),
    "srvNodeCount": m106,
    "srvPinNode": m107,
    "srvPinnedLine": m108,
    "srvPinnedVia": m109,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage("提供者正在更新"),
    "srvProviderDone": m110,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("从文件"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage("内置，无需更新"),
    "srvProviderLoaded": m111,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage("本地文件，无需更新"),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "内核未确认加载，文件未加载",
    ),
    "srvProviderNodeCount": m112,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "配置已切换，文件未加载",
    ),
    "srvProviderQuota": m113,
    "srvProviderRuleCount": m114,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "内核未确认更新",
    ),
    "srvProviderUpdated": m115,
    "srvProviders": MessageLookupByLibrary.simpleMessage("提供者"),
    "srvProvidersDone": MessageLookupByLibrary.simpleMessage("提供者已更新"),
    "srvProvidersEmpty": MessageLookupByLibrary.simpleMessage("此配置没有提供者"),
    "srvProvidersEmptyText": MessageLookupByLibrary.simpleMessage(
      "配置中设置的节点订阅和规则列表会显示在这里。",
    ),
    "srvProvidersFailed": MessageLookupByLibrary.simpleMessage("部分提供者未能更新"),
    "srvProvidersHint": MessageLookupByLibrary.simpleMessage(
      "提供者来自配置。提供者报告剩余流量时才会显示。",
    ),
    "srvProvidersNodes": MessageLookupByLibrary.simpleMessage("节点"),
    "srvProvidersRules": MessageLookupByLibrary.simpleMessage("规则"),
    "srvProvidersUpdateAll": MessageLookupByLibrary.simpleMessage("全部更新"),
    "srvRoute": MessageLookupByLibrary.simpleMessage("当前路由"),
    "srvRuleFileEmpty": MessageLookupByLibrary.simpleMessage("文件中没有适用于此列表的规则"),
    "srvRuleFileNotList": MessageLookupByLibrary.simpleMessage(
      "这不是该提供者格式的规则列表",
    ),
    "srvRuleFilePartial": m116,
    "srvRuleFileRefused": MessageLookupByLibrary.simpleMessage(
      "内核未接受该文件，已恢复原文件",
    ),
    "srvRuleFileUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "内核未确认已采用新列表，因此已恢复原列表",
    ),
    "srvRuleFileUnverifiable": MessageLookupByLibrary.simpleMessage(
      "无法确认内核会采用此列表，因此未加载文件",
    ),
    "srvSearch": MessageLookupByLibrary.simpleMessage("搜索"),
    "srvSearchClose": MessageLookupByLibrary.simpleMessage("关闭搜索"),
    "srvSearchEmpty": MessageLookupByLibrary.simpleMessage("没有找到"),
    "srvSearchEmptyText": MessageLookupByLibrary.simpleMessage(
      "在所有分组的节点名称中搜索。",
    ),
    "srvSearchHint": MessageLookupByLibrary.simpleMessage("节点名称"),
    "srvSearchInGroups": m117,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage("显示所选节点"),
    "srvSort": m118,
    "srvSortDelay": MessageLookupByLibrary.simpleMessage("延迟"),
    "srvSortName": MessageLookupByLibrary.simpleMessage("名称"),
    "srvSortProfile": MessageLookupByLibrary.simpleMessage("按配置顺序"),
    "srvTestAll": MessageLookupByLibrary.simpleMessage("所有分组"),
    "srvTestAllTooltip": MessageLookupByLibrary.simpleMessage("测试所有分组"),
    "srvTypeFallback": MessageLookupByLibrary.simpleMessage("备用"),
    "srvTypeLoadBalance": MessageLookupByLibrary.simpleMessage("负载均衡"),
    "srvTypeRelay": MessageLookupByLibrary.simpleMessage("链式"),
    "srvTypeSelect": MessageLookupByLibrary.simpleMessage("手动"),
    "srvTypeUrlTest": MessageLookupByLibrary.simpleMessage("自动"),
    "srvUnpinNode": m119,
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
    "subDaysLeft": m120,
    "subExpired": MessageLookupByLibrary.simpleMessage("已过期"),
    "subHoursLeft": m121,
    "subRemaining": m122,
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
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tools": MessageLookupByLibrary.simpleMessage("工具"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "traffic": MessageLookupByLibrary.simpleMessage("流量"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "transferConfirm": m123,
    "transferFrom": m124,
    "transferFromDesc": MessageLookupByLibrary.simpleMessage(
      "此处的所有配置和设置将被替换为对方的数据",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage("数据已迁移"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("未知网络错误"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "upToDate": MessageLookupByLibrary.simpleMessage("已是最新版本"),
    "updateAvailable": m125,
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
    "updateToVersion": m126,
    "updates": MessageLookupByLibrary.simpleMessage("更新"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过URL获取配置文件"),
    "urlTip": m127,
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
    "yearsAgo": m128,
    "zh_CN": MessageLookupByLibrary.simpleMessage("中文简体"),
  };
}
