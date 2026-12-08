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

  static String m6(label) => "${label}不能为空";

  static String m7(upstream) => "基于 ${upstream} (GPL-3.0)，自 2026 年起独立修改 · 无担保";

  static String m8(name) => "打开分组 ${name}";

  static String m9(count) => "${count} 小时前";

  static String m10(ip) => "检测时会通过 HTTPS 将 ${ip} 发送给下方各服务，以查询其归属、风险和网络类型。";

  static String m11(version) => "内核 ${version}";

  static String m12(version) => "所选 ${version} 加载失败";

  static String m13(version) => "所选 ${version} 未能加载";

  static String m14(count) => "${count} 分钟前";

  static String m15(count) => "${count} 个月前";

  static String m16(label) => "暂无${label}";

  static String m17(name) => "当前经由 ${name}";

  static String m18(name) => "已固定 ${name}";

  static String m19(count) => "${count} 个分组";

  static String m20(count) => "${count} 个节点";

  static String m21(count) => "${count} 条规则";

  static String m22(source) => "经由 ${source}";

  static String m23(count) => "${count} 个列表";

  static String m24(count) => "${count} 个场景";

  static String m25(count) => "${count} 条规则";

  static String m26(count) => "${count} 个服务器";

  static String m27(count) => "已选择 ${count} 项";

  static String m28(code) => "服务器返回 HTTP ${code}";

  static String m29(hex) => "颜色 ${hex}";

  static String m30(version) => "版本 ${version}";

  static String m31(mode, count) => "${mode} · 已改 ${count} 个";

  static String m32(host) => "WebDAV：${host}";

  static String m33(version) => "${version} · 运行中";

  static String m34(count) => "${Intl.plural(count, other: '全部 ${count} 项')}";

  static String m35(count, total) => "DNS · 已选 ${count}/${total}";

  static String m36(count, total) => "${count}/${total}";

  static String m37(mode) => "内核不支持“${mode}”模式，当前以 fakeIp 运行。请选择一种模式。";

  static String m38(mode) => "自定义 · ${mode}";

  static String m39(source) => "来源：${source}。点按数据库可更改地址。";

  static String m40(name) => "更新 ${name}";

  static String m41(count) => "${Intl.plural(count, other: '${count} 个地址')}";

  static String m42(address) => "其他设备可以连接到 ${address}";

  static String m43(level) => "${level}，但不超过上方所选";

  static String m44(level) => "内核：${level}";

  static String m45(mtu) => "自定义 · ${mtu}";

  static String m46(min, max) => "${min} 到 ${max}";

  static String m47(condition) => "非 ${condition}";

  static String m48(network) => "当前：${network}";

  static String m49(action) => "无匹配：${action}";

  static String m50(number, action) => "规则 ${number}：${action}";

  static String m51(name) => "配置 ${name}";

  static String m52(number) => "编辑规则 ${number}";

  static String m53(number) => "规则 ${number}";

  static String m54(state) => "开 · 当前：${state}";

  static String m55(network) => "当前网络：${network}";

  static String m56(number) => "与规则 ${number} 同等精确：它在上方，先被检查";

  static String m57(number) => "与规则 ${number} 同等精确：此规则在上方，先被检查";

  static String m58(ssid) => "Wi-Fi ${ssid}";

  static String m59(port) =>
      "Flint 会自行设置密码，防止其他应用擅自使用该端口。请在设置为使用 127.0.0.1:${port} 的应用中填写这些信息。";

  static String m60(count) => "已选：${count}";

  static String m61(time) => "${time}更新";

  static String m62(count) => "${Intl.plural(count, other: '${count} 条规则')}";

  static String m63(count) =>
      "${Intl.plural(count, other: '删除 ${count} 条规则？')}";

  static String m64(count) =>
      "${Intl.plural(count, other: '已删除 ${count} 条规则')}";

  static String m65(name) => "删除脚本“${name}”？";

  static String m66(names) => "配置中缺少规则引用的分组或节点：${names}";

  static String m67(error) => "新版脚本未通过检查，继续使用旧版：${error}";

  static String m68(count) => "${Intl.plural(count, other: '${count} 个脚本')}";

  static String m69(profile) => "${profile} 的 YAML 未设置网站识别，正在使用 Flint 的设置";

  static String m70(profile) => "${profile} 的 YAML 设置了自己的网站识别，正在使用它";

  static String m71(count) => "例外：${count}";

  static String m72(profile) => "网站识别已关闭：${profile} 的 YAML 中也没有";

  static String m73(profile) => "${profile} 的 YAML 设置了自己的网站识别，Flint 正在替换它";

  static String m74(ports) => "端口 ${ports}";

  static String m75(protocol) => "${protocol}：编辑端口";

  static String m76(protocol) => "${protocol} 端口";

  static String m77(profile) => "${profile} 的 YAML 关闭了网站识别，Flint 不会开启它";

  static String m78(percent) => "当前 ${percent}%";

  static String m79(app) => "来自本机上的 ${app}";

  static String m80(stack, mtu) => "协议栈 ${stack} · MTU ${mtu}";

  static String m81(value) => "自定义：${value}";

  static String m82(verge, cfw) =>
      "在更新订阅和提供者时发送。Verge 为 ${verge}，CFW 为 ${cfw}。";

  static String m83(time) => "上次备份：${time}";

  static String m84(port) => "只有设置为使用 127.0.0.1:${port} 的应用经过 Flint，其他流量直连。";

  static String m85(port) =>
      "手机的所有流量都经过 Flint。在“仅端口”模式下，只有设置为使用 127.0.0.1:${port} 的应用经过 Flint。";

  static String m86(count) => "${Intl.plural(count, other: '剩余${count}天')}";

  static String m87(count) => "${Intl.plural(count, other: '剩余${count}小时')}";

  static String m88(value) => "剩余${value}";

  static String m89(app) => "用 ${app} 的数据替换此处的全部数据？Android 权限按应用授予，之后会重新询问。";

  static String m90(app) => "从 ${app} 迁移";

  static String m91(version) => "Flint ${version} 可用";

  static String m92(version) => "更新到 ${version}";

  static String m93(label) => "${label}必须为URL";

  static String m94(count) => "${count} 年前";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("关于"),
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
    "advanced": MessageLookupByLibrary.simpleMessage("高级"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApplications": MessageLookupByLibrary.simpleMessage("所有应用"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允许应用绕过VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("局域网代理"),
    "appListRestrictedBody": MessageLookupByLibrary.simpleMessage(
      "此手机向 Flint 隐藏了部分已安装应用。请在 Flint 的权限中允许“获取已安装应用列表”以显示全部应用。",
    ),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "appRoutingSearchHint": MessageLookupByLibrary.simpleMessage("搜索应用"),
    "appearance": MessageLookupByLibrary.simpleMessage("外观"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("追加系统DNS"),
    "application": MessageLookupByLibrary.simpleMessage("应用程序"),
    "auto": MessageLookupByLibrary.simpleMessage("自动"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "每天检查一次 GitHub 发布版本",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("打开应用时连接"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔（分钟）"),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "若要在应用处于后台时自动切换，请始终允许访问位置信息。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "该备份来自更新版本的应用，请先更新本应用",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage("正在检查更新…"),
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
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
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心状态"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "creationTime": MessageLookupByLibrary.simpleMessage("创建时间"),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("仪表盘"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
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
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方api，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "diagnostics": MessageLookupByLibrary.simpleMessage("诊断"),
    "direct": MessageLookupByLibrary.simpleMessage("直连"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免责声明"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint 是基于 GNU GPL-3.0 许可发布的自由开源软件，按“原样”提供，不提供任何担保。请自行遵守适用法律法规。",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("已断开"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS劫持"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS模式"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("要覆写的键"),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS 查询"),
    "dnsQueriesDesc": MessageLookupByLibrary.simpleMessage("核心处理的最近 DNS 查询"),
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
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("编辑全局规则"),
    "editRule": MessageLookupByLibrary.simpleMessage("编辑规则"),
    "emptyTip": m6,
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "engine": MessageLookupByLibrary.simpleMessage("引擎"),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "expand": MessageLookupByLibrary.simpleMessage("标准"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("导出日志"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表现力"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("外部获取"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上传配置文件"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("文件有修改，是否保存修改"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage("所有连接"),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage("仅在规则需要时"),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要强制重启核心吗？"),
    "forkOf": m7,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果缤纷"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低内存模式"),
    "global": MessageLookupByLibrary.simpleMessage("全局"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("前往配置脚本"),
    "groupNow": MessageLookupByLibrary.simpleMessage("当前"),
    "groupOpen": m8,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hoursAgo": m9,
    "iconStyle": MessageLookupByLibrary.simpleMessage("图标样式"),
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("从URL导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过URL导入"),
    "inUse": MessageLookupByLibrary.simpleMessage("正在使用"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "备份中包含 WebDAV 凭据",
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
    "ipQualityIntro": m10,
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
    "ja": MessageLookupByLibrary.simpleMessage("日语"),
    "justNow": MessageLookupByLibrary.simpleMessage("刚刚"),
    "key": MessageLookupByLibrary.simpleMessage("键"),
    "language": MessageLookupByLibrary.simpleMessage("语言"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("测量中"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("测试延迟"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("ms"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage("未测延迟"),
    "layout": MessageLookupByLibrary.simpleMessage("布局"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage("法律声明"),
    "libBundled": MessageLookupByLibrary.simpleMessage("内置（默认）"),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("内置"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("内置"),
    "libCore": m11,
    "libDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("不兼容（内核版本过旧）"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("已安装"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("加载发行版失败"),
    "libLoadFailed": m12,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("需要更新应用"),
    "libNotAttached": m13,
    "libRunning": MessageLookupByLibrary.simpleMessage("运行中"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("无法确定"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "切换将重新加载内核并断开当前连接。是否继续？",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage("切换内核版本"),
    "libUse": MessageLookupByLibrary.simpleMessage("使用"),
    "license": MessageLookupByLibrary.simpleMessage("许可证"),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "list": MessageLookupByLibrary.simpleMessage("列表"),
    "listen": MessageLookupByLibrary.simpleMessage("监听"),
    "local": MessageLookupByLibrary.simpleMessage("本地"),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "为了识别您的Wi-Fi网络名称，Android需要位置权限。我们仅用于读取SSID，不会保存坐标。",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage("位置权限"),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "已授予权限，但设备的定位服务已关闭。请在系统设置中开启定位，以便读取 Wi-Fi 网络名称。",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("日志"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("日志捕获记录"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "loose": MessageLookupByLibrary.simpleMessage("宽松"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("最小化而非退出"),
    "minutesAgo": m14,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "monthsAgo": m15,
    "more": MessageLookupByLibrary.simpleMessage("更多"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("网络检测"),
    "networkException": MessageLookupByLibrary.simpleMessage("网络异常，请检查连接后重试"),
    "networkRulesConditionAnyCellular": MessageLookupByLibrary.simpleMessage(
      "移动网络",
    ),
    "networkRulesConditionAnyEthernet": MessageLookupByLibrary.simpleMessage(
      "以太网",
    ),
    "networkRulesConditionAnyWifi": MessageLookupByLibrary.simpleMessage(
      "任意 Wi-Fi",
    ),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage("删除此规则？"),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage("网络规则"),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("网络速度"),
    "networkType": MessageLookupByLibrary.simpleMessage("网络类型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noProxy": MessageLookupByLibrary.simpleMessage("没有可用的代理"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析IP"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("没有配置文件,请先添加配置文件"),
    "nullTip": m16,
    "onlyIcon": MessageLookupByLibrary.simpleMessage("仅图标"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆写"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆写DNS"),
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
    "pinNowVia": m17,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "pinned": MessageLookupByLibrary.simpleMessage("已固定"),
    "pinnedNode": m18,
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("连接"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("断开连接"),
    "preferH3": MessageLookupByLibrary.simpleMessage("优先 H3"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "process": MessageLookupByLibrary.simpleMessage("进程"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入有效间隔时间格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入自动更新间隔时间"),
    "profileGroupCount": m19,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改,是否关闭自动更新 ",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置名称",
    ),
    "profileNodeCount": m20,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效配置URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理链"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("修剪缓存"),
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
    "remoteDestination": MessageLookupByLibrary.simpleMessage("远程目标"),
    "request": MessageLookupByLibrary.simpleMessage("请求"),
    "requests": MessageLookupByLibrary.simpleMessage("请求"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("查看最近请求记录"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage("恢复默认设置？"),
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
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要重启核心吗？"),
    "restore": MessageLookupByLibrary.simpleMessage("恢复"),
    "restoreException": MessageLookupByLibrary.simpleMessage("恢复异常"),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("恢复策略"),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage("兼容"),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage("覆盖"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("路由地址"),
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
    "routingAddServer": MessageLookupByLibrary.simpleMessage("添加服务器"),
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
    "routingCreateGroup": MessageLookupByLibrary.simpleMessage("创建分组"),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "无法删除：仍在使用中。请先移除引用。",
    ),
    "routingEditGroup": MessageLookupByLibrary.simpleMessage("编辑分组"),
    "routingEditProxy": MessageLookupByLibrary.simpleMessage("编辑服务器"),
    "routingEverythingElse": MessageLookupByLibrary.simpleMessage("其他所有"),
    "routingGlobalRules": MessageLookupByLibrary.simpleMessage("全局规则"),
    "routingGlobalRulesCount": m21,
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
    "routingGroupVia": m22,
    "routingGroups": MessageLookupByLibrary.simpleMessage("分组"),
    "routingGroupsSubtitle": MessageLookupByLibrary.simpleMessage("如何选择服务器"),
    "routingHideSystemApps": MessageLookupByLibrary.simpleMessage("隐藏系统应用"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage("无法读取该链接"),
    "routingListBehavior": MessageLookupByLibrary.simpleMessage("匹配类型"),
    "routingListByCountry": MessageLookupByLibrary.simpleMessage("按国家"),
    "routingListCount": m23,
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
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("暂无分组"),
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
    "routingNoServers": MessageLookupByLibrary.simpleMessage("暂无服务器"),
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
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "该高级分组请在 YAML 中编辑",
    ),
    "routingRename": MessageLookupByLibrary.simpleMessage("重命名"),
    "routingRuleByList": MessageLookupByLibrary.simpleMessage("按列表"),
    "routingRuleByMatcher": MessageLookupByLibrary.simpleMessage("按条件"),
    "routingRuleCombined": MessageLookupByLibrary.simpleMessage("组合条件"),
    "routingRules": MessageLookupByLibrary.simpleMessage("路由规则"),
    "routingScenarioCount": m24,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage("场景名称"),
    "routingScenarioRuleCount": m25,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("场景"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("搜索"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("发送到"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage("已添加服务器"),
    "routingServerCount": m26,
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
    "routingViaVpn": MessageLookupByLibrary.simpleMessage("经 VPN"),
    "ru": MessageLookupByLibrary.simpleMessage("俄语"),
    "rule": MessageLookupByLibrary.simpleMessage("规则"),
    "ruleName": MessageLookupByLibrary.simpleMessage("规则名称"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("规则提供者"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("保存更改？"),
    "script": MessageLookupByLibrary.simpleMessage("脚本"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "脚本模式，使用外部扩展脚本，提供一键覆写配置的能力",
    ),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectedCountTitle": m27,
    "serverHttpError": m28,
    "setAbout": MessageLookupByLibrary.simpleMessage("关于"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "自动检查更新和开发者模式将恢复默认值。",
    ),
    "setAccentColor": m29,
    "setAccentCustom": MessageLookupByLibrary.simpleMessage("自定义颜色"),
    "setAccentRemove": MessageLookupByLibrary.simpleMessage("移除此颜色"),
    "setAccentWallpaper": MessageLookupByLibrary.simpleMessage("取自壁纸"),
    "setAccentWallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "Material You：颜色取自壁纸",
    ),
    "setAccentWallpaperShort": MessageLookupByLibrary.simpleMessage("取自壁纸"),
    "setAdd": MessageLookupByLibrary.simpleMessage("添加"),
    "setAdvanced": MessageLookupByLibrary.simpleMessage("高级"),
    "setAdvancedDesc": MessageLookupByLibrary.simpleMessage(
      "隧道、DNS、内核、地理数据库、日志",
    ),
    "setAdvancedResetText": MessageLookupByLibrary.simpleMessage(
      "隧道、DNS、网站识别、内核、地理数据库、行为和日志将恢复默认值。规则、脚本和配置会保留。",
    ),
    "setAllowBypass": MessageLookupByLibrary.simpleMessage("允许应用绕过 VPN"),
    "setAllowBypassDesc": MessageLookupByLibrary.simpleMessage("应用可自行绕过 VPN"),
    "setAppVersion": m30,
    "setAppearance": MessageLookupByLibrary.simpleMessage("外观"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "主题、强调色、背景、字号和语言将恢复默认值。",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("应用"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("所有应用"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("除外"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("已选"),
    "setAppsSummary": m31,
    "setAsnDesc": MessageLookupByLibrary.simpleMessage("运营商网络"),
    "setAutoRun": MessageLookupByLibrary.simpleMessage("打开时连接"),
    "setAutoStart": MessageLookupByLibrary.simpleMessage("手机开机时连接"),
    "setAutoStartDesc": MessageLookupByLibrary.simpleMessage("Flint 更新后也会连接"),
    "setBackup": MessageLookupByLibrary.simpleMessage("备份"),
    "setBackupBound": m32,
    "setBackupDone": MessageLookupByLibrary.simpleMessage("备份已保存"),
    "setBackupMake": MessageLookupByLibrary.simpleMessage("创建备份"),
    "setBackupNotBound": MessageLookupByLibrary.simpleMessage("未绑定 WebDAV"),
    "setBackupResetText": MessageLookupByLibrary.simpleMessage(
      "恢复策略和备份中的 WebDAV 数据将恢复默认值。WebDAV 绑定会保留。",
    ),
    "setBackupRestoreFile": MessageLookupByLibrary.simpleMessage("从文件恢复"),
    "setBatteryText": MessageLookupByLibrary.simpleMessage(
      "否则 Android 可能会停止 VPN",
    ),
    "setBatteryTitle": MessageLookupByLibrary.simpleMessage("允许后台运行"),
    "setBehavior": MessageLookupByLibrary.simpleMessage("行为"),
    "setBehaviorDesc": MessageLookupByLibrary.simpleMessage("切换节点、“返回”"),
    "setBehaviorResetText": MessageLookupByLibrary.simpleMessage(
      "关闭连接、“返回”和从最近任务隐藏将恢复默认值。",
    ),
    "setBypass": MessageLookupByLibrary.simpleMessage("代理例外"),
    "setBypassAdd": MessageLookupByLibrary.simpleMessage("添加地址"),
    "setBypassDesc": MessageLookupByLibrary.simpleMessage("不经过代理的地址"),
    "setBypassField": MessageLookupByLibrary.simpleMessage("地址或通配符"),
    "setBypassHint": MessageLookupByLibrary.simpleMessage("仅在系统代理开启时生效。"),
    "setChangeRefused": MessageLookupByLibrary.simpleMessage(
      "内核未接受该设置更改，已恢复为之前的值",
    ),
    "setClearData": MessageLookupByLibrary.simpleMessage("重置所有数据"),
    "setClearDataConfirm": MessageLookupByLibrary.simpleMessage("重置所有数据？"),
    "setClearDataText": MessageLookupByLibrary.simpleMessage(
      "配置、规则和设置将被永久删除，Flint 将从头开始。",
    ),
    "setCloseConnections": MessageLookupByLibrary.simpleMessage("切换节点时关闭连接"),
    "setCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "断开已有连接，让新连接立即走新节点",
    ),
    "setCopied": MessageLookupByLibrary.simpleMessage("已复制"),
    "setCopy": MessageLookupByLibrary.simpleMessage("复制"),
    "setCore": MessageLookupByLibrary.simpleMessage("内核"),
    "setCoreAlreadyBundled": MessageLookupByLibrary.simpleMessage("当前已选择内置内核"),
    "setCoreCheckVersions": MessageLookupByLibrary.simpleMessage("检查可用版本"),
    "setCoreDownload": MessageLookupByLibrary.simpleMessage("下载"),
    "setCoreMatch": MessageLookupByLibrary.simpleMessage("所选内核与运行中的内核一致。"),
    "setCoreNoReleases": MessageLookupByLibrary.simpleMessage("暂无适用于本机的其他版本。"),
    "setCoreProblem": MessageLookupByLibrary.simpleMessage("内核不符"),
    "setCoreResetText": MessageLookupByLibrary.simpleMessage(
      "测试地址、User-Agent、进程查找、TCP 并发、地理数据加载和 hosts 将恢复默认值。",
    ),
    "setCoreRestoreBundled": MessageLookupByLibrary.simpleMessage("恢复内置内核"),
    "setCoreRestoreBundledDesc": MessageLookupByLibrary.simpleMessage(
      "Flint 将运行应用自带的内核并重新连接",
    ),
    "setCoreRunningSummary": m33,
    "setCoreSearching": MessageLookupByLibrary.simpleMessage("正在查找版本…"),
    "setCoreStopped": MessageLookupByLibrary.simpleMessage("未运行"),
    "setCoreStoppedHint": MessageLookupByLibrary.simpleMessage("内核会在连接时启动。"),
    "setCoreVersion": MessageLookupByLibrary.simpleMessage("内核版本"),
    "setDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "setDeletePicked": MessageLookupByLibrary.simpleMessage("删除所选"),
    "setDeveloper": MessageLookupByLibrary.simpleMessage("开发者"),
    "setDeveloperResetText": MessageLookupByLibrary.simpleMessage(
      "开发者模式将关闭，此项会从“高级”中消失。",
    ),
    "setDiagnostics": MessageLookupByLibrary.simpleMessage("诊断"),
    "setDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "setDnsAddServer": MessageLookupByLibrary.simpleMessage("添加服务器"),
    "setDnsAppendSystem": MessageLookupByLibrary.simpleMessage("追加系统 DNS"),
    "setDnsAppendSystemDesc": MessageLookupByLibrary.simpleMessage(
      "将系统服务器加到域名服务器列表末尾",
    ),
    "setDnsBootstrapInvalid": MessageLookupByLibrary.simpleMessage(
      "引导服务器只能是 IP 地址",
    ),
    "setDnsDefaultNameserver": MessageLookupByLibrary.simpleMessage("引导服务器"),
    "setDnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用于解析其他域名服务器的地址；仅限 IP",
    ),
    "setDnsDomainField": MessageLookupByLibrary.simpleMessage("域名"),
    "setDnsEnable": MessageLookupByLibrary.simpleMessage("内核 DNS"),
    "setDnsEnableDesc": MessageLookupByLibrary.simpleMessage("mihomo 内置的域名服务器"),
    "setDnsFakeIpFilter": MessageLookupByLibrary.simpleMessage("fake-ip 例外"),
    "setDnsFakeIpFilterAdd": MessageLookupByLibrary.simpleMessage("添加域名"),
    "setDnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage(
      "这些域名会获得真实地址",
    ),
    "setDnsFakeIpRange": MessageLookupByLibrary.simpleMessage("fake-ip 范围"),
    "setDnsHijack": MessageLookupByLibrary.simpleMessage("DNS 劫持"),
    "setDnsHijackDesc": MessageLookupByLibrary.simpleMessage("自行应答应用的 DNS 查询"),
    "setDnsKeyDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "引导 DNS",
    ),
    "setDnsKeyEnable": MessageLookupByLibrary.simpleMessage("内核 DNS 开启"),
    "setDnsKeyEnhancedMode": MessageLookupByLibrary.simpleMessage("DNS 模式"),
    "setDnsKeyFakeIpFilter": MessageLookupByLibrary.simpleMessage("fake-ip 例外"),
    "setDnsKeyFakeIpRange": MessageLookupByLibrary.simpleMessage("fake-ip 范围"),
    "setDnsKeyIpv6": MessageLookupByLibrary.simpleMessage("IPv6 应答"),
    "setDnsKeyListen": MessageLookupByLibrary.simpleMessage("DNS 服务器地址"),
    "setDnsKeyNameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "setDnsKeyNameserverPolicy": MessageLookupByLibrary.simpleMessage("服务器策略"),
    "setDnsKeyPreferH3": MessageLookupByLibrary.simpleMessage("DoH 使用 HTTP/3"),
    "setDnsKeyProxyNameserver": MessageLookupByLibrary.simpleMessage("节点 DNS"),
    "setDnsKeyProxyPolicy": MessageLookupByLibrary.simpleMessage("节点策略"),
    "setDnsKeyRespectRules": MessageLookupByLibrary.simpleMessage("DNS 遵循规则"),
    "setDnsKeyUseHosts": MessageLookupByLibrary.simpleMessage("自定义 hosts"),
    "setDnsKeyUseSystemHosts": MessageLookupByLibrary.simpleMessage("系统 hosts"),
    "setDnsKeys": MessageLookupByLibrary.simpleMessage("覆盖哪些项"),
    "setDnsKeysAll": m34,
    "setDnsKeysCounter": m35,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint 只替换配置 DNS 中已勾选的项，其余沿用配置。修改过的设置会自动勾选。",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("无"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint 将不再覆盖配置中的 DNS 项。",
    ),
    "setDnsKeysSome": m36,
    "setDnsListen": MessageLookupByLibrary.simpleMessage("DNS 服务器地址"),
    "setDnsListenInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入 0.0.0.0:1053 形式的地址",
    ),
    "setDnsModeFakeIp": MessageLookupByLibrary.simpleMessage(
      "fakeIp — 最快：应用立即获得一个占位地址，由服务器解析域名。",
    ),
    "setDnsModeNormal": MessageLookupByLibrary.simpleMessage(
      "normal — 普通 DNS 应答，不替换地址。",
    ),
    "setDnsModeRedirHost": MessageLookupByLibrary.simpleMessage(
      "redirHost — 返回真实地址，并按规则匹配域名。",
    ),
    "setDnsModeUnsupported": m37,
    "setDnsMore": MessageLookupByLibrary.simpleMessage("更多"),
    "setDnsMoreDesc": MessageLookupByLibrary.simpleMessage(
      "默认与代理服务器、策略、fake-ip 过滤、规则、系统 DNS",
    ),
    "setDnsOverride": MessageLookupByLibrary.simpleMessage("用自定义 DNS 覆盖配置"),
    "setDnsOverrideDesc": MessageLookupByLibrary.simpleMessage("关闭则使用配置中的 DNS"),
    "setDnsOwn": m38,
    "setDnsPlain": MessageLookupByLibrary.simpleMessage("普通 DNS"),
    "setDnsPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
    "setDnsPolicyAdd": MessageLookupByLibrary.simpleMessage("添加条目"),
    "setDnsPolicyDesc": MessageLookupByLibrary.simpleMessage("为特定域名指定服务器"),
    "setDnsPolicyKey": MessageLookupByLibrary.simpleMessage(
      "域名或集合 (geosite:…)",
    ),
    "setDnsPolicyValue": MessageLookupByLibrary.simpleMessage("服务器，用逗号分隔"),
    "setDnsPreferH3": MessageLookupByLibrary.simpleMessage("DoH 使用 HTTP/3"),
    "setDnsProfile": MessageLookupByLibrary.simpleMessage("来自配置"),
    "setDnsProxyNameserver": MessageLookupByLibrary.simpleMessage("节点地址的服务器"),
    "setDnsProxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用于解析代理服务器的域名",
    ),
    "setDnsProxyPolicy": MessageLookupByLibrary.simpleMessage("节点地址策略"),
    "setDnsProxyPolicyDesc": MessageLookupByLibrary.simpleMessage("为节点域名指定服务器"),
    "setDnsResetText": MessageLookupByLibrary.simpleMessage(
      "所有 DNS 设置将恢复默认值，Flint 不会覆盖配置中的 DNS。",
    ),
    "setDnsRespectRules": MessageLookupByLibrary.simpleMessage("DNS 遵循规则"),
    "setDnsRespectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "向域名服务器的查询遵循配置规则",
    ),
    "setDnsServerField": MessageLookupByLibrary.simpleMessage("服务器地址"),
    "setDnsServerInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入服务器：IP、域名或 https://、tls://、quic://…",
    ),
    "setDnsServersEmpty": MessageLookupByLibrary.simpleMessage(
      "至少需要一个服务器：列表为空时，使用配置中的或默认的服务器。",
    ),
    "setDnsServersEmptyWarning": MessageLookupByLibrary.simpleMessage(
      "服务器列表为空，正在改用配置中的或默认的服务器。请在此处或“更多”中添加服务器。",
    ),
    "setDnsSystem": MessageLookupByLibrary.simpleMessage("系统"),
    "setDnsUseHosts": MessageLookupByLibrary.simpleMessage("自定义 hosts"),
    "setDnsUseHostsDesc": MessageLookupByLibrary.simpleMessage(
      "按“内核 › 自定义地址”应答",
    ),
    "setDnsUseSystemHosts": MessageLookupByLibrary.simpleMessage("系统 hosts"),
    "setDnsUsingFlint": MessageLookupByLibrary.simpleMessage(
      "配置未设置 DNS，正在使用 Flint 的 DNS。",
    ),
    "setDnsUsingProfile": MessageLookupByLibrary.simpleMessage("正在使用配置中的 DNS。"),
    "setDnsUsingProfileWithSystem": MessageLookupByLibrary.simpleMessage(
      "正在使用配置中的 DNS，并在末尾追加系统 DNS。",
    ),
    "setEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "setErrorDuplicate": MessageLookupByLibrary.simpleMessage("该值已存在"),
    "setErrorEmpty": MessageLookupByLibrary.simpleMessage("请输入内容"),
    "setErrorNumber": MessageLookupByLibrary.simpleMessage("请输入数字"),
    "setErrorPassphraseMismatch": MessageLookupByLibrary.simpleMessage(
      "两次密码不一致",
    ),
    "setErrorPortConflict": MessageLookupByLibrary.simpleMessage("该端口已被其他入站使用"),
    "setErrorPortRange": MessageLookupByLibrary.simpleMessage(
      "端口范围 1024–49151",
    ),
    "setErrorUrl": MessageLookupByLibrary.simpleMessage("请输入 https://… 形式的地址"),
    "setFindAlways": MessageLookupByLibrary.simpleMessage("始终"),
    "setFindHint": MessageLookupByLibrary.simpleMessage(
      "“始终”会耗电。若配置中已设定模式，则以配置为准。",
    ),
    "setFindStrict": MessageLookupByLibrary.simpleMessage("用于规则"),
    "setGeoDaily": MessageLookupByLibrary.simpleMessage("每天"),
    "setGeoEvery3Days": MessageLookupByLibrary.simpleMessage("每 3 天"),
    "setGeoLoader": MessageLookupByLibrary.simpleMessage("轻量加载地理数据库"),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage("占用内存更少，加载更慢"),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage("尚未下载"),
    "setGeoSource": m39,
    "setGeoSourceMixed": MessageLookupByLibrary.simpleMessage(
      "每个数据库来源不同。点按数据库可更改地址。",
    ),
    "setGeoSummaryDaily": MessageLookupByLibrary.simpleMessage("每天更新"),
    "setGeoSummaryEvery3Days": MessageLookupByLibrary.simpleMessage("每 3 天更新"),
    "setGeoSummaryOff": MessageLookupByLibrary.simpleMessage("不自动更新"),
    "setGeoSummaryWeekly": MessageLookupByLibrary.simpleMessage("每周更新"),
    "setGeoUpdate": m40,
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage("全部更新"),
    "setGeoUpdated": MessageLookupByLibrary.simpleMessage("数据库已更新"),
    "setGeoUrl": MessageLookupByLibrary.simpleMessage("数据库地址"),
    "setGeoWeekly": MessageLookupByLibrary.simpleMessage("每周"),
    "setGeodata": MessageLookupByLibrary.simpleMessage("地理数据库"),
    "setGeodataHint": MessageLookupByLibrary.simpleMessage(
      "规则依据这些数据库识别国家、网站或运营商网络。",
    ),
    "setGeodataResetText": MessageLookupByLibrary.simpleMessage(
      "数据库地址和自动更新将恢复默认值。",
    ),
    "setGeoipDesc": MessageLookupByLibrary.simpleMessage("按 IP 判断国家"),
    "setGeositeDesc": MessageLookupByLibrary.simpleMessage("网站分类"),
    "setGlobalRules": MessageLookupByLibrary.simpleMessage("适用于所有配置的规则"),
    "setGlobalRulesAdd": MessageLookupByLibrary.simpleMessage("添加规则"),
    "setGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage("没有自定义规则"),
    "setGlobalRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "这些规则作用于任何配置之上，更新订阅后也不会丢失。例如：银行网站不走 VPN。",
    ),
    "setGlobalRulesHint": MessageLookupByLibrary.simpleMessage(
      "作用于任何配置之上，在配置规则之前自上而下匹配。",
    ),
    "setGlobalRulesResetText": MessageLookupByLibrary.simpleMessage(
      "所有适用于全部配置的规则都将被删除。",
    ),
    "setHide": MessageLookupByLibrary.simpleMessage("隐藏"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Flint 在后台运行时不显示在最近任务中",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("自定义地址 (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("添加地址"),
    "setHostsCount": m41,
    "setHostsHint": MessageLookupByLibrary.simpleMessage(
      "域名 → 地址。DNS 中开启“自定义 hosts”时生效。",
    ),
    "setHostsNone": MessageLookupByLibrary.simpleMessage("未设置"),
    "setHostsValue": MessageLookupByLibrary.simpleMessage("IP 地址，用逗号分隔"),
    "setHttpPort": MessageLookupByLibrary.simpleMessage("HTTP 端口"),
    "setIncludeDav": MessageLookupByLibrary.simpleMessage("备份中包含 WebDAV 信息"),
    "setIncludeDavWarn": MessageLookupByLibrary.simpleMessage(
      "WebDAV 密码将写入备份文件",
    ),
    "setIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "setIpv6Desc": MessageLookupByLibrary.simpleMessage("让 IPv6 流量通过隧道"),
    "setLan": MessageLookupByLibrary.simpleMessage("允许局域网访问"),
    "setLanDesc": m42,
    "setLanguage": MessageLookupByLibrary.simpleMessage("语言"),
    "setLanguageSystem": MessageLookupByLibrary.simpleMessage("跟随系统"),
    "setLogCap": MessageLookupByLibrary.simpleMessage("内核写入的内容不会超过“记录多少”的设置。"),
    "setLogDebug": MessageLookupByLibrary.simpleMessage("全部"),
    "setLogDebugDesc": MessageLookupByLibrary.simpleMessage("详细，用于排查问题；耗电"),
    "setLogError": MessageLookupByLibrary.simpleMessage("错误"),
    "setLogErrorDesc": MessageLookupByLibrary.simpleMessage("仅故障"),
    "setLogFile": MessageLookupByLibrary.simpleMessage("debug.log 文件"),
    "setLogFileDesc": MessageLookupByLibrary.simpleMessage(
      "旧记录会自动删除。可在诊断中导出该文件",
    ),
    "setLogInApp": MessageLookupByLibrary.simpleMessage("应用内日志"),
    "setLogInAppDesc": MessageLookupByLibrary.simpleMessage("最近事件显示在诊断的“日志”页"),
    "setLogInfo": MessageLookupByLibrary.simpleMessage("普通"),
    "setLogInfoDesc": MessageLookupByLibrary.simpleMessage("还有每个连接"),
    "setLogOpen": MessageLookupByLibrary.simpleMessage("打开日志"),
    "setLogOpenDesc": MessageLookupByLibrary.simpleMessage("诊断 › 日志"),
    "setLogRotation": MessageLookupByLibrary.simpleMessage("文件有大小上限，旧记录会被删除。"),
    "setLogSilent": MessageLookupByLibrary.simpleMessage("无"),
    "setLogSilentDesc": MessageLookupByLibrary.simpleMessage("内核不记录任何内容，包括错误"),
    "setLogSilentSwitch": MessageLookupByLibrary.simpleMessage("不记录任何内容"),
    "setLogSinks": MessageLookupByLibrary.simpleMessage("文件和 logcat 级别"),
    "setLogSinksDesc": m43,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("重要"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage("还有警告"),
    "setLogging": MessageLookupByLibrary.simpleMessage("日志"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "日志级别和输出位置将恢复默认值。",
    ),
    "setLoggingSummary": m44,
    "setLogin": MessageLookupByLibrary.simpleMessage("用户名"),
    "setMinimizeOnBack": MessageLookupByLibrary.simpleMessage("“返回”最小化 Flint"),
    "setMinimizeOnBackDesc": MessageLookupByLibrary.simpleMessage(
      "应用转到后台而不是关闭",
    ),
    "setMixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "setMixedPortDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP 和 SOCKS 共用一个端口",
    ),
    "setMmdbDesc": MessageLookupByLibrary.simpleMessage(
      "按 IP 判断国家（MaxMind 格式）",
    ),
    "setMtuCustom": MessageLookupByLibrary.simpleMessage("自定义"),
    "setMtuCustomValue": m45,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("编辑自定义 MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "越小在移动网络和隧道中越可靠，越大在家中越快。",
    ),
    "setMtuRange": m46,
    "setMtuTitle": MessageLookupByLibrary.simpleMessage("自定义 MTU"),
    "setNetActionLeave": MessageLookupByLibrary.simpleMessage("VPN 保持不变"),
    "setNetActionOff": MessageLookupByLibrary.simpleMessage("关闭 VPN"),
    "setNetActionOn": MessageLookupByLibrary.simpleMessage("开启 VPN"),
    "setNetAddCondition": MessageLookupByLibrary.simpleMessage("条件"),
    "setNetAnd": MessageLookupByLibrary.simpleMessage("且"),
    "setNetConditionTitle": MessageLookupByLibrary.simpleMessage("条件"),
    "setNetDefaultSection": MessageLookupByLibrary.simpleMessage("都不匹配时"),
    "setNetIf": MessageLookupByLibrary.simpleMessage("如果"),
    "setNetJoinAnd": MessageLookupByLibrary.simpleMessage("且"),
    "setNetJoinOr": MessageLookupByLibrary.simpleMessage("或"),
    "setNetKindProfile": MessageLookupByLibrary.simpleMessage("当前配置"),
    "setNetKindWifiNamed": MessageLookupByLibrary.simpleMessage("按名称的 Wi-Fi"),
    "setNetLeave": MessageLookupByLibrary.simpleMessage("不变"),
    "setNetLocationNeeded": MessageLookupByLibrary.simpleMessage(
      "需要位置权限才能读取 Wi-Fi 名称",
    ),
    "setNetLocationOff": MessageLookupByLibrary.simpleMessage(
      "请开启定位以读取 Wi-Fi 名称",
    ),
    "setNetManualProfile": MessageLookupByLibrary.simpleMessage("配置已手动选择"),
    "setNetManualTitle": MessageLookupByLibrary.simpleMessage("手动，直到网络变化"),
    "setNetManualVpnOff": MessageLookupByLibrary.simpleMessage("VPN 已手动关闭"),
    "setNetManualVpnOn": MessageLookupByLibrary.simpleMessage("VPN 已手动开启"),
    "setNetMatchContains": MessageLookupByLibrary.simpleMessage("包含"),
    "setNetMatchExact": MessageLookupByLibrary.simpleMessage("完全一致"),
    "setNetMatchHint": MessageLookupByLibrary.simpleMessage(
      "“或”满足任一条件即可，“且”需要全部满足。",
    ),
    "setNetMatchPrefix": MessageLookupByLibrary.simpleMessage("开头匹配"),
    "setNetMoveEarlier": MessageLookupByLibrary.simpleMessage("更早检查"),
    "setNetMoveLater": MessageLookupByLibrary.simpleMessage("更晚检查"),
    "setNetNegate": MessageLookupByLibrary.simpleMessage("反向"),
    "setNetNegateDesc": MessageLookupByLibrary.simpleMessage("条件不满足时匹配"),
    "setNetNone": MessageLookupByLibrary.simpleMessage("无网络"),
    "setNetNot": m47,
    "setNetNow": m48,
    "setNetNowDefault": m49,
    "setNetNowRule": m50,
    "setNetOr": MessageLookupByLibrary.simpleMessage("或"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "精确网络优先；同等时按从上到下的顺序。",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "请至少添加一个条件。",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "该规则不会改变任何内容：请选择 VPN 操作或配置。",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("配置"),
    "setNetProfileIs": m51,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("不切换"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "setNetRuleEdit": m52,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage("无法识别该规则"),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("已匹配"),
    "setNetRuleN": m53,
    "setNetRuleName": MessageLookupByLibrary.simpleMessage("名称"),
    "setNetRuleNameHint": MessageLookupByLibrary.simpleMessage("可选"),
    "setNetRuleNew": MessageLookupByLibrary.simpleMessage("新规则"),
    "setNetRulesEmpty": MessageLookupByLibrary.simpleMessage("暂无规则"),
    "setNetRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "例如：在家用 Wi-Fi 下关闭 VPN，移动数据时开启。",
    ),
    "setNetRulesManualSummary": MessageLookupByLibrary.simpleMessage(
      "开 · 手动，直到网络变化",
    ),
    "setNetRulesOnSummary": m54,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "规则会保留。总开关和“都不匹配时”将恢复默认值。",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage("VPN 保持不变"),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN 关闭"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN 开启"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("网络名称 (SSID)"),
    "setNetThisNetwork": m55,
    "setNetTieAfter": m56,
    "setNetTieBefore": m57,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("开启"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN 不变"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN 关"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN 开"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m58,
    "setOff": MessageLookupByLibrary.simpleMessage("关"),
    "setOn": MessageLookupByLibrary.simpleMessage("开"),
    "setPassphrase": MessageLookupByLibrary.simpleMessage("密码"),
    "setPassphraseBackupText": MessageLookupByLibrary.simpleMessage(
      "WebDAV 备份会被加密，没有此密码将无法恢复。",
    ),
    "setPassphraseBackupTitle": MessageLookupByLibrary.simpleMessage("备份密码"),
    "setPassphraseRepeat": MessageLookupByLibrary.simpleMessage("再次输入密码"),
    "setPassphraseRestoreTitle": MessageLookupByLibrary.simpleMessage("备份密码"),
    "setPassword": MessageLookupByLibrary.simpleMessage("密码"),
    "setPasswordAuto": MessageLookupByLibrary.simpleMessage("已设置"),
    "setPasswordDesc": MessageLookupByLibrary.simpleMessage("要求连接提供用户名和密码"),
    "setPasswordNone": MessageLookupByLibrary.simpleMessage("不需要"),
    "setPasswordOffText": MessageLookupByLibrary.simpleMessage(
      "内核当前允许无需密码连接到该端口。",
    ),
    "setPasswordPending": MessageLookupByLibrary.simpleMessage("首次连接后显示"),
    "setPasswordProfile": MessageLookupByLibrary.simpleMessage("来自配置"),
    "setPasswordProfileText": MessageLookupByLibrary.simpleMessage(
      "配置或其脚本为端口设置了自己的登录信息，内核会使用它们而不是 Flint 的密码。",
    ),
    "setPasswordText": m59,
    "setPasswordTitle": MessageLookupByLibrary.simpleMessage("端口用户名和密码"),
    "setPasswordUnknown": MessageLookupByLibrary.simpleMessage("连接后"),
    "setPasswordUnknownText": MessageLookupByLibrary.simpleMessage(
      "端口的用户名和密码在首次连接后才能确定：由配置、其脚本或 Flint 设置。",
    ),
    "setPick": MessageLookupByLibrary.simpleMessage("选择"),
    "setPicked": m60,
    "setPirateIcon": MessageLookupByLibrary.simpleMessage("海盗图标"),
    "setPirateIconDesc": MessageLookupByLibrary.simpleMessage("主屏幕上的弗林特船长"),
    "setPortZeroHint": MessageLookupByLibrary.simpleMessage("0 表示关闭该端口。"),
    "setProfileAdd": MessageLookupByLibrary.simpleMessage("添加配置"),
    "setProfileNone": MessageLookupByLibrary.simpleMessage("未选择配置"),
    "setProfileUpdated": m61,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("纯黑背景"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage("适合 OLED 屏幕"),
    "setRedirPort": MessageLookupByLibrary.simpleMessage("Redir 端口"),
    "setRemove": MessageLookupByLibrary.simpleMessage("移除"),
    "setReorder": MessageLookupByLibrary.simpleMessage("拖动排序"),
    "setRestoreAll": MessageLookupByLibrary.simpleMessage("全部"),
    "setRestoreAllDesc": MessageLookupByLibrary.simpleMessage(
      "配置和规则；设置将被备份中的设置替换",
    ),
    "setRestoreDone": MessageLookupByLibrary.simpleMessage("数据已恢复"),
    "setRestoreHint": MessageLookupByLibrary.simpleMessage(
      "“合并”会把备份中的配置、脚本和规则加入当前数据；“替换”会删除当前数据。恢复“全部”时，两种方式下设置都取自备份。",
    ),
    "setRestoreMerge": MessageLookupByLibrary.simpleMessage("合并"),
    "setRestoreProfiles": MessageLookupByLibrary.simpleMessage("仅配置"),
    "setRestoreProfilesDesc": MessageLookupByLibrary.simpleMessage("设置保持不变"),
    "setRestoreReplace": MessageLookupByLibrary.simpleMessage("替换"),
    "setRestoreWhatTitle": MessageLookupByLibrary.simpleMessage("恢复哪些内容"),
    "setRouteAddress": MessageLookupByLibrary.simpleMessage("路由地址"),
    "setRouteAddressAdd": MessageLookupByLibrary.simpleMessage("添加子网"),
    "setRouteAddressDesc": MessageLookupByLibrary.simpleMessage("哪些地址送入隧道"),
    "setRouteAddressField": MessageLookupByLibrary.simpleMessage("子网 (CIDR)"),
    "setRouteAddressHint": MessageLookupByLibrary.simpleMessage(
      "列表为空时全部流量进入隧道。",
    ),
    "setRouteAddressOff": MessageLookupByLibrary.simpleMessage(
      "选择“绕过私有网络”时不生效",
    ),
    "setRouteBypassHint": MessageLookupByLibrary.simpleMessage(
      "局域网（192.168.*、10.* 等）不经过隧道。",
    ),
    "setRouteBypassPrivate": MessageLookupByLibrary.simpleMessage("绕过私有网络"),
    "setRouteConfig": MessageLookupByLibrary.simpleMessage("来自配置"),
    "setRouteConfigHint": MessageLookupByLibrary.simpleMessage(
      "下方列表中的地址进入隧道；列表为空则全部流量。",
    ),
    "setRuleContentInvalid": MessageLookupByLibrary.simpleMessage("该值不适用于此类规则"),
    "setRuleDeleted": MessageLookupByLibrary.simpleMessage("规则已删除"),
    "setRules": MessageLookupByLibrary.simpleMessage("规则"),
    "setRulesCount": m62,
    "setRulesDeleteConfirm": m63,
    "setRulesDeleted": m64,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("无规则"),
    "setScriptDeleteConfirm": m65,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage("链接未返回内容"),
    "setScriptMissingTargets": m66,
    "setScriptName": MessageLookupByLibrary.simpleMessage("脚本名称"),
    "setScriptNameTaken": MessageLookupByLibrary.simpleMessage("已有同名脚本"),
    "setScriptNoProxies": MessageLookupByLibrary.simpleMessage(
      "脚本运行后配置中没有剩余服务器",
    ),
    "setScriptNoUrl": MessageLookupByLibrary.simpleMessage("该脚本没有链接"),
    "setScriptRefused": m67,
    "setScriptSync": MessageLookupByLibrary.simpleMessage("从链接更新"),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage("脚本没有变化"),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("脚本已更新"),
    "setScripts": MessageLookupByLibrary.simpleMessage("脚本"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("添加脚本"),
    "setScriptsCount": m68,
    "setScriptsEmpty": MessageLookupByLibrary.simpleMessage("没有脚本"),
    "setScriptsEmptyText": MessageLookupByLibrary.simpleMessage(
      "脚本会在每次加载时修改配置：添加规则、分组或节点。可来自文件或链接，在配置编辑器的“覆写”中启用。",
    ),
    "setScriptsHint": MessageLookupByLibrary.simpleMessage("在配置编辑器的“覆写”中启用。"),
    "setScriptsNone": MessageLookupByLibrary.simpleMessage("无脚本"),
    "setScriptsResetText": MessageLookupByLibrary.simpleMessage("所有脚本都将被删除。"),
    "setSectionAccent": MessageLookupByLibrary.simpleMessage("强调色"),
    "setSectionApp": MessageLookupByLibrary.simpleMessage("应用"),
    "setSectionAvailable": MessageLookupByLibrary.simpleMessage("可下载"),
    "setSectionBehavior": MessageLookupByLibrary.simpleMessage("行为"),
    "setSectionConnection": MessageLookupByLibrary.simpleMessage("连接"),
    "setSectionConnections": MessageLookupByLibrary.simpleMessage("连接"),
    "setSectionCoreTrouble": MessageLookupByLibrary.simpleMessage("内核无法启动时"),
    "setSectionData": MessageLookupByLibrary.simpleMessage("数据"),
    "setSectionDevTools": MessageLookupByLibrary.simpleMessage("测试"),
    "setSectionDnsMode": MessageLookupByLibrary.simpleMessage("模式"),
    "setSectionFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "setSectionFindProcess": MessageLookupByLibrary.simpleMessage("查找连接所属应用"),
    "setSectionGeoAuto": MessageLookupByLibrary.simpleMessage("自动更新"),
    "setSectionGeoBases": MessageLookupByLibrary.simpleMessage("数据库"),
    "setSectionHelp": MessageLookupByLibrary.simpleMessage("帮助"),
    "setSectionInstalled": MessageLookupByLibrary.simpleMessage("本机已安装"),
    "setSectionLinks": MessageLookupByLibrary.simpleMessage("链接"),
    "setSectionLogLevel": MessageLookupByLibrary.simpleMessage("记录多少"),
    "setSectionLogSinks": MessageLookupByLibrary.simpleMessage("记录到"),
    "setSectionMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "setSectionNameservers": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "setSectionNetCore": MessageLookupByLibrary.simpleMessage("网络与内核"),
    "setSectionPhone": MessageLookupByLibrary.simpleMessage("本机"),
    "setSectionPorts": MessageLookupByLibrary.simpleMessage("端口"),
    "setSectionProtocols": MessageLookupByLibrary.simpleMessage("协议"),
    "setSectionRestore": MessageLookupByLibrary.simpleMessage("恢复时"),
    "setSectionRouting": MessageLookupByLibrary.simpleMessage("路由"),
    "setSectionScreen": MessageLookupByLibrary.simpleMessage("屏幕"),
    "setSectionServers": MessageLookupByLibrary.simpleMessage("服务器"),
    "setSectionSnifferPolicy": MessageLookupByLibrary.simpleMessage("配置自带设置时"),
    "setSectionSnifferSkips": MessageLookupByLibrary.simpleMessage("例外"),
    "setSectionStack": MessageLookupByLibrary.simpleMessage("协议栈"),
    "setSectionSystemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "setSectionTheme": MessageLookupByLibrary.simpleMessage("主题"),
    "setSectionUpdates": MessageLookupByLibrary.simpleMessage("更新"),
    "setSectionUserAgent": MessageLookupByLibrary.simpleMessage(
      "订阅 User-Agent",
    ),
    "setSectionView": MessageLookupByLibrary.simpleMessage("外观"),
    "setSectionWebdav": MessageLookupByLibrary.simpleMessage("WebDAV"),
    "setSelectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "setShow": MessageLookupByLibrary.simpleMessage("显示"),
    "setSniffer": MessageLookupByLibrary.simpleMessage("网站识别"),
    "setSnifferDnsMapping": MessageLookupByLibrary.simpleMessage("DNS 比对"),
    "setSnifferDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "使用 DNS 应答中的域名",
    ),
    "setSnifferEnable": MessageLookupByLibrary.simpleMessage("根据流量识别网站"),
    "setSnifferEnableDesc": MessageLookupByLibrary.simpleMessage(
      "即使应用按 IP 连接，域名规则也能生效：Chrome 自带 DNS、QUIC、HTTP/3",
    ),
    "setSnifferFromFlint": m69,
    "setSnifferFromProfile": m70,
    "setSnifferKeep": MessageLookupByLibrary.simpleMessage("保留配置的"),
    "setSnifferMore": MessageLookupByLibrary.simpleMessage("细节"),
    "setSnifferMoreDnsMapping": MessageLookupByLibrary.simpleMessage("DNS 比对"),
    "setSnifferMoreNoSkips": MessageLookupByLibrary.simpleMessage("无例外"),
    "setSnifferMoreOverride": MessageLookupByLibrary.simpleMessage("替换地址"),
    "setSnifferMorePureIp": MessageLookupByLibrary.simpleMessage("纯 IP"),
    "setSnifferMoreSkips": m71,
    "setSnifferNone": m72,
    "setSnifferOverProfile": m73,
    "setSnifferOverrideDest": MessageLookupByLibrary.simpleMessage("改写地址"),
    "setSnifferOverrideDestDesc": MessageLookupByLibrary.simpleMessage(
      "连接改为发往识别出的域名而非 IP",
    ),
    "setSnifferOverrideDestTitle": MessageLookupByLibrary.simpleMessage("替换地址"),
    "setSnifferPolicyHint": MessageLookupByLibrary.simpleMessage(
      "在你选择替换之前，Flint 不会改动 YAML 中的设置。",
    ),
    "setSnifferPorts": m74,
    "setSnifferPortsEdit": m75,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "请使用 1–65535 的端口或 8080-8880 这样的范围",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage("端口和范围"),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "用逗号分隔，例如 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m76,
    "setSnifferProfileOff": m77,
    "setSnifferPureIp": MessageLookupByLibrary.simpleMessage("纯 IP 时也识别"),
    "setSnifferPureIpDesc": MessageLookupByLibrary.simpleMessage(
      "即使应用没有发起 DNS 查询",
    ),
    "setSnifferReplace": MessageLookupByLibrary.simpleMessage("替换为此设置"),
    "setSnifferResetText": MessageLookupByLibrary.simpleMessage(
      "网站识别将恢复默认值：开启，配置保留自己的设置。",
    ),
    "setSnifferScriptNote": MessageLookupByLibrary.simpleMessage(
      "配置的覆写脚本可能会改变这一点。",
    ),
    "setSnifferSkipDomain": MessageLookupByLibrary.simpleMessage("不识别的域名"),
    "setSnifferSkipDomainAdd": MessageLookupByLibrary.simpleMessage("添加域名"),
    "setSnifferSkipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "这些域名不替换地址",
    ),
    "setSnifferSkipDst": MessageLookupByLibrary.simpleMessage("不识别的地址"),
    "setSnifferSkipDstAdd": MessageLookupByLibrary.simpleMessage("添加子网"),
    "setSnifferSkipDstDesc": MessageLookupByLibrary.simpleMessage(
      "网站识别不处理的 IP 和子网",
    ),
    "setSocksPort": MessageLookupByLibrary.simpleMessage("SOCKS 端口"),
    "setSourceCode": MessageLookupByLibrary.simpleMessage("源代码"),
    "setStackGvisor": MessageLookupByLibrary.simpleMessage(
      "gvisor — 自带网络栈：兼容性更好，但更慢。",
    ),
    "setStackMixed": MessageLookupByLibrary.simpleMessage(
      "mixed — TCP 走 system，UDP 走 gvisor。",
    ),
    "setStackSystem": MessageLookupByLibrary.simpleMessage(
      "system — 系统网络栈：更快，但在部分固件上会出问题。",
    ),
    "setSystemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "setSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "向应用提供端口地址，与 VPN 一起工作",
    ),
    "setTcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 并发"),
    "setTcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("使用最快的服务器地址"),
    "setTestUrl": MessageLookupByLibrary.simpleMessage("延迟测试地址"),
    "setTextScale": MessageLookupByLibrary.simpleMessage("自定义字号"),
    "setTextScaleSystem": MessageLookupByLibrary.simpleMessage("当前跟随系统"),
    "setTextScaleValue": m78,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("深色"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("浅色"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("跟随系统"),
    "setTile": MessageLookupByLibrary.simpleMessage("快捷设置图块"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage("点按图块后将再次收起通知栏。"),
    "setTitle": MessageLookupByLibrary.simpleMessage("设置"),
    "setTproxyPort": MessageLookupByLibrary.simpleMessage("TProxy 端口"),
    "setTransfer": MessageLookupByLibrary.simpleMessage("从另一个 Flint 版本迁移"),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("迁移"),
    "setTransferDesc": m79,
    "setTunnel": MessageLookupByLibrary.simpleMessage("隧道"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6、DNS 劫持、绕过 VPN、协议栈、MTU 和路由将恢复默认值。",
    ),
    "setTunnelSummary": m80,
    "setUaCustomHint": m81,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage("自定义 User-Agent"),
    "setUaEdit": MessageLookupByLibrary.simpleMessage("编辑自定义 User-Agent"),
    "setUaHint": m82,
    "setUaStandard": MessageLookupByLibrary.simpleMessage("默认"),
    "setUpdatesNeverChecked": MessageLookupByLibrary.simpleMessage("尚未检查"),
    "setWebdavAddress": MessageLookupByLibrary.simpleMessage("地址"),
    "setWebdavAddressHelp": MessageLookupByLibrary.simpleMessage(
      "例如 https://dav.example.com/remote.php/dav",
    ),
    "setWebdavBackup": MessageLookupByLibrary.simpleMessage("备份到 WebDAV"),
    "setWebdavBind": MessageLookupByLibrary.simpleMessage("绑定"),
    "setWebdavChecking": MessageLookupByLibrary.simpleMessage("正在检查连接…"),
    "setWebdavEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "setWebdavFile": MessageLookupByLibrary.simpleMessage("文件名"),
    "setWebdavHint": MessageLookupByLibrary.simpleMessage(
      "备份保存在你的 WebDAV 服务器上：地址、用户名、密码",
    ),
    "setWebdavLastBackup": m83,
    "setWebdavNotBound": MessageLookupByLibrary.simpleMessage("未绑定"),
    "setWebdavOffline": MessageLookupByLibrary.simpleMessage("无法连接"),
    "setWebdavOnline": MessageLookupByLibrary.simpleMessage("已连接"),
    "setWebdavPassword": MessageLookupByLibrary.simpleMessage("密码"),
    "setWebdavRestore": MessageLookupByLibrary.simpleMessage("从 WebDAV 恢复"),
    "setWebdavTitle": MessageLookupByLibrary.simpleMessage("WebDAV 服务器"),
    "setWebdavUnbind": MessageLookupByLibrary.simpleMessage("解除绑定"),
    "setWebdavUnbindConfirm": MessageLookupByLibrary.simpleMessage(
      "解除 WebDAV 绑定？",
    ),
    "setWebdavUnbindText": MessageLookupByLibrary.simpleMessage("服务器上的备份会保留。"),
    "setWebdavUser": MessageLookupByLibrary.simpleMessage("用户名"),
    "setWorkMode": MessageLookupByLibrary.simpleMessage("工作模式"),
    "setWorkModePort": MessageLookupByLibrary.simpleMessage("仅端口"),
    "setWorkModePortHint": m84,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("仅端口"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "模式、端口、局域网访问和系统代理将恢复默认值。",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage("VPN — 整部手机"),
    "setWorkModeVpnHint": m85,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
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
    "stop": MessageLookupByLibrary.simpleMessage("暂停"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "subDaysLeft": m86,
    "subExpired": MessageLookupByLibrary.simpleMessage("已过期"),
    "subHoursLeft": m87,
    "subRemaining": m88,
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("设置系统代理"),
    "tab": MessageLookupByLibrary.simpleMessage("标签页"),
    "tabHome": MessageLookupByLibrary.simpleMessage("主页"),
    "tabServers": MessageLookupByLibrary.simpleMessage("服务器"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("设置"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测速链接"),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "tight": MessageLookupByLibrary.simpleMessage("紧凑"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tools": MessageLookupByLibrary.simpleMessage("工具"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "traffic": MessageLookupByLibrary.simpleMessage("流量"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "transferConfirm": m89,
    "transferFrom": m90,
    "transferSuccess": MessageLookupByLibrary.simpleMessage("数据已迁移"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("未知网络错误"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "upToDate": MessageLookupByLibrary.simpleMessage("已是最新版本"),
    "updateAvailable": m91,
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
    "updateToVersion": m92,
    "updates": MessageLookupByLibrary.simpleMessage("更新"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过URL获取配置文件"),
    "urlTip": m93,
    "useHosts": MessageLookupByLibrary.simpleMessage("使用Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系统Hosts"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("自定义"),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "仅限单行可打印 ASCII 字符",
    ),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "通过VpnService自动路由系统所有流量",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "正在重新连接以应用更改。当前连接会短暂中断。",
    ),
    "yearsAgo": m94,
    "zh_CN": MessageLookupByLibrary.simpleMessage("中文简体"),
  };
}
