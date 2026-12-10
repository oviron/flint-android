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

  static String m3(count) => "${Intl.plural(count, other: '${count} 个活动')}";

  static String m4(rule, profile) => "将规则「${rule}」添加到 ${profile} 并立即应用。可以撤销。";

  static String m5(rule, profile) =>
      "将规则「${rule}」添加到 ${profile} 的覆写中，订阅更新后仍保留，并立即应用。可以撤销。";

  static String m6(rule, profile) =>
      "将规则「${rule}」添加到 ${profile} 的文件并立即应用。该配置由脚本构建，因此规则仅在下次订阅更新前有效。可以撤销。";

  static String m7(rcode) => "无地址 (${rcode})";

  static String m8(hours, minutes) => "${hours} 小时 ${minutes} 分钟";

  static String m9(minutes, seconds) => "${minutes} 分 ${seconds} 秒";

  static String m10(seconds) => "${seconds} 秒";

  static String m11(count) => "历史中 ${count} 个";

  static String m12(level) => "级别：${level}";

  static String m13(memory, ip) => "内存 ${memory} · 本地 IP ${ip}";

  static String m14(rule) => "已添加规则：${rule}";

  static String m15(rule) => "已添加规则，至下次订阅更新前有效：${rule}";

  static String m16(error) => "核心未接受该规则：${error}";

  static String m17(address) => "${address} 的规则";

  static String m18(rule) => "规则已保存，但「${rule}」在前，可能会先匹配此地址。";

  static String m19(rule) => "不会生效：「${rule}」会先匹配。请在配置或覆写中修改或删除该规则。";

  static String m20(order) => "排序：${order}";

  static String m21(date) => "${date} 开始";

  static String m22(time) => "今天 ${time} 开始";

  static String m23(error) => "无法撤销：${error}";

  static String m24(app, route) => "${app} → ${route}";

  static String m25(count, group) => "${count} 个应用现在经「${group}」：订阅中已没有对应的场景或分组";

  static String m26(mode, count) => "${mode} · 已改 ${count} 个";

  static String m27(name) => "「${name}」及其规则将被删除。";

  static String m28(count) => "每 ${count} 分钟";

  static String m29(time) => "${time}修改";

  static String m30(count) => "${count} 个分组";

  static String m31(word) => "任何包含「${word}」的地址";

  static String m32(names) => "包括子域名：${names}";

  static String m33(names) => "用于 ${names}";

  static String m34(count) => "${count} 个列表";

  static String m35(error) => "无法读取配置：${error}";

  static String m36(mode) => "模式：${mode}";

  static String m37(names, count) => "${names} 等另外 ${count} 个";

  static String m38(first, second) => "${first} 和 ${second}";

  static String m39(count) => "${count} 个节点";

  static String m40(reason) => "未更新：${reason}";

  static String m41(reason, time) => "未更新：${reason} · 上次成功 ${time}";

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

  static String m52(section) => "此配置的“${section}”部分使用了 YAML 锚点，请在 YAML 编辑器中修改";

  static String m53(section) => "无法写入“${section}”部分，请在 YAML 编辑器中修改";

  static String m54(target) => "有备用 MATCH：${target}";

  static String m55(target) => "备用 MATCH：${target}。用于主目标无法承载的 UDP，可在 YAML 中修改。";

  static String m56(count) => "${count} 个订阅";

  static String m57(error) => "更新失败：${error}";

  static String m58(time) => "${time}更新";

  static String m59(names) => "${names} 使用";

  static String m60(names) => "使用者：${names}";

  static String m61(type) => "不符合「${type}」";

  static String m62(key, name) => "“${name}”的 ${key}：正则表达式有误";

  static String m63(name, section) => "列表“${name}”的类型不适用于 ${section} 设置";

  static String m64(key, name, reason) => "节点“${name}”的 ${key}：${reason}";

  static String m65(line) => "规则“${line}”缺少目标";

  static String m66(group) => "无法删除：分组 ${group} 将变为空，而规则引用了它";

  static String m67(node) => "无法删除：节点 ${node} 通过该组连接";

  static String m68(number) => "无法删除：规则 ${number} 引用了该组";

  static String m69(scenario) => "无法删除：场景 ${scenario} 引用了该组";

  static String m70(section) => "无法删除：配置的 ${section} 设置引用了它";

  static String m71(name, node) => "无法删除：节点 ${node} 通过 ${name} 连接";

  static String m72(name) => "无法删除：${name} 被“其余全部”使用";

  static String m73(name, number) => "无法删除：${name} 被规则 ${number} 使用";

  static String m74(name, scenario) => "无法删除：${name} 被场景 ${scenario} 使用";

  static String m75(group) => "无法删除：覆写中的“经由 VPN”规则通过分组 ${group}";

  static String m76(seconds) => "每 ${seconds} 秒检查一次";

  static String m77(profile) => "${profile} · 生成的配置";

  static String m78(error) => "核心未接受：${error}";

  static String m79(names) => "循环引用：${names}";

  static String m80(next) => "这是当前使用的配置：${next} 将成为当前配置。此操作无法撤销。";

  static String m81(name) => "删除 ${name}？";

  static String m82(profile) => "删除 ${profile}？";

  static String m83(count) => "删除 (${count})";

  static String m84(name) => "已删除：${name}";

  static String m85(name) => "场景 ${name}";

  static String m86(name) => "复制 ${name}";

  static String m87(name) => "已添加副本：${name}";

  static String m88(count) => "${count} 个条目";

  static String m89(profile) => "将 ${profile} 保存到文件";

  static String m90(profile) => "${profile} · 用于此配置";

  static String m91(name) => "来自订阅 ${name}";

  static String m92(count) => "${count} 个分组";

  static String m93(name, groups) => "「${name}」属于分组：${groups}。删除它并从这些分组中移除吗？";

  static String m94(profile) => "分组 · ${profile}";

  static String m95(field) => "隐藏 ${field}";

  static String m96(section) => "此类型不适用：配置的 ${section} 设置使用了该列表";

  static String m97(number) => "无法重命名：规则 ${number} 以只能在 YAML 中修改的方式引用了该列表";

  static String m98(scenario) => "无法重命名：场景 ${scenario} 以只能在 YAML 中修改的方式引用了该列表";

  static String m99(profile) => "${profile} · 规则";

  static String m100(number) => "无法删除：规则 ${number} 使用了该列表";

  static String m101(scenario) => "无法删除：场景 ${scenario} 使用了该列表";

  static String m102(name) => "配置中没有名为“${name}”的项";

  static String m103(mode) => "模式 ${mode}";

  static String m104(name) => "更多：${name}";

  static String m105(profile) => "添加到 ${profile}";

  static String m106(count) => "${count} 个节点";

  static String m107(profile) => "节点 · ${profile}";

  static String m108(count) => "已添加 ${count} 个节点";

  static String m109(mode) => "更新后仍保留的自定义规则 · ${mode}";

  static String m110(path) => "路径 ${path}";

  static String m111(mask) => "密钥和 short-id：${mask}";

  static String m112(name) => "从分组中移除 ${name}";

  static String m113(count) => "已删除 ${count} 条规则";

  static String m114(field) => "显示 ${field}";

  static String m115(ago) => "更新于 ${ago}";

  static String m116(number) => "规则 ${number}";

  static String m117(dest) => "规则 → ${dest}";

  static String m118(name, dest) => "场景 ${name} → ${dest}";

  static String m119(text, count) => "${text} 等另外 ${count} 处";

  static String m120(profile) => "${profile} · 编辑";

  static String m121(line) => "第 ${line} 行的标签后没有值，请用引号写上值";

  static String m122(line) => "第 ${line} 行的值以“!”开头，请用引号括起来";

  static String m123(line, column) => "YAML 错误：第 ${line} 行，第 ${column} 列";

  static String m124(size) => "文件过大，无法打开（超过 ${size}）";

  static String m125(upstream) =>
      "基于 ${upstream} (GPL-3.0)，自 2026 年起独立修改 · 无担保";

  static String m126(names) =>
      "设备上没有 ${names} 数据库，且无法下载。请连接网络，或在 设置 → 地理数据库 中从文件导入";

  static String m127(message) => "无法读取地理数据库（${message}）。请在 设置 → 地理数据库 中更新";

  static String m128(name) => "打开分组 ${name}";

  static String m129(name) => "服务器 ${name} 没有响应。";

  static String m130(version) => "当前内核 ${version}（已下载）。";

  static String m131(next) => "这是当前配置。${next} 将成为当前配置。";

  static String m132(name) => "删除 ${name}？";

  static String m133(name) => "隧道已开启，但 ${name} 没有响应。配置已保存，可以稍后重试。";

  static String m134(name) => "代理端口在运行，但 ${name} 没有响应。配置已保存，可以稍后重试。";

  static String m135(name) => "内核能连到 ${name}，但手机的流量没有通过隧道。";

  static String m136(name) => "首次连接到 ${name}";

  static String m137(name) => "分组 ${name}";

  static String m138(count) => "${count} 个分组";

  static String m139(name) => "Wi‑Fi ${name}";

  static String m140(count) => "${count} 个节点";

  static String m141(port) => "端口 ${port} 已被其他程序占用";

  static String m142(port) => "端口 ${port} 正在运行";

  static String m143(name) => "${name} 的操作";

  static String m144(reason, kept) => "内核未接受该配置：${reason} · 仍使用 ${kept}";

  static String m145(used, total) => "${used} / ${total}";

  static String m146(date) => "有效期至 ${date}";

  static String m147(time) => "隧道已开启 · ${time}";

  static String m148(reason) => "未更新：${reason}";

  static String m149(when) => "更新于 ${when}";

  static String m150(when) => "更新于 ${when}";

  static String m151(count) => "${count} 小时前";

  static String m152(ip) => "检测时会通过 HTTPS 将 ${ip} 发送给下方各服务，以查询其归属、风险和网络类型。";

  static String m153(version) => "所选 ${version} 加载失败";

  static String m154(version) => "所选 ${version} 未能加载";

  static String m155(reason) => "此链接未导入：${reason}";

  static String m156(count) => "${count} 分钟前";

  static String m157(count) => "${count} 个月前";

  static String m158(label) => "暂无${label}";

  static String m159(name) => "当前经由 ${name}";

  static String m160(name) => "已固定 ${name}";

  static String m161(count) => "另有 ${count} 个";

  static String m162(list, error) =>
      "列表「${list}」下载失败（${error}）：下载成功前，该规则使用内置数据库";

  static String m163(list) => "目录中没有列表「${list}」：该规则使用内置数据库";

  static String m164(code) => "服务器返回 HTTP ${code}";

  static String m165(reasons) => "已跳过部分服务器：\n${reasons}";

  static String m166(name) => "颜色：${name}";

  static String m167(version) => "版本 ${version}";

  static String m168(mode, count) => "${mode} · 已改 ${count} 个";

  static String m169(host) => "WebDAV：${host}";

  static String m170(version) => "${version} · 运行中";

  static String m171(count) => "${Intl.plural(count, other: '全部 ${count} 项')}";

  static String m172(count, total) => "DNS · 已选 ${count}/${total}";

  static String m173(count, total) => "${count}/${total}";

  static String m174(mode) => "内核不支持“${mode}”模式，当前以 fakeIp 运行。请选择一种模式。";

  static String m175(mode) => "自定义 · ${mode}";

  static String m176(name) => "从文件导入 ${name}";

  static String m177(names) => "此 GeoSite 文件缺少配置使用的类别：${names}";

  static String m178(name, reason) => "导入的 ${name} 无法使用（${reason}），已恢复之前的版本";

  static String m179(name) => "此文件不是 ${name} 数据库";

  static String m180(name) => "已导入 ${name}";

  static String m181(source) => "来源：${source}。点按数据库可更改地址。";

  static String m182(names) =>
      "没有分组的配置无法「走 VPN」：${names}。适用于所有配置的规则请选择「绕过 VPN」或「拦截」。";

  static String m183(count) => "${Intl.plural(count, other: '${count} 个地址')}";

  static String m184(address) => "其他设备可以连接到 ${address}";

  static String m185(level) => "${level}，但不超过上方所选";

  static String m186(level) => "内核：${level}";

  static String m187(mtu) => "自定义 · ${mtu}";

  static String m188(min, max) => "${min} 到 ${max}";

  static String m189(condition) => "非 ${condition}";

  static String m190(network) => "当前：${network}";

  static String m191(action) => "无匹配：${action}";

  static String m192(number, action) => "规则 ${number}：${action}";

  static String m193(name) => "配置 ${name}";

  static String m194(number) => "编辑规则 ${number}";

  static String m195(number) => "规则 ${number}";

  static String m196(state) => "开 · 当前：${state}";

  static String m197(network) => "当前网络：${network}";

  static String m198(number) => "与规则 ${number} 同等精确：它在上方，先被检查";

  static String m199(number) => "与规则 ${number} 同等精确：此规则在上方，先被检查";

  static String m200(ssid) => "Wi-Fi ${ssid}";

  static String m201(port) =>
      "Flint 会自行设置密码，防止其他应用擅自使用该端口。请在设置为使用 127.0.0.1:${port} 的应用中填写这些信息。";

  static String m202(count) => "已选：${count}";

  static String m203(time) => "${time}更新";

  static String m204(count) => "${Intl.plural(count, other: '${count} 条规则')}";

  static String m205(count) =>
      "${Intl.plural(count, other: '删除 ${count} 条规则？')}";

  static String m206(count) =>
      "${Intl.plural(count, other: '已删除 ${count} 条规则')}";

  static String m207(name) => "删除脚本“${name}”？";

  static String m208(names) => "配置中缺少规则引用的分组或节点：${names}";

  static String m209(error) => "新版脚本未通过检查，继续使用旧版：${error}";

  static String m210(count) => "${Intl.plural(count, other: '${count} 个脚本')}";

  static String m211(profile) => "${profile} 的 YAML 未设置网站识别，正在使用 Flint 的设置";

  static String m212(profile) => "${profile} 的 YAML 设置了自己的网站识别，正在使用它";

  static String m213(count) => "例外：${count}";

  static String m214(profile) => "网站识别已关闭：${profile} 的 YAML 中也没有";

  static String m215(profile) => "${profile} 的 YAML 设置了自己的网站识别，Flint 正在替换它";

  static String m216(ports) => "端口 ${ports}";

  static String m217(protocol) => "${protocol}：编辑端口";

  static String m218(protocol) => "${protocol} 端口";

  static String m219(profile) => "${profile} 的 YAML 关闭了网站识别，Flint 不会开启它";

  static String m220(percent) => "当前 ${percent}%";

  static String m221(app) => "来自本机上的 ${app}";

  static String m222(stack, mtu) => "协议栈 ${stack} · MTU ${mtu}";

  static String m223(value) => "自定义：${value}";

  static String m224(verge, cfw) =>
      "在更新订阅和提供者时发送。Verge 为 ${verge}，CFW 为 ${cfw}。";

  static String m225(time) => "上次备份：${time}";

  static String m226(port) => "只有设置为使用 127.0.0.1:${port} 的应用经过 Flint，其他流量直连。";

  static String m227(port) =>
      "手机的所有流量都经过 Flint。在“仅端口”模式下，只有设置为使用 127.0.0.1:${port} 的应用经过 Flint。";

  static String m228(size) => "${size}/秒";

  static String m229(mode) => "路由模式：${mode}";

  static String m230(count) => "${Intl.plural(count, other: '${count} 个节点')}";

  static String m231(name) => "固定 ${name}";

  static String m232(pin) => "已固定 ${pin}";

  static String m233(pin, now) => "已固定 ${pin} · 当前经由 ${now}";

  static String m234(name) => "${name} 已更新";

  static String m235(name) => "${name} 已从文件加载";

  static String m236(count, n) => "${Intl.plural(count, other: '${n} 个节点')}";

  static String m237(used, total, left) =>
      "已用 ${used} / 共 ${total} · 剩余 ${left}";

  static String m238(count, n) => "${Intl.plural(count, other: '${n} 个条目')}";

  static String m239(ago) => "${ago}更新";

  static String m240(held, total) =>
      "内核只接受了 ${total} 条中的 ${held} 条，因此未加载文件并已恢复原文件";

  static String m241(count) =>
      "${Intl.plural(count, other: '位于 ${count} 个分组')}";

  static String m242(order) => "排序：${order}";

  static String m243(name) => "取消固定 ${name}";

  static String m244(count) => "${Intl.plural(count, other: '剩余${count}天')}";

  static String m245(count) => "${Intl.plural(count, other: '剩余${count}小时')}";

  static String m246(app) => "用 ${app} 的数据替换此处的全部数据？Android 权限按应用授予，之后会重新询问。";

  static String m247(app) => "从 ${app} 迁移";

  static String m248(error) => "隧道未能启动：${error}";

  static String m249(version) => "Flint ${version} 可用";

  static String m250(need, have) =>
      "此版本需要 Android ${need}，而你的设备是 Android ${have}。Flint 会继续在当前版本上运行。";

  static String m251(version) => "更新到 ${version}";

  static String m252(count) => "${count} 年前";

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
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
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
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "若要在应用处于后台时自动切换，请始终允许访问位置信息。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "该备份来自更新版本的应用，请先更新本应用",
    ),
    "backupUnsupported": MessageLookupByLibrary.simpleMessage(
      "该备份来自 FlClash 或 Flint 无法恢复的其他应用",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage("正在检查更新…"),
    "codeFindCase": MessageLookupByLibrary.simpleMessage("区分大小写"),
    "codeFindNext": MessageLookupByLibrary.simpleMessage("下一个匹配"),
    "codeFindPrevious": MessageLookupByLibrary.simpleMessage("上一个匹配"),
    "codeFindRegex": MessageLookupByLibrary.simpleMessage("正则表达式"),
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage("确定要强制崩溃核心？"),
    "connected": MessageLookupByLibrary.simpleMessage("已连接"),
    "connecting": MessageLookupByLibrary.simpleMessage("连接中..."),
    "connection": MessageLookupByLibrary.simpleMessage("连接"),
    "connections": MessageLookupByLibrary.simpleMessage("连接"),
    "connectivity": MessageLookupByLibrary.simpleMessage("连通性："),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("内容主题"),
    "copy": MessageLookupByLibrary.simpleMessage("复制"),
    "copyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("复制成功"),
    "core": MessageLookupByLibrary.simpleMessage("内核"),
    "coreServiceDisconnected": MessageLookupByLibrary.simpleMessage("内核进程已停止"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心状态"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("仪表盘"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "基于 mihomo 的 Android 代理客户端。开源、无广告、无遥测。",
    ),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "diagActiveCount": m3,
    "diagAddRuleHint": m4,
    "diagAddRuleHintOverride": m5,
    "diagAddRuleHintUntilUpdate": m6,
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
      "系统把隧道流量计入发起它的应用，而 Flint 在屏幕熄灭 20 秒后释放唤醒锁。这里的数字来自系统自身的计数器。",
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
    "diagCoreOwnConnection": MessageLookupByLibrary.simpleMessage(
      "这是内核自身的连接（DNS、列表、订阅）：为其地址添加规则只会切断内核。",
    ),
    "diagDnsClear": MessageLookupByLibrary.simpleMessage("清除 DNS 日志"),
    "diagDnsEmptyText": MessageLookupByLibrary.simpleMessage(
      "核心开始解析域名后，查询会显示在这里。",
    ),
    "diagDnsEmptyTitle": MessageLookupByLibrary.simpleMessage("没有 DNS 查询"),
    "diagDnsFail": MessageLookupByLibrary.simpleMessage("无响应"),
    "diagDnsMode": MessageLookupByLibrary.simpleMessage("DNS 模式"),
    "diagDnsNoAddress": m7,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("有响应"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m8,
    "diagDurationMinutes": m9,
    "diagDurationSeconds": m10,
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
    "diagHistoryCount": m11,
    "diagHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "核心运行期间处理的连接会显示在这里。",
    ),
    "diagHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage("历史为空"),
    "diagInternet": MessageLookupByLibrary.simpleMessage("通过 VPN 的互联网"),
    "diagInternetDirect": MessageLookupByLibrary.simpleMessage("不经代理的互联网"),
    "diagInternetUnknown": MessageLookupByLibrary.simpleMessage("互联网（路由未知）"),
    "diagIpQuality": MessageLookupByLibrary.simpleMessage("IP 质量"),
    "diagIpQualityOpen": MessageLookupByLibrary.simpleMessage("打开"),
    "diagLogLevel": m12,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("暂无日志"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("开启"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "开启后可查看核心的运行情况。详细级别和写入文件在“日志记录”中设置。",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage("日志记录已关闭"),
    "diagMemoryAndIp": m13,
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
    "diagRuleAdded": m14,
    "diagRuleAddedUntilUpdate": m15,
    "diagRuleFailed": m16,
    "diagRuleFor": m17,
    "diagRuleMaybe": m18,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "规则未进入核心配置：配置的覆写脚本将其移除了。",
    ),
    "diagRuleShadowed": m19,
    "diagSearchConnections": MessageLookupByLibrary.simpleMessage("地址或应用"),
    "diagSearchDns": MessageLookupByLibrary.simpleMessage("域名"),
    "diagSearchLogs": MessageLookupByLibrary.simpleMessage("日志中的文本"),
    "diagServerAddress": MessageLookupByLibrary.simpleMessage(
      "这是 VPN 服务器的地址：这样的规则会切断连接。",
    ),
    "diagSortSpeed": MessageLookupByLibrary.simpleMessage("按速度"),
    "diagSortTime": MessageLookupByLibrary.simpleMessage("按时间"),
    "diagSortTooltip": m20,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("按流量"),
    "diagStartedOn": m21,
    "diagStartedToday": m22,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("此地址"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("回到最新记录"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("流量"),
    "diagUndoFailed": m23,
    "diagVpnOff": MessageLookupByLibrary.simpleMessage("VPN 已关闭"),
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
    "edAAppRouted": m24,
    "edAAppliesAtOnce": MessageLookupByLibrary.simpleMessage("立即生效，可在下方提示中撤销。"),
    "edAApps": MessageLookupByLibrary.simpleMessage("应用"),
    "edAAppsHiddenText": MessageLookupByLibrary.simpleMessage(
      "手机向 Flint 隐藏了部分应用。允许读取已安装应用列表即可全部显示。",
    ),
    "edAAppsHiddenTitle": MessageLookupByLibrary.simpleMessage("部分应用被隐藏"),
    "edAAppsMenu": MessageLookupByLibrary.simpleMessage("更多：系统应用、重置"),
    "edAAppsRerouted": m25,
    "edAAppsSummary": m26,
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
    "edADeleteScenarioText": m27,
    "edADiscardText": MessageLookupByLibrary.simpleMessage("规则未填完，无法保存。"),
    "edADiscardTitle": MessageLookupByLibrary.simpleMessage("不保存就离开？"),
    "edADropConditions": MessageLookupByLibrary.simpleMessage("去掉端口和网络"),
    "edAEditorSubtitleFile": MessageLookupByLibrary.simpleMessage("配置 · 本地文件"),
    "edAEditorSubtitleUrl": MessageLookupByLibrary.simpleMessage("配置 · 订阅链接"),
    "edAEvery6Hours": MessageLookupByLibrary.simpleMessage("每 6 小时"),
    "edAEveryDay": MessageLookupByLibrary.simpleMessage("每天一次"),
    "edAEveryHour": MessageLookupByLibrary.simpleMessage("每小时"),
    "edAEveryMinutes": m28,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("每周一次"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage("其他所有"),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage("继续按主规则"),
    "edAFile": MessageLookupByLibrary.simpleMessage("文件"),
    "edAFileChanged": m29,
    "edAFix": MessageLookupByLibrary.simpleMessage("修正"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage("地理数据库中没有规则里的分类或国家"),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("知道了"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("分组"),
    "edAGroupsCount": m30,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("仅此域名"),
    "edAHelpKeyword": m31,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("包括子域名"),
    "edAHelpSuffixKnown": m32,
    "edAIfNothingMatched": MessageLookupByLibrary.simpleMessage("如果都不匹配"),
    "edAKeepFileText": MessageLookupByLibrary.simpleMessage("否则下次订阅更新会替换此文件。"),
    "edAKeepFileTitle": MessageLookupByLibrary.simpleMessage("关闭自动更新？"),
    "edAListDomains": MessageLookupByLibrary.simpleMessage("域名"),
    "edAListInRules": MessageLookupByLibrary.simpleMessage("规则"),
    "edAListIps": MessageLookupByLibrary.simpleMessage("IP"),
    "edAListMixed": MessageLookupByLibrary.simpleMessage("混合"),
    "edAListOwnLink": MessageLookupByLibrary.simpleMessage("自定义链接"),
    "edAListPasted": MessageLookupByLibrary.simpleMessage("粘贴"),
    "edAListUsedIn": m33,
    "edAListsCount": m34,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "列表是来自链接的一组域名或 IP。规则中通过「按列表」使用。",
    ),
    "edALoadFailed": m35,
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
    "edAModeSwitched": m36,
    "edAMore": MessageLookupByLibrary.simpleMessage("更多"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("更精确"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage("端口、网络、比较方式"),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage("覆写、YAML、导出"),
    "edANamesMore": m37,
    "edANamesTwo": m38,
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
    "edANodesCount": m39,
    "edANotFound": MessageLookupByLibrary.simpleMessage("该配置已不存在"),
    "edANotUpdated": m40,
    "edANotUpdatedLast": m41,
    "edANotUsed": MessageLookupByLibrary.simpleMessage("未使用"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage("未找到"),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("全部条件"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("都不满足"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("任一条件"),
    "edAOpenYaml": MessageLookupByLibrary.simpleMessage("打开 YAML"),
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
    "edAScenarioAnchors": MessageLookupByLibrary.simpleMessage(
      "此配置的场景使用了 YAML 锚点，请在 YAML 编辑器中修改",
    ),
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
    "edASectionAnchors": m52,
    "edASectionNotWritten": m53,
    "edASegLists": MessageLookupByLibrary.simpleMessage("列表"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("场景"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("显示系统应用"),
    "edASpareMatch": m54,
    "edASpareMatchHint": m55,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("地址"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("按列表"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("订阅"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage("订阅链接"),
    "edASubscriptionsCount": m56,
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
    "edATypeIp6": MessageLookupByLibrary.simpleMessage("IPv6 段"),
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
    "edAUpdateFailed": m57,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("立即更新"),
    "edAUpdatedAgo": m58,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("这不是链接"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "更新时，订阅中的节点、分组、规则、场景和列表会连同您的修改一起被替换，应用路由会保留。需要保留的规则请添加到「更多 → 覆写」。",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage("订阅会替换部分修改"),
    "edAUsedBy": m59,
    "edAUsedByTitle": m60,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage("不像地址、IP、国家或应用"),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage("地址、IP、国家或应用"),
    "edAValueNotType": m61,
    "edAWhat": MessageLookupByLibrary.simpleMessage("匹配"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(" · 按输入识别，可更改"),
    "edAWhere": MessageLookupByLibrary.simpleMessage("去向"),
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
    "edBBadFilter": m62,
    "edBBadListKind": m63,
    "edBBadNode": m64,
    "edBBadRule": m65,
    "edBBlockedCascade": m66,
    "edBBlockedGroupChain": m67,
    "edBBlockedGroupFallback": MessageLookupByLibrary.simpleMessage(
      "无法删除：“其余全部”引用了该组",
    ),
    "edBBlockedGroupRule": m68,
    "edBBlockedGroupScenario": m69,
    "edBBlockedLast": MessageLookupByLibrary.simpleMessage("无法删除：配置将没有节点或分组"),
    "edBBlockedSection": m70,
    "edBBlockedServerChain": m71,
    "edBBlockedServerFallback": m72,
    "edBBlockedServerRule": m73,
    "edBBlockedServerScenario": m74,
    "edBBlockedVpnRules": m75,
    "edBCheckDefault": MessageLookupByLibrary.simpleMessage("默认检查间隔"),
    "edBCheckEvery": m76,
    "edBCommaList": MessageLookupByLibrary.simpleMessage("用逗号分隔多个值"),
    "edBCompiledSubtitle": m77,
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
    "edBCoreRefused": m78,
    "edBCreateGroup": MessageLookupByLibrary.simpleMessage("创建分组"),
    "edBCycle": m79,
    "edBDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "edBDeleteActiveProfileText": m80,
    "edBDeleteConfirm": m81,
    "edBDeleteLastProfileText": MessageLookupByLibrary.simpleMessage(
      "这是唯一的配置：VPN 将关闭。此操作无法撤销。",
    ),
    "edBDeleteProfile": MessageLookupByLibrary.simpleMessage("删除配置"),
    "edBDeleteProfileSubtitle": MessageLookupByLibrary.simpleMessage("会先确认"),
    "edBDeleteProfileText": MessageLookupByLibrary.simpleMessage(
      "配置及其设置将被删除，且无法撤销。",
    ),
    "edBDeleteProfileTitle": m82,
    "edBDeleteSelected": m83,
    "edBDeleted": m84,
    "edBDestScenario": m85,
    "edBDuplicate": MessageLookupByLibrary.simpleMessage("复制"),
    "edBDuplicateNode": m86,
    "edBDuplicated": m87,
    "edBEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "edBEntryCount": m88,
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
    "edBExportSubtitle": m89,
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
    "edBForThisProfile": m90,
    "edBFromSubscription": m91,
    "edBGlobalRules": MessageLookupByLibrary.simpleMessage("适用于所有配置的规则"),
    "edBGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage("还没有通用规则"),
    "edBGlobalRulesSubtitle": MessageLookupByLibrary.simpleMessage("设置 › 高级"),
    "edBGroupChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "打开期间分组已更改（订阅已更新？）。请重新打开",
    ),
    "edBGroupCount": m92,
    "edBGroupInGroups": m93,
    "edBGroupMember": MessageLookupByLibrary.simpleMessage("分组"),
    "edBGroupMenu": MessageLookupByLibrary.simpleMessage("更多：复制、删除"),
    "edBGroupSubtitle": m94,
    "edBGroupYamlSubtitle": MessageLookupByLibrary.simpleMessage("分组 · YAML"),
    "edBGroupsEmpty": MessageLookupByLibrary.simpleMessage("还没有分组"),
    "edBGroupsEmptyText": MessageLookupByLibrary.simpleMessage(
      "分组为规则选择节点：自动选择或由您选择",
    ),
    "edBGroupsTitle": MessageLookupByLibrary.simpleMessage("分组"),
    "edBHideField": m95,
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
    "edBListKindBlocked": m96,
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
    "edBListRenameBlockedRule": m97,
    "edBListRenameBlockedScenario": m98,
    "edBListSource": MessageLookupByLibrary.simpleMessage("来源"),
    "edBListSubtitle": m99,
    "edBListTitle": MessageLookupByLibrary.simpleMessage("列表"),
    "edBListUsedByRule": m100,
    "edBListUsedByScenario": m101,
    "edBMissingReference": m102,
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
    "edBModeValue": m103,
    "edBMoreFor": m104,
    "edBMoreOptions": MessageLookupByLibrary.simpleMessage("更多选项"),
    "edBMoreTitle": MessageLookupByLibrary.simpleMessage("更多"),
    "edBMoveDown": MessageLookupByLibrary.simpleMessage("下移"),
    "edBMoveUp": MessageLookupByLibrary.simpleMessage("上移"),
    "edBNewGroup": MessageLookupByLibrary.simpleMessage("新分组"),
    "edBNewList": MessageLookupByLibrary.simpleMessage("新列表"),
    "edBNewNode": MessageLookupByLibrary.simpleMessage("新节点"),
    "edBNoSubscriptions": MessageLookupByLibrary.simpleMessage("此配置没有订阅"),
    "edBNodeAddCrumb": m105,
    "edBNodeChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "打开期间节点已更改（订阅已更新？）。请重新打开",
    ),
    "edBNodeCount": m106,
    "edBNodeSubtitle": m107,
    "edBNodeYamlSubtitle": MessageLookupByLibrary.simpleMessage("节点 · YAML"),
    "edBNodesAdded": m108,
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
    "edBOverrideSubtitle": m109,
    "edBOwnRules": MessageLookupByLibrary.simpleMessage("自定义规则"),
    "edBPathValue": m110,
    "edBProfileChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "保存期间配置已更改。请重新打开并重做修改",
    ),
    "edBRealitySubtitle": m111,
    "edBRedoStep": MessageLookupByLibrary.simpleMessage("重做"),
    "edBRefreshList": MessageLookupByLibrary.simpleMessage("更新列表"),
    "edBRemoveFromGroup": m112,
    "edBResult": MessageLookupByLibrary.simpleMessage("结果"),
    "edBRuleBadValue": MessageLookupByLibrary.simpleMessage("与该类型不匹配"),
    "edBRuleDeleted": MessageLookupByLibrary.simpleMessage("规则已删除"),
    "edBRuleEdit": MessageLookupByLibrary.simpleMessage("规则"),
    "edBRuleMoved": MessageLookupByLibrary.simpleMessage("规则已移动"),
    "edBRuleNew": MessageLookupByLibrary.simpleMessage("新规则"),
    "edBRuleType": MessageLookupByLibrary.simpleMessage("规则类型"),
    "edBRuleValue": MessageLookupByLibrary.simpleMessage("地址、IP、国家或应用"),
    "edBRuleWhere": MessageLookupByLibrary.simpleMessage("发往"),
    "edBRulesDeleted": m113,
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
    "edBShowField": m114,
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
    "edBUpdatedAgo": m115,
    "edBUsed": MessageLookupByLibrary.simpleMessage("使用位置"),
    "edBUsedInRule": m116,
    "edBUsedInRules": m117,
    "edBUsedInScenario": m118,
    "edBUsedMore": m119,
    "edBYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "edBYamlEditing": m120,
    "edBYamlEmptyTag": m121,
    "edBYamlLocalTag": m122,
    "edBYamlMenu": MessageLookupByLibrary.simpleMessage("更多：复制、导出"),
    "edBYamlNotMap": MessageLookupByLibrary.simpleMessage("需要 YAML 映射"),
    "edBYamlSubtitle": MessageLookupByLibrary.simpleMessage("查看和编辑整个配置"),
    "edBYamlSyntax": m123,
    "edBYamlUnreadable": MessageLookupByLibrary.simpleMessage(
      "无法读取此 YAML，请用引号括起以“!”开头的值",
    ),
    "edBYamlUpdateWarning": MessageLookupByLibrary.simpleMessage(
      "通过链接更新会覆盖修改。需要保留的请放到",
    ),
    "edBYamlUpdateWarningLink": MessageLookupByLibrary.simpleMessage("覆写"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "engine": MessageLookupByLibrary.simpleMessage("引擎"),
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表现力"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileTooLarge": m124,
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage("所有连接"),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage("仅在规则需要时"),
    "forkOf": m125,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果缤纷"),
    "geoRefusedMissing": m126,
    "geoRefusedUnreadable": m127,
    "geoSeedFailed": MessageLookupByLibrary.simpleMessage(
      "无法将地理数据库复制到设备。请释放存储空间后重新启动",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低内存模式"),
    "global": MessageLookupByLibrary.simpleMessage("全局"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "groupNow": MessageLookupByLibrary.simpleMessage("当前"),
    "groupOpen": m128,
    "homeActive": MessageLookupByLibrary.simpleMessage("当前"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("添加"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("通过链接添加"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("添加配置"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("正在添加配置…"),
    "homeAllServers": MessageLookupByLibrary.simpleMessage("所有服务器"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("允许"),
    "homeAnsweredAround": MessageLookupByLibrary.simpleMessage("响应未经过 VPN"),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage("配置未能及时应用"),
    "homeApplying": MessageLookupByLibrary.simpleMessage("正在应用…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("正在应用…"),
    "homeCancelCheck": MessageLookupByLibrary.simpleMessage("取消"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage("取消连接"),
    "homeChangePort": MessageLookupByLibrary.simpleMessage("更换端口"),
    "homeCheckByRules": MessageLookupByLibrary.simpleMessage("配置文件规则拦截了检测"),
    "homeCheckFailedText": m129,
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
    "homeCoreDownloaded": m130,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage("内核未能启动"),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("内核"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage("恢复内置"),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("重启"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "homeDeleteActiveText": m131,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "这是最后一个配置：VPN 将关闭。",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage("配置及其文件将被永久删除。"),
    "homeDeleteTitle": m132,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("诊断"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("拖动"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("空配置"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage("自行添加节点和规则"),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("新配置"),
    "homeErrAroundText": MessageLookupByLibrary.simpleMessage(
      "页面已加载，但没有经过 VPN：请检查隧道路由。",
    ),
    "homeErrCheckText": m133,
    "homeErrCheckTextPort": m134,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage("服务器无响应"),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage("无法识别链接"),
    "homeErrNetworkTitle": MessageLookupByLibrary.simpleMessage("订阅未能下载"),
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
    "homeErrTunnelText": m135,
    "homeExport": MessageLookupByLibrary.simpleMessage("导出"),
    "homeExported": MessageLookupByLibrary.simpleMessage("配置已保存"),
    "homeFile": MessageLookupByLibrary.simpleMessage("文件"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage("手机上的 YAML 配置"),
    "homeFirstConnect": m136,
    "homeGroupSection": m137,
    "homeGroups": m138,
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
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage("直连，隧道保持开启"),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage("经由所选节点"),
    "homeModeRuleHint": MessageLookupByLibrary.simpleMessage("按配置文件设定"),
    "homeMoveDown": MessageLookupByLibrary.simpleMessage("下移"),
    "homeMoveUp": MessageLookupByLibrary.simpleMessage("上移"),
    "homeNetworkCellular": MessageLookupByLibrary.simpleMessage("移动数据"),
    "homeNetworkEthernet": MessageLookupByLibrary.simpleMessage("以太网"),
    "homeNetworkNone": MessageLookupByLibrary.simpleMessage("无网络"),
    "homeNetworkWifi": m139,
    "homeNetworkWifiUnnamed": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "homeNoGroups": MessageLookupByLibrary.simpleMessage("配置加载后将显示分组"),
    "homeNoGroupsToPick": MessageLookupByLibrary.simpleMessage("没有可选的分组"),
    "homeNoInternet": MessageLookupByLibrary.simpleMessage("无网络"),
    "homeNoServersNotice": MessageLookupByLibrary.simpleMessage(
      "配置中没有服务器 — 流量将按规则直连",
    ),
    "homeNodes": m140,
    "homeOff": MessageLookupByLibrary.simpleMessage("已断开"),
    "homeOnboardText": MessageLookupByLibrary.simpleMessage(
      "订阅或服务器链接。Flint 会自动识别格式。",
    ),
    "homeOnboardTitle": MessageLookupByLibrary.simpleMessage("添加配置"),
    "homeOpenDiagnostics": MessageLookupByLibrary.simpleMessage("打开诊断"),
    "homeOtherWays": MessageLookupByLibrary.simpleMessage("或使用其他方式"),
    "homePasteAndConnect": MessageLookupByLibrary.simpleMessage("粘贴并连接"),
    "homePasteClipboard": MessageLookupByLibrary.simpleMessage("从剪贴板粘贴"),
    "homePortOnlyLink": MessageLookupByLibrary.simpleMessage(
      "VPN 已关闭 · “仅端口”模式",
    ),
    "homePortTaken": m141,
    "homePortTakenText": MessageLookupByLibrary.simpleMessage(
      "请在工作模式中选择其他端口，或关闭占用它的程序。",
    ),
    "homePortWorks": m142,
    "homeProfileActions": m143,
    "homeProfileRefused": m144,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("配置"),
    "homeQr": MessageLookupByLibrary.simpleMessage("二维码"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("用相机扫描"),
    "homeQuota": m145,
    "homeQuotaUntil": m146,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("正在恢复…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage("隧道已断开，正在重新连接"),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "homeRetry": MessageLookupByLibrary.simpleMessage("重试"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("路由"),
    "homeRouteUnconfirmed": MessageLookupByLibrary.simpleMessage("路由未确认"),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage("已被网络规则关闭："),
    "homeServer": MessageLookupByLibrary.simpleMessage("服务器"),
    "homeStepAround": MessageLookupByLibrary.simpleMessage("未经过 VPN"),
    "homeStepDone": MessageLookupByLibrary.simpleMessage("完成"),
    "homeStepFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "homeStepGranted": MessageLookupByLibrary.simpleMessage("已授予"),
    "homeStepInternet": MessageLookupByLibrary.simpleMessage("通过 VPN 上网"),
    "homeStepInternetProxy": MessageLookupByLibrary.simpleMessage("通过代理上网"),
    "homeStepLink": MessageLookupByLibrary.simpleMessage("已识别链接"),
    "homeStepLinkFailed": MessageLookupByLibrary.simpleMessage("无法识别"),
    "homeStepLinkNetwork": MessageLookupByLibrary.simpleMessage("未下载"),
    "homeStepLinkTitle": MessageLookupByLibrary.simpleMessage("链接"),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("无响应"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("没有服务器"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("未应用"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("未授予"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("无需"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage("Android 权限"),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("仅端口"),
    "homeStepProfileTitle": MessageLookupByLibrary.simpleMessage("配置"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("进行中"),
    "homeStepSubscriptionTitle": MessageLookupByLibrary.simpleMessage("订阅"),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("隧道"),
    "homeStepTunnelBroken": MessageLookupByLibrary.simpleMessage("不传输流量"),
    "homeStepTunnelUp": MessageLookupByLibrary.simpleMessage("已开启"),
    "homeStepWaiting": MessageLookupByLibrary.simpleMessage("等待中"),
    "homeStopPort": MessageLookupByLibrary.simpleMessage("停止代理端口"),
    "homeTapManual": MessageLookupByLibrary.simpleMessage("点击开启，直到网络变化"),
    "homeTapToConnect": MessageLookupByLibrary.simpleMessage("点击连接"),
    "homeTunnelBroken": MessageLookupByLibrary.simpleMessage("隧道没有传输流量"),
    "homeTunnelOnFor": m147,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("全部更新"),
    "homeUpdateFailed": m148,
    "homeUpdatedAgo": m149,
    "homeUpdatedAgoTitle": m150,
    "homeVerified": MessageLookupByLibrary.simpleMessage("已通过 VPN 验证"),
    "homeWaitingConsent": MessageLookupByLibrary.simpleMessage("等待 Android 授权"),
    "homeWaitingConsentHint": MessageLookupByLibrary.simpleMessage(
      "请在 Android 窗口中确认 VPN 连接",
    ),
    "homeYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hoursAgo": m151,
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过URL导入"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "备份中包含 WebDAV 凭据",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("长期有效"),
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
    "ipQualityIntro": m152,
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
    "libDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("不兼容（内核版本过旧）"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("已安装"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("加载发行版失败"),
    "libLoadFailed": m153,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("需要更新应用"),
    "libNotAttached": m154,
    "libRunning": MessageLookupByLibrary.simpleMessage("运行中"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("无法确定"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "切换将重新加载内核并断开当前连接。是否继续？",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage("切换内核版本"),
    "libUse": MessageLookupByLibrary.simpleMessage("使用"),
    "license": MessageLookupByLibrary.simpleMessage("许可证"),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "linkRefused": m155,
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
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("最小化而非退出"),
    "minutesAgo": m156,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "monthsAgo": m157,
    "more": MessageLookupByLibrary.simpleMessage("更多"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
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
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noProxy": MessageLookupByLibrary.simpleMessage("没有可用的代理"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析IP"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "nullTip": m158,
    "openSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "override": MessageLookupByLibrary.simpleMessage("覆写"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆写DNS"),
    "palette": MessageLookupByLibrary.simpleMessage("调色板"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("有未应用的更改"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("允许"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("暂不允许"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage("需要权限"),
    "pinAction": MessageLookupByLibrary.simpleMessage("固定"),
    "pinNowVia": m159,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "pinnedNode": m160,
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("连接"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("断开连接"),
    "preferH3": MessageLookupByLibrary.simpleMessage("优先 H3"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("修剪缓存"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "已识别二维码，但它不是订阅、链接或配置",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage("未在图片中找到二维码"),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("已导入"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage("粘贴的内容中未找到服务器"),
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
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "refusedMore": m161,
    "releases": MessageLookupByLibrary.simpleMessage("Releases"),
    "remote": MessageLookupByLibrary.simpleMessage("远程"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage("恢复默认设置？"),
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
      "亮屏时及熄屏后 20 秒内持有，进入 Doze 即释放",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage("统计区间"),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "本报告覆盖的电池供电时长",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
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
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "无法删除：仍在使用中。请先移除引用。",
    ),
    "routingGroupFilter": MessageLookupByLibrary.simpleMessage("过滤器（正则）"),
    "routingGroupFilterHint": MessageLookupByLibrary.simpleMessage(
      "例如 main|premium",
    ),
    "routingGroupHidden": MessageLookupByLibrary.simpleMessage("隐藏"),
    "routingGroupInterval": MessageLookupByLibrary.simpleMessage("测试间隔（秒）"),
    "routingGroupLazy": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage("健康检查 URL"),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage("容差 (ms)"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage("无法读取该链接"),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage("切换模式？"),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "已跳过部分不支持类型的节点",
    ),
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
    "ruleListFailed": m162,
    "ruleListMissing": m163,
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("保存更改？"),
    "scanFromGallery": MessageLookupByLibrary.simpleMessage("从相册选择"),
    "scanNoCamera": MessageLookupByLibrary.simpleMessage("无法访问相机"),
    "scanTorch": MessageLookupByLibrary.simpleMessage("手电筒"),
    "script": MessageLookupByLibrary.simpleMessage("脚本"),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "serverHttpError": m164,
    "serversRefused": m165,
    "setAbout": MessageLookupByLibrary.simpleMessage("关于"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "自动检查更新和开发者模式将恢复默认值。",
    ),
    "setAccentColor": m166,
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
    "setAppVersion": m167,
    "setAppearance": MessageLookupByLibrary.simpleMessage("外观"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "主题、强调色、背景、字号和语言将恢复默认值。",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("应用"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("所有应用"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("除外"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("已选"),
    "setAppsSummary": m168,
    "setAsnDesc": MessageLookupByLibrary.simpleMessage("运营商网络"),
    "setAutoRun": MessageLookupByLibrary.simpleMessage("打开时连接"),
    "setAutoStart": MessageLookupByLibrary.simpleMessage("手机开机时连接"),
    "setAutoStartDesc": MessageLookupByLibrary.simpleMessage("Flint 更新后也会连接"),
    "setBackup": MessageLookupByLibrary.simpleMessage("备份"),
    "setBackupBound": m169,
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
    "setColorBlack": MessageLookupByLibrary.simpleMessage("黑色"),
    "setColorBlue": MessageLookupByLibrary.simpleMessage("蓝色"),
    "setColorBrown": MessageLookupByLibrary.simpleMessage("棕色"),
    "setColorCoral": MessageLookupByLibrary.simpleMessage("珊瑚色"),
    "setColorGreen": MessageLookupByLibrary.simpleMessage("绿色"),
    "setColorGrey": MessageLookupByLibrary.simpleMessage("灰色"),
    "setColorLightBlue": MessageLookupByLibrary.simpleMessage("浅蓝色"),
    "setColorOrange": MessageLookupByLibrary.simpleMessage("橙色"),
    "setColorPink": MessageLookupByLibrary.simpleMessage("粉色"),
    "setColorPurple": MessageLookupByLibrary.simpleMessage("紫色"),
    "setColorRed": MessageLookupByLibrary.simpleMessage("红色"),
    "setColorTeal": MessageLookupByLibrary.simpleMessage("青绿色"),
    "setColorWhite": MessageLookupByLibrary.simpleMessage("白色"),
    "setColorYellow": MessageLookupByLibrary.simpleMessage("黄色"),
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
    "setCoreRunningSummary": m170,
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
    "setDnsKeysAll": m171,
    "setDnsKeysCounter": m172,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint 只替换配置 DNS 中已勾选的项，其余沿用配置。修改过的设置会自动勾选。",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("无"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint 将不再覆盖配置中的 DNS 项。",
    ),
    "setDnsKeysSome": m173,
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
    "setDnsModeUnsupported": m174,
    "setDnsMore": MessageLookupByLibrary.simpleMessage("更多"),
    "setDnsMoreDesc": MessageLookupByLibrary.simpleMessage(
      "默认与代理服务器、策略、fake-ip 过滤、规则、系统 DNS",
    ),
    "setDnsOverride": MessageLookupByLibrary.simpleMessage("用自定义 DNS 覆盖配置"),
    "setDnsOverrideDesc": MessageLookupByLibrary.simpleMessage("关闭则使用配置中的 DNS"),
    "setDnsOwn": m175,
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
    "setGeoImport": m176,
    "setGeoImportLacks": m177,
    "setGeoImportRefused": m178,
    "setGeoImportWrong": m179,
    "setGeoImported": m180,
    "setGeoLoader": MessageLookupByLibrary.simpleMessage("轻量加载地理数据库"),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage("占用内存更少，加载更慢"),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage("不在设备上，规则需要时会下载"),
    "setGeoSource": m181,
    "setGeoSourceMixed": MessageLookupByLibrary.simpleMessage(
      "每个数据库来源不同。点按数据库可更改地址。",
    ),
    "setGeoSummaryDaily": MessageLookupByLibrary.simpleMessage("每天更新"),
    "setGeoSummaryEvery3Days": MessageLookupByLibrary.simpleMessage("每 3 天更新"),
    "setGeoSummaryOff": MessageLookupByLibrary.simpleMessage("不自动更新"),
    "setGeoSummaryWeekly": MessageLookupByLibrary.simpleMessage("每周更新"),
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage("更新正在使用的"),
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
    "setGlobalVpnNoGroups": m182,
    "setHide": MessageLookupByLibrary.simpleMessage("隐藏"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Flint 在后台运行时不显示在最近任务中",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("自定义地址 (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("添加地址"),
    "setHostsCount": m183,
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
    "setLanDesc": m184,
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
    "setLogSinksDesc": m185,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("重要"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage("还有警告"),
    "setLogging": MessageLookupByLibrary.simpleMessage("日志"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "日志级别和输出位置将恢复默认值。",
    ),
    "setLoggingSummary": m186,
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
    "setMtuCustomValue": m187,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("编辑自定义 MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "越小在移动网络和隧道中越可靠，越大在家中越快。",
    ),
    "setMtuRange": m188,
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
    "setNetNot": m189,
    "setNetNow": m190,
    "setNetNowDefault": m191,
    "setNetNowRule": m192,
    "setNetOr": MessageLookupByLibrary.simpleMessage("或"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "精确网络优先于通用规则；精确度相同时按从上到下的顺序。",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "请至少添加一个条件。",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "该规则不会改变任何内容：请选择 VPN 操作或配置。",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("配置"),
    "setNetProfileIs": m193,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("不切换"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("恢复自动"),
    "setNetRuleEdit": m194,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage("无法识别该规则"),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("已匹配"),
    "setNetRuleN": m195,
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
    "setNetRulesOnSummary": m196,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "规则会保留。总开关和“都不匹配时”将恢复默认值。",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage("VPN 保持不变"),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN 关闭"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN 开启"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("网络名称 (SSID)"),
    "setNetThisNetwork": m197,
    "setNetTieAfter": m198,
    "setNetTieBefore": m199,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("开启"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN 不变"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN 关"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN 开"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m200,
    "setOff": MessageLookupByLibrary.simpleMessage("关"),
    "setOn": MessageLookupByLibrary.simpleMessage("开"),
    "setOnDemandLists": MessageLookupByLibrary.simpleMessage("按需列表"),
    "setOnDemandListsDesc": MessageLookupByLibrary.simpleMessage(
      "关闭：规则读取地理数据库。开启：在你的每条简单 GEOSITE 和 GEOIP 规则前加入一个通过配置出口组下载的小列表；数据库规则保留在其后，以防列表为空。配置自身的规则以及 AND、OR、NOT 和 SUB-RULE 中的条件保持不变",
    ),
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
    "setPasswordText": m201,
    "setPasswordTitle": MessageLookupByLibrary.simpleMessage("端口用户名和密码"),
    "setPasswordUnknown": MessageLookupByLibrary.simpleMessage("连接后"),
    "setPasswordUnknownText": MessageLookupByLibrary.simpleMessage(
      "端口的用户名和密码在首次连接后才能确定：由配置、其脚本或 Flint 设置。",
    ),
    "setPick": MessageLookupByLibrary.simpleMessage("选择"),
    "setPicked": m202,
    "setPirateIcon": MessageLookupByLibrary.simpleMessage("海盗图标"),
    "setPirateIconDesc": MessageLookupByLibrary.simpleMessage("主屏幕上的弗林特船长"),
    "setPortZeroHint": MessageLookupByLibrary.simpleMessage("0 表示关闭该端口。"),
    "setProfileAdd": MessageLookupByLibrary.simpleMessage("添加配置"),
    "setProfileNone": MessageLookupByLibrary.simpleMessage("未选择配置"),
    "setProfileUpdated": m203,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("纯黑背景"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage("适合 OLED 屏幕"),
    "setRemove": MessageLookupByLibrary.simpleMessage("移除"),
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
    "setRulesCount": m204,
    "setRulesDeleteConfirm": m205,
    "setRulesDeleted": m206,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("无规则"),
    "setScriptDeleteConfirm": m207,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage("链接未返回内容"),
    "setScriptMissingTargets": m208,
    "setScriptName": MessageLookupByLibrary.simpleMessage("脚本名称"),
    "setScriptNameTaken": MessageLookupByLibrary.simpleMessage("已有同名脚本"),
    "setScriptNoProxies": MessageLookupByLibrary.simpleMessage(
      "脚本运行后配置中没有剩余服务器",
    ),
    "setScriptNoUrl": MessageLookupByLibrary.simpleMessage("该脚本没有链接"),
    "setScriptRefused": m209,
    "setScriptSync": MessageLookupByLibrary.simpleMessage("从链接更新"),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage("脚本没有变化"),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("脚本已更新"),
    "setScripts": MessageLookupByLibrary.simpleMessage("脚本"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("添加脚本"),
    "setScriptsCount": m210,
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
    "setSnifferFromFlint": m211,
    "setSnifferFromProfile": m212,
    "setSnifferKeep": MessageLookupByLibrary.simpleMessage("保留配置的"),
    "setSnifferMore": MessageLookupByLibrary.simpleMessage("细节"),
    "setSnifferMoreDnsMapping": MessageLookupByLibrary.simpleMessage("DNS 比对"),
    "setSnifferMoreNoSkips": MessageLookupByLibrary.simpleMessage("无例外"),
    "setSnifferMoreOverride": MessageLookupByLibrary.simpleMessage("替换地址"),
    "setSnifferMorePureIp": MessageLookupByLibrary.simpleMessage("纯 IP"),
    "setSnifferMoreSkips": m213,
    "setSnifferNone": m214,
    "setSnifferOverProfile": m215,
    "setSnifferOverrideDest": MessageLookupByLibrary.simpleMessage("改写地址"),
    "setSnifferOverrideDestDesc": MessageLookupByLibrary.simpleMessage(
      "连接改为发往识别出的域名而非 IP",
    ),
    "setSnifferOverrideDestTitle": MessageLookupByLibrary.simpleMessage("替换地址"),
    "setSnifferPolicyHint": MessageLookupByLibrary.simpleMessage(
      "在你选择替换之前，Flint 不会改动 YAML 中的设置。",
    ),
    "setSnifferPorts": m216,
    "setSnifferPortsEdit": m217,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "请使用 1–65535 的端口或 8080-8880 这样的范围",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage("端口和范围"),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "用逗号分隔，例如 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m218,
    "setSnifferProfileOff": m219,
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
    "setStackMips": MessageLookupByLibrary.simpleMessage(
      "mips — mihomo 自带的轻量网络栈（内核默认）：TCP 和 UDP 均由纯 Go 处理，比其他栈更新。",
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
    "setTextScaleValue": m220,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("深色"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("浅色"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("跟随系统"),
    "setTile": MessageLookupByLibrary.simpleMessage("快捷设置图块"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage("点按图块后将再次收起通知栏。"),
    "setTitle": MessageLookupByLibrary.simpleMessage("设置"),
    "setTransfer": MessageLookupByLibrary.simpleMessage("从另一个 Flint 版本迁移"),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("迁移"),
    "setTransferDesc": m221,
    "setTunnel": MessageLookupByLibrary.simpleMessage("隧道"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6、DNS 劫持、绕过 VPN、协议栈、MTU 和路由将恢复默认值。",
    ),
    "setTunnelSummary": m222,
    "setUaCustomHint": m223,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage("自定义 User-Agent"),
    "setUaEdit": MessageLookupByLibrary.simpleMessage("编辑自定义 User-Agent"),
    "setUaHint": m224,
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
    "setWebdavLastBackup": m225,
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
    "setWorkModePortHint": m226,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("仅端口"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "模式、端口、局域网访问和系统代理将恢复默认值。",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage("VPN — 整部手机"),
    "setWorkModeVpnHint": m227,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "sizeUnitB": MessageLookupByLibrary.simpleMessage("B"),
    "sizeUnitGb": MessageLookupByLibrary.simpleMessage("GB"),
    "sizeUnitKb": MessageLookupByLibrary.simpleMessage("KB"),
    "sizeUnitMb": MessageLookupByLibrary.simpleMessage("MB"),
    "sizeUnitTb": MessageLookupByLibrary.simpleMessage("TB"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源IP"),
    "speedPerSecond": m228,
    "srvCollapseAll": MessageLookupByLibrary.simpleMessage("折叠所有分组"),
    "srvDirectText": MessageLookupByLibrary.simpleMessage(
      "流量直接连接，不经过服务器。在切换模式之前不会使用分组。",
    ),
    "srvEmptyText": MessageLookupByLibrary.simpleMessage(
      "在主页添加配置后，其分组和节点会显示在这里。",
    ),
    "srvEmptyTitle": MessageLookupByLibrary.simpleMessage("还没有服务器"),
    "srvGroupsJump": MessageLookupByLibrary.simpleMessage("分组"),
    "srvHiddenGroupsText": MessageLookupByLibrary.simpleMessage(
      "此配置隐藏了其分组。规则仍会通过这些分组的服务器转发流量。",
    ),
    "srvHiddenGroupsTitle": MessageLookupByLibrary.simpleMessage("没有可见的分组"),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage("点按延迟即可单独测试该节点。"),
    "srvModeChip": m229,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("不走代理"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage("全部走代理"),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("按规则"),
    "srvNoServersText": MessageLookupByLibrary.simpleMessage(
      "请在配置编辑器中添加节点，或选择其他配置。",
    ),
    "srvNoServersTitle": MessageLookupByLibrary.simpleMessage("此配置没有服务器"),
    "srvNodeCount": m230,
    "srvPinNode": m231,
    "srvPinnedLine": m232,
    "srvPinnedVia": m233,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage("提供者正在更新"),
    "srvProviderDone": m234,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("从文件"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage("内置，无需更新"),
    "srvProviderLoaded": m235,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage("本地文件，无需更新"),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "内核未确认加载，文件未加载",
    ),
    "srvProviderNodeCount": m236,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "配置已切换，文件未加载",
    ),
    "srvProviderQuota": m237,
    "srvProviderRuleCount": m238,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "内核未确认更新",
    ),
    "srvProviderUpdated": m239,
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
    "srvProvidersNothing": MessageLookupByLibrary.simpleMessage(
      "没有可更新的内容：这些提供者是内置的或本地文件",
    ),
    "srvProvidersRules": MessageLookupByLibrary.simpleMessage("规则"),
    "srvProvidersUpdateAll": MessageLookupByLibrary.simpleMessage("全部更新"),
    "srvRoute": MessageLookupByLibrary.simpleMessage("当前路由"),
    "srvRuleFileEmpty": MessageLookupByLibrary.simpleMessage("文件中没有适用于此列表的规则"),
    "srvRuleFileNotList": MessageLookupByLibrary.simpleMessage(
      "这不是该提供者格式的规则列表",
    ),
    "srvRuleFilePartial": m240,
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
    "srvSearchInGroups": m241,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage("显示所选节点"),
    "srvSort": m242,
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
    "srvUnpinNode": m243,
    "standard": MessageLookupByLibrary.simpleMessage("标准"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动VPN…"),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "stop": MessageLookupByLibrary.simpleMessage("暂停"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止VPN…"),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "subDaysLeft": m244,
    "subExpired": MessageLookupByLibrary.simpleMessage("已过期"),
    "subHoursLeft": m245,
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionUnreachable": MessageLookupByLibrary.simpleMessage(
      "无法连接订阅服务器",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "tab": MessageLookupByLibrary.simpleMessage("标签页"),
    "tabHome": MessageLookupByLibrary.simpleMessage("主页"),
    "tabServers": MessageLookupByLibrary.simpleMessage("服务器"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("设置"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测速链接"),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tools": MessageLookupByLibrary.simpleMessage("工具"),
    "traffic": MessageLookupByLibrary.simpleMessage("流量"),
    "transferConfirm": m246,
    "transferFrom": m247,
    "transferSuccess": MessageLookupByLibrary.simpleMessage("数据已迁移"),
    "tunnelStartFailed": m248,
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("未知网络错误"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "upToDate": MessageLookupByLibrary.simpleMessage("已是最新版本"),
    "updateAvailable": m249,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage("检查更新失败"),
    "updateDownloading": MessageLookupByLibrary.simpleMessage("正在下载更新…"),
    "updateInstall": MessageLookupByLibrary.simpleMessage("安装"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage("安装更新失败"),
    "updateInstalling": MessageLookupByLibrary.simpleMessage("正在安装更新…"),
    "updateLater": MessageLookupByLibrary.simpleMessage("稍后"),
    "updateNeedsNewerAndroid": m250,
    "updateOpenSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "updatePermissionBody": MessageLookupByLibrary.simpleMessage(
      "Android 需要授予 Flint 安装未知应用的权限。请在设置中允许后返回。",
    ),
    "updatePermissionTitle": MessageLookupByLibrary.simpleMessage("允许安装应用"),
    "updateReleaseBuildsOnly": MessageLookupByLibrary.simpleMessage(
      "仅正式发布版本支持应用内更新",
    ),
    "updateTapToInstall": MessageLookupByLibrary.simpleMessage("点击查看并安装"),
    "updateToVersion": m251,
    "updates": MessageLookupByLibrary.simpleMessage("更新"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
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
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "正在重新连接以应用更改。当前连接会短暂中断。",
    ),
    "vpnRestoringTunnel": MessageLookupByLibrary.simpleMessage("正在恢复隧道…"),
    "yearsAgo": m252,
    "zh_CN": MessageLookupByLibrary.simpleMessage("中文简体"),
  };
}
