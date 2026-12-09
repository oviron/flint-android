// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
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
  String get localeName => 'ja';

  static String m0(count) => "更新後、${count} 個のルーティング先が存在しません";

  static String m1(overlaid, conflicts) =>
      "アプリ別ルーティングを更新しました: ${overlaid} 件を再追加、${conflicts} 件はユーザー設定を維持";

  static String m2(count) => "${count}日前";

  static String m3(label) => "選択された${label}を削除してもよろしいですか？";

  static String m4(label) => "現在の${label}を削除してもよろしいですか？";

  static String m5(count) => "${Intl.plural(count, other: 'アクティブ ${count} 件')}";

  static String m6(rule, profile) =>
      "ルール「${rule}」を ${profile} に追加してすぐに適用します。元に戻せます。";

  static String m7(rule, profile) =>
      "ルール「${rule}」を ${profile} の上書きに追加します。サブスクリプションの更新後も残り、すぐに適用されます。元に戻せます。";

  static String m8(rule, profile) =>
      "ルール「${rule}」を ${profile} のファイルに追加してすぐに適用します。このプロファイルはスクリプトで構成されるため、ルールは次のサブスクリプション更新まで有効です。元に戻せます。";

  static String m9(rcode) => "アドレスなし (${rcode})";

  static String m10(hours, minutes) => "${hours} 時間 ${minutes} 分";

  static String m11(minutes, seconds) => "${minutes} 分 ${seconds} 秒";

  static String m12(seconds) => "${seconds} 秒";

  static String m13(count) => "履歴に ${count} 件";

  static String m14(level) => "レベル: ${level}";

  static String m15(memory, ip) => "メモリ ${memory} · ローカル IP ${ip}";

  static String m16(rule) => "ルールを追加しました: ${rule}";

  static String m17(rule) => "次のサブスクリプション更新までルールを追加しました: ${rule}";

  static String m18(error) => "コアがルールを受け付けませんでした: ${error}";

  static String m19(address) => "${address} のルール";

  static String m20(rule) => "ルールを保存しましたが、先に「${rule}」があり、このアドレスに一致する可能性があります。";

  static String m21(rule) =>
      "有効になりません: 先に「${rule}」が適用されます。プロファイルまたは上書きでそのルールを変更または削除してください。";

  static String m22(order) => "並べ替え: ${order}";

  static String m23(date) => "${date} に開始";

  static String m24(time) => "今日 ${time} に開始";

  static String m25(error) => "元に戻せませんでした: ${error}";

  static String m26(app, route) => "${app} → ${route}";

  static String m27(count, group) =>
      "${count} 個のアプリが「${group}」経由になりました。シナリオまたはグループがサブスクリプションにありません";

  static String m28(mode, count) => "${mode} · ${count} 件変更";

  static String m29(name) => "「${name}」とそのルールが削除されます。";

  static String m30(count) => "${count} 分ごと";

  static String m31(time) => "${time}に変更";

  static String m32(count) => "${count} 個のグループ";

  static String m33(word) => "「${word}」を含むすべてのアドレス";

  static String m34(names) => "サブドメインを含む: ${names}";

  static String m35(names) => "${names} で使用";

  static String m36(count) => "${count} 件のリスト";

  static String m37(error) => "プロファイルを読み込めませんでした: ${error}";

  static String m38(mode) => "モード: ${mode}";

  static String m39(names, count) => "${names} ほか ${count} 件";

  static String m40(first, second) => "${first} と ${second}";

  static String m41(count) => "${count} 個のノード";

  static String m42(name) => "追加しました: ${name}";

  static String m43(mode) =>
      "サーバーを通りませんが VPN トンネル内です。トンネルから外すには「${mode}」モードを使います。";

  static String m44(rule, route) => "${rule} → ${route}";

  static String m45(count) => "${count} 件のルール";

  static String m46(error) => "コアが受け付けませんでした: ${error}";

  static String m47(names) => "${names} が使用";

  static String m48(names) => "削除できません: ${names} が使用中です";

  static String m49(count) => "シナリオ: ${count} 件のルール";

  static String m50(count) => "シナリオ · ${count} 件のルール";

  static String m51(count) => "${count} 件のシナリオ";

  static String m52(target) => "予備の MATCH があります: ${target}";

  static String m53(target) =>
      "予備の MATCH: ${target}。メインで扱えない UDP を担当します。変更は YAML で行います。";

  static String m54(count) => "${count} 件のサブスクリプション";

  static String m55(error) => "更新できませんでした: ${error}";

  static String m56(time) => "${time}に更新";

  static String m57(names) => "${names} が使用";

  static String m58(names) => "使用: ${names}";

  static String m59(type) => "「${type}」に合いません";

  static String m60(label) => "${label}は空欄にできません";

  static String m61(upstream) => "${upstream} (GPL-3.0) をベースに2026年より独自開発 · 無保証";

  static String m62(name) => "グループ ${name} を開く";

  static String m63(count) => "${count}日前";

  static String m64(count) => "${count}時間前";

  static String m65(count) => "${count}分前";

  static String m66(name) => "サーバー ${name} が応答しませんでした。";

  static String m67(version) => "現在のコア ${version}（ダウンロード版）。";

  static String m68(next) => "これは使用中のプロファイルです。${next} が有効になります。";

  static String m69(name) => "${name} を削除しますか？";

  static String m70(name) =>
      "トンネルは起動しましたが、${name} が応答しませんでした。プロファイルは保存済みなので、後で再試行できます。";

  static String m71(name) =>
      "プロキシポートは稼働していますが、${name} が応答しませんでした。プロファイルは保存済みなので、後で再試行できます。";

  static String m72(name) => "${name} への初回接続";

  static String m73(name) => "グループ ${name}";

  static String m74(count) => "${count} グループ";

  static String m75(name) => "Wi‑Fi ${name}";

  static String m76(count) => "${count} ノード";

  static String m77(port) => "ポート ${port} 稼働中";

  static String m78(name) => "${name} の操作";

  static String m79(reason, kept) =>
      "コアがプロファイルを受け付けませんでした: ${reason} · ${kept} のまま";

  static String m80(used, total) => "${used} / ${total}";

  static String m81(date) => "${date} まで";

  static String m82(time) => "トンネル稼働中 · ${time}";

  static String m83(reason) => "更新できませんでした: ${reason}";

  static String m84(when) => "更新 ${when}";

  static String m85(when) => "更新 ${when}";

  static String m86(count) => "${count}時間前";

  static String m87(ip) =>
      "チェックすると、${ip} は所有者・リスク・回線種別を調べるために以下の各サービスへHTTPSで送信されます。";

  static String m88(version) => "選択した ${version} の読み込みに失敗しました";

  static String m89(version) => "選択した ${version} を読み込めませんでした";

  static String m90(count) => "${count}分前";

  static String m91(count) => "${count}ヶ月前";

  static String m92(label) => "まだ${label}はありません";

  static String m93(name) => "現在は ${name} 経由";

  static String m94(name) => "${name} を固定中";

  static String m95(count) => "${count} グループ";

  static String m96(count) => "${count} ノード";

  static String m97(source) => "${source} 経由";

  static String m98(count) => "${count} サーバー";

  static String m99(count) => "${count} 項目が選択されています";

  static String m100(code) => "サーバーが HTTP ${code} を返しました";

  static String m101(hex) => "色 ${hex}";

  static String m102(version) => "バージョン ${version}";

  static String m103(mode, count) => "${mode} · ${count} 件変更";

  static String m104(host) => "WebDAV: ${host}";

  static String m105(version) => "${version} · 実行中";

  static String m106(count) => "${Intl.plural(count, other: '全 ${count} 項目')}";

  static String m107(count, total) => "DNS · ${total} 中 ${count} を選択";

  static String m108(count, total) => "${total} 中 ${count}";

  static String m109(mode) =>
      "コアは「${mode}」モードに対応していないため、fakeIp で動作しています。モードを選んでください。";

  static String m110(mode) => "独自 · ${mode}";

  static String m111(source) => "取得元: ${source}。データベースをタップするとアドレスを変更できます。";

  static String m112(name) => "${name} を更新";

  static String m113(count) =>
      "${Intl.plural(count, other: '${count} 件のアドレス')}";

  static String m114(address) => "他の端末が ${address} に接続できます";

  static String m115(level) => "${level}。ただし上で選んだ量を超えません";

  static String m116(level) => "コア: ${level}";

  static String m117(mtu) => "カスタム · ${mtu}";

  static String m118(min, max) => "${min}〜${max}";

  static String m119(condition) => "${condition} 以外";

  static String m120(network) => "現在: ${network}";

  static String m121(action) => "一致なし: ${action}";

  static String m122(number, action) => "ルール ${number}: ${action}";

  static String m123(name) => "プロファイル ${name}";

  static String m124(number) => "ルール ${number} を編集";

  static String m125(number) => "ルール ${number}";

  static String m126(state) => "オン · 現在: ${state}";

  static String m127(network) => "このネットワーク: ${network}";

  static String m128(number) => "ルール ${number} と同じ特定度です。上にあるそちらが先に評価されます";

  static String m129(number) => "ルール ${number} と同じ特定度です。上にあるこちらが先に評価されます";

  static String m130(ssid) => "Wi-Fi ${ssid}";

  static String m131(port) =>
      "他のアプリが無断でポートを使えないよう、Flint がパスワードを設定します。127.0.0.1:${port} を使うよう設定するアプリにこれを入力してください。";

  static String m132(count) => "選択: ${count}";

  static String m133(time) => "${time}に更新";

  static String m134(count) => "${Intl.plural(count, other: '${count} 件のルール')}";

  static String m135(count) =>
      "${Intl.plural(count, other: '${count} 件のルールを削除しますか?')}";

  static String m136(count) =>
      "${Intl.plural(count, other: '${count} 件のルールを削除しました')}";

  static String m137(name) => "スクリプト「${name}」を削除しますか?";

  static String m138(names) => "ルールが参照するグループまたはプロキシが設定にありません: ${names}";

  static String m139(error) => "新しいバージョンのスクリプトは検証に失敗したため、以前のものを使います: ${error}";

  static String m140(count) =>
      "${Intl.plural(count, other: '${count} 件のスクリプト')}";

  static String m141(profile) =>
      "${profile} の YAML にサイト判別の設定がないため、Flint の設定が使われます";

  static String m142(profile) => "${profile} の YAML に独自のサイト判別があり、それが使われます";

  static String m143(count) => "除外: ${count}";

  static String m144(profile) => "サイト判別はオフです: ${profile} の YAML にもありません";

  static String m145(profile) =>
      "${profile} の YAML に独自のサイト判別がありますが、Flint が置き換えます";

  static String m146(ports) => "ポート ${ports}";

  static String m147(protocol) => "${protocol}: ポートを編集";

  static String m148(protocol) => "${protocol} のポート";

  static String m149(profile) =>
      "${profile} の YAML ではサイト判別がオフです。Flint はオンにしません";

  static String m150(percent) => "現在 ${percent}%";

  static String m151(app) => "この端末の ${app} から";

  static String m152(stack, mtu) => "スタック ${stack} · MTU ${mtu}";

  static String m153(value) => "カスタム: ${value}";

  static String m154(verge, cfw) =>
      "サブスクリプションとプロバイダーの更新時に送信します。Verge は ${verge}、CFW は ${cfw}。";

  static String m155(time) => "最後のバックアップ: ${time}";

  static String m156(port) =>
      "127.0.0.1:${port} を使うよう設定したアプリだけが Flint を通ります。その他は直接接続します。";

  static String m157(port) =>
      "端末のすべての通信が Flint を通ります。「ポートのみ」では 127.0.0.1:${port} を使うよう設定したアプリだけが通ります。";

  static String m158(mode) => "ルーティングモード: ${mode}";

  static String m159(count) => "${Intl.plural(count, other: '${count} ノード')}";

  static String m160(name) => "${name} を固定";

  static String m161(pin) => "${pin} を固定";

  static String m162(pin, now) => "${pin} を固定 · 現在 ${now} 経由";

  static String m163(name) => "${name} を更新しました";

  static String m164(name) => "${name} をファイルから読み込みました";

  static String m165(count, n) => "${Intl.plural(count, other: '${n} ノード')}";

  static String m166(used, total, left) => "${total} 中 ${used} · 残り ${left}";

  static String m167(count, n) => "${Intl.plural(count, other: '${n} ルール')}";

  static String m168(ago) => "${ago}に更新";

  static String m169(held, total) =>
      "コアが受け付けたのは ${total} 件中 ${held} 件のため、ファイルは読み込まず元に戻しました";

  static String m170(count) => "${Intl.plural(count, other: '${count} グループ内')}";

  static String m171(order) => "並べ替え: ${order}";

  static String m172(name) => "${name} の固定を解除";

  static String m173(count) => "${Intl.plural(count, other: '残り${count}日')}";

  static String m174(count) => "${Intl.plural(count, other: '残り${count}時間')}";

  static String m175(value) => "残り${value}";

  static String m176(app) =>
      "ここのすべてのデータを ${app} のデータで置き換えますか？Android の権限はアプリごとに付与されるため、改めて確認されます。";

  static String m177(app) => "${app} から移行";

  static String m178(version) => "Flint ${version} が利用可能です";

  static String m179(version) => "バージョン ${version} に更新";

  static String m180(label) => "${label}はURLである必要があります";

  static String m181(count) => "${count}年前";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("について"),
    "actionApply": MessageLookupByLibrary.simpleMessage("適用"),
    "actionBack": MessageLookupByLibrary.simpleMessage("戻る"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "actionClear": MessageLookupByLibrary.simpleMessage("クリア"),
    "actionClose": MessageLookupByLibrary.simpleMessage("閉じる"),
    "actionDiscard": MessageLookupByLibrary.simpleMessage("保存しない"),
    "actionDone": MessageLookupByLibrary.simpleMessage("完了"),
    "actionMore": MessageLookupByLibrary.simpleMessage("その他"),
    "actionReset": MessageLookupByLibrary.simpleMessage("リセット"),
    "actionSave": MessageLookupByLibrary.simpleMessage("保存"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "add": MessageLookupByLibrary.simpleMessage("追加"),
    "addProfile": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "addRule": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "addedRules": MessageLookupByLibrary.simpleMessage("追加ルール"),
    "address": MessageLookupByLibrary.simpleMessage("アドレス"),
    "advanced": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApplications": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("アプリがVPNをバイパスすることを許可"),
    "allowLan": MessageLookupByLibrary.simpleMessage("LANを許可"),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "appRoutingSearchHint": MessageLookupByLibrary.simpleMessage("アプリを検索"),
    "appearance": MessageLookupByLibrary.simpleMessage("外観"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを追加"),
    "application": MessageLookupByLibrary.simpleMessage("アプリケーション"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage("自動で更新を確認"),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "1日1回 GitHub のリリースを確認します",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("アプリ起動時に接続"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "アプリがバックグラウンドにあるときも自動で切り替えるには、位置情報へのアクセスを常に許可してください。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "このバックアップは新しいバージョンのアプリで作成されています。先にこのアプリを更新してください",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("バインド"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("バイパスドメイン"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage("アップデートを確認"),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage("アップデートを確認中…"),
    "confirm": MessageLookupByLibrary.simpleMessage("確認"),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "コアを強制的にクラッシュさせてもよろしいですか？",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "connecting": MessageLookupByLibrary.simpleMessage("接続中..."),
    "connection": MessageLookupByLibrary.simpleMessage("接続"),
    "connections": MessageLookupByLibrary.simpleMessage("接続"),
    "connectivity": MessageLookupByLibrary.simpleMessage("接続性："),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("コンテンツテーマ"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "グローバル追加ルールを制御",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("コピー"),
    "copyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("コピー成功"),
    "core": MessageLookupByLibrary.simpleMessage("コア"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コアステータス"),
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ダッシュボード"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("デフォルトネームサーバー"),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "delay": MessageLookupByLibrary.simpleMessage("遅延"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "mihomo ベースの Android プロキシクライアント。オープンソース、広告・テレメトリなし。",
    ),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("サードパーティAPIに依存（参考値）"),
    "developerMode": MessageLookupByLibrary.simpleMessage("デベロッパーモード"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "デベロッパーモードが有効になりました。",
    ),
    "diagActiveCount": m5,
    "diagAddRuleHint": m6,
    "diagAddRuleHintOverride": m7,
    "diagAddRuleHintUntilUpdate": m8,
    "diagAllLevels": MessageLookupByLibrary.simpleMessage("すべてのレベル"),
    "diagApp": MessageLookupByLibrary.simpleMessage("アプリ"),
    "diagAppRoute": MessageLookupByLibrary.simpleMessage("アプリの経路"),
    "diagAppUnknown": MessageLookupByLibrary.simpleMessage("不明"),
    "diagAppUnknownAlways": MessageLookupByLibrary.simpleMessage(
      "アプリ不明: コアがプロセスを見つけられませんでした",
    ),
    "diagAppUnknownOff": MessageLookupByLibrary.simpleMessage(
      "アプリ不明: プロセス検索はオフです",
    ),
    "diagAppUnknownStrict": MessageLookupByLibrary.simpleMessage(
      "アプリ不明: プロセス検索はルールが必要とする場合のみ有効です",
    ),
    "diagApplyFailed": MessageLookupByLibrary.simpleMessage(
      "コアはこのルールを含むプロファイルを適用しませんでした。プロファイルは元に戻されました。開いていた接続は切断された可能性があります。",
    ),
    "diagAutoScroll": MessageLookupByLibrary.simpleMessage("自動スクロール"),
    "diagBatteryText": MessageLookupByLibrary.simpleMessage(
      "システムはトンネル経由のトラフィックを発信元のアプリに計上し、Flint は画面が消えるとすぐにウェイクロックを解放します。ここの数値はシステム自身のカウンターによるものです。",
    ),
    "diagBatteryTitle": MessageLookupByLibrary.simpleMessage(
      "VPN がバッテリー使用量にほとんど表示されない理由",
    ),
    "diagBlocked": MessageLookupByLibrary.simpleMessage("ブロック (REJECT)"),
    "diagChain": MessageLookupByLibrary.simpleMessage("チェーン"),
    "diagCheckRun": MessageLookupByLibrary.simpleMessage("チェック"),
    "diagCheckTitle": MessageLookupByLibrary.simpleMessage("チェック"),
    "diagChecking": MessageLookupByLibrary.simpleMessage("チェック中…"),
    "diagCloseAll": MessageLookupByLibrary.simpleMessage("すべて閉じる"),
    "diagCloseConnection": MessageLookupByLibrary.simpleMessage("接続を閉じる"),
    "diagConnectionClosed": MessageLookupByLibrary.simpleMessage("接続を閉じました"),
    "diagDnsClear": MessageLookupByLibrary.simpleMessage("DNS ログを消去"),
    "diagDnsEmptyText": MessageLookupByLibrary.simpleMessage(
      "コアが名前を解決するとクエリが表示されます。",
    ),
    "diagDnsEmptyTitle": MessageLookupByLibrary.simpleMessage("DNS クエリはありません"),
    "diagDnsFail": MessageLookupByLibrary.simpleMessage("応答なし"),
    "diagDnsMode": MessageLookupByLibrary.simpleMessage("DNS モード"),
    "diagDnsNoAddress": m9,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("応答あり"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m10,
    "diagDurationMinutes": m11,
    "diagDurationSeconds": m12,
    "diagExportDebugLog": MessageLookupByLibrary.simpleMessage(
      "debug.log をエクスポート",
    ),
    "diagExportMissing": MessageLookupByLibrary.simpleMessage(
      "debug.log がありません: 「ログ記録」でファイルへの記録がオフです。",
    ),
    "diagExportShown": MessageLookupByLibrary.simpleMessage("表示中の行をエクスポート"),
    "diagExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "diagFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "diagFakeIpHint": MessageLookupByLibrary.simpleMessage(
      "198.18.x.x は fake-ip モードの代替アドレスで、実際のアドレスはサーバーが解決します。",
    ),
    "diagFilterApp": MessageLookupByLibrary.simpleMessage("フィルター: アプリ"),
    "diagHistory": MessageLookupByLibrary.simpleMessage("履歴"),
    "diagHistoryCount": m13,
    "diagHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "コアが動作中に処理した接続がここに表示されます。",
    ),
    "diagHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage("履歴は空です"),
    "diagInternet": MessageLookupByLibrary.simpleMessage("VPN 経由のインターネット"),
    "diagInternetDirect": MessageLookupByLibrary.simpleMessage(
      "プロキシなしのインターネット",
    ),
    "diagInternetUnknown": MessageLookupByLibrary.simpleMessage(
      "インターネット (経路不明)",
    ),
    "diagIpQuality": MessageLookupByLibrary.simpleMessage("IP の品質"),
    "diagIpQualityOpen": MessageLookupByLibrary.simpleMessage("開く"),
    "diagJustNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "diagLogLevel": m14,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("まだログはありません"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("オンにする"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "オンにするとコアの動作を確認できます。詳細レベルとファイルへの記録は「ログ記録」にあります。",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage("ログの記録はオフです"),
    "diagMemoryAndIp": m15,
    "diagModeDirect": MessageLookupByLibrary.simpleMessage(
      "「プロキシなし」モードではプロファイルのルールは適用されません。このアドレスのルールは「ルールに従う」モードで追加できます。",
    ),
    "diagModeGlobal": MessageLookupByLibrary.simpleMessage(
      "「すべてプロキシ経由」モードではプロファイルのルールは適用されません。このアドレスのルールは「ルールに従う」モードで追加できます。",
    ),
    "diagNoActiveOffText": MessageLookupByLibrary.simpleMessage(
      "VPN はオフです。閉じた接続は履歴に残ります。",
    ),
    "diagNoActiveOnText": MessageLookupByLibrary.simpleMessage(
      "閉じた接続は履歴に残ります。",
    ),
    "diagNoActiveTitle": MessageLookupByLibrary.simpleMessage("アクティブな接続はありません"),
    "diagNoAnswer": MessageLookupByLibrary.simpleMessage("応答なし"),
    "diagNoProfile": MessageLookupByLibrary.simpleMessage(
      "ルールを追加するアクティブなプロファイルがありません。",
    ),
    "diagNotChecked": MessageLookupByLibrary.simpleMessage("未チェック"),
    "diagNothingFound": MessageLookupByLibrary.simpleMessage("見つかりません"),
    "diagOpenHistory": MessageLookupByLibrary.simpleMessage("履歴を開く"),
    "diagProfileChanged": MessageLookupByLibrary.simpleMessage(
      "ルールの確認中にプロファイルが変更されたため、保存していません。もう一度お試しください。",
    ),
    "diagResourcesSub": MessageLookupByLibrary.simpleMessage(
      "CPU、ウェイクロック、トラフィック",
    ),
    "diagRestartConfirm": MessageLookupByLibrary.simpleMessage("再起動"),
    "diagRestartCore": MessageLookupByLibrary.simpleMessage("コアを再起動"),
    "diagRestartCoreSub": MessageLookupByLibrary.simpleMessage(
      "接続は切断され、Flint は再接続します",
    ),
    "diagRestartText": MessageLookupByLibrary.simpleMessage(
      "接続は切断され、Flint は再接続します。",
    ),
    "diagRestartTitle": MessageLookupByLibrary.simpleMessage("コアを再起動しますか？"),
    "diagRoute": MessageLookupByLibrary.simpleMessage("経路"),
    "diagRule": MessageLookupByLibrary.simpleMessage("ルール"),
    "diagRuleAdded": m16,
    "diagRuleAddedUntilUpdate": m17,
    "diagRuleFailed": m18,
    "diagRuleFor": m19,
    "diagRuleMaybe": m20,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "ルールがコアの設定に入りませんでした。プロファイルの上書きスクリプトが除外しています。",
    ),
    "diagRuleShadowed": m21,
    "diagSearchConnections": MessageLookupByLibrary.simpleMessage("アドレスまたはアプリ"),
    "diagSearchDns": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "diagSearchLogs": MessageLookupByLibrary.simpleMessage("ログ内のテキスト"),
    "diagServerAddress": MessageLookupByLibrary.simpleMessage(
      "これは VPN サーバーのアドレスです。このルールは接続を切断します。",
    ),
    "diagSortSpeed": MessageLookupByLibrary.simpleMessage("速度順"),
    "diagSortTime": MessageLookupByLibrary.simpleMessage("時間順"),
    "diagSortTooltip": m22,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("トラフィック順"),
    "diagStartedOn": m23,
    "diagStartedToday": m24,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("このアドレス"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("新しい記録へ"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("トラフィック"),
    "diagUndoFailed": m25,
    "diagVpnOff": MessageLookupByLibrary.simpleMessage("VPN はオフです"),
    "diagnostics": MessageLookupByLibrary.simpleMessage("診断"),
    "direct": MessageLookupByLibrary.simpleMessage("ダイレクト"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責事項"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint は GNU GPL-3.0 の下で提供されるオープンソースソフトウェアであり、無保証で提供されます。適用される法令の遵守は利用者の責任となります。",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("切断済み"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNSハイジャッキング"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("上書きするキー"),
    "dnsSourceAppFallback": MessageLookupByLibrary.simpleMessage(
      "プロファイルに DNS がないため、以下の設定が適用されます",
    ),
    "dnsSourceAppOverride": MessageLookupByLibrary.simpleMessage(
      "下で選んだ DNS キーがプロファイルを上書きします",
    ),
    "dnsSourceProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルが独自の DNS を持っています。下で選んだキーを適用するにはオンにしてください",
    ),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("通過させますか？"),
    "download": MessageLookupByLibrary.simpleMessage("ダウンロード"),
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("アプリより優先"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("条件を追加"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("比較する項目"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("許可"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage("アプリ名またはパッケージ"),
    "edAAppRouted": m26,
    "edAAppliesAtOnce": MessageLookupByLibrary.simpleMessage(
      "すぐに適用されます。下の通知から元に戻せます。",
    ),
    "edAApps": MessageLookupByLibrary.simpleMessage("アプリ"),
    "edAAppsHiddenText": MessageLookupByLibrary.simpleMessage(
      "スマートフォンが一部のアプリを Flint から隠しています。すべて表示するにはインストール済みアプリの一覧を許可してください。",
    ),
    "edAAppsHiddenTitle": MessageLookupByLibrary.simpleMessage("一部のアプリが非表示です"),
    "edAAppsMenu": MessageLookupByLibrary.simpleMessage("その他: システムアプリ、リセット"),
    "edAAppsRerouted": m27,
    "edAAppsSummary": m28,
    "edAAutoUpdate": MessageLookupByLibrary.simpleMessage("自動で更新"),
    "edAAutoUpdateOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "edABothText": MessageLookupByLibrary.simpleMessage(
      "プロファイルに「これだけ」と「これ以外」の両方があります。除外分を除いた「これだけ」として動作します。編集するには修正してください。",
    ),
    "edABothTitle": MessageLookupByLibrary.simpleMessage("両方のアプリリストが設定されています"),
    "edAChangeInApps": MessageLookupByLibrary.simpleMessage("「アプリ」で変更"),
    "edAChanged": MessageLookupByLibrary.simpleMessage("変更済み"),
    "edACmpDomain": MessageLookupByLibrary.simpleMessage("このドメインのみ"),
    "edACmpKeyword": MessageLookupByLibrary.simpleMessage("語を含む"),
    "edACmpRegex": MessageLookupByLibrary.simpleMessage("正規表現"),
    "edACmpSuffix": MessageLookupByLibrary.simpleMessage("サブドメインを含む"),
    "edACompareAs": MessageLookupByLibrary.simpleMessage("アドレスの比較方法"),
    "edACreate": MessageLookupByLibrary.simpleMessage("作成"),
    "edACustomInterval": MessageLookupByLibrary.simpleMessage("別の間隔…"),
    "edADeleteRule": MessageLookupByLibrary.simpleMessage("ルールを削除"),
    "edADeleteScenario": MessageLookupByLibrary.simpleMessage("シナリオを削除"),
    "edADeleteScenarioText": m29,
    "edADiscardText": MessageLookupByLibrary.simpleMessage(
      "ルールが未完成のため保存できません。",
    ),
    "edADiscardTitle": MessageLookupByLibrary.simpleMessage("保存せずに閉じますか？"),
    "edADropConditions": MessageLookupByLibrary.simpleMessage("ポートとネットワークを外す"),
    "edAEditorSubtitleFile": MessageLookupByLibrary.simpleMessage(
      "プロファイル · ローカルファイル",
    ),
    "edAEditorSubtitleUrl": MessageLookupByLibrary.simpleMessage(
      "プロファイル · サブスクリプションリンク",
    ),
    "edAEvery6Hours": MessageLookupByLibrary.simpleMessage("6 時間ごと"),
    "edAEveryDay": MessageLookupByLibrary.simpleMessage("1 日 1 回"),
    "edAEveryHour": MessageLookupByLibrary.simpleMessage("1 時間ごと"),
    "edAEveryMinutes": m30,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("週 1 回"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage("その他すべて"),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage("メインのルールへ"),
    "edAFile": MessageLookupByLibrary.simpleMessage("ファイル"),
    "edAFileChanged": m31,
    "edAFix": MessageLookupByLibrary.simpleMessage("修正"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage(
      "ルールのカテゴリまたは国がジオデータベースにありません",
    ),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("OK"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("グループ"),
    "edAGroupsCount": m32,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("このドメインのみ"),
    "edAHelpKeyword": m33,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("サブドメインを含む"),
    "edAHelpSuffixKnown": m34,
    "edAIfNothingMatched": MessageLookupByLibrary.simpleMessage("何も一致しない場合"),
    "edAKeepFileText": MessageLookupByLibrary.simpleMessage(
      "オフにしないと、次のサブスクリプション更新でこのファイルが置き換えられます。",
    ),
    "edAKeepFileTitle": MessageLookupByLibrary.simpleMessage("自動更新をオフにしますか？"),
    "edAListDomains": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "edAListInRules": MessageLookupByLibrary.simpleMessage("ルール"),
    "edAListIps": MessageLookupByLibrary.simpleMessage("IP"),
    "edAListMixed": MessageLookupByLibrary.simpleMessage("混合"),
    "edAListOwnLink": MessageLookupByLibrary.simpleMessage("独自リンク"),
    "edAListPasted": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "edAListUsedIn": m35,
    "edAListsCount": m36,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "リストはリンクから取得するドメインや IP の集まりです。ルールでは「リストから」で使います。",
    ),
    "edALoadFailed": m37,
    "edAMatchWhen": MessageLookupByLibrary.simpleMessage("一致する条件"),
    "edAMinutes": MessageLookupByLibrary.simpleMessage("分"),
    "edAModeAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "edAModeAllHint": MessageLookupByLibrary.simpleMessage(
      "すべてのアプリが VPN を通ります。",
    ),
    "edAModeExcept": MessageLookupByLibrary.simpleMessage("除外"),
    "edAModeExceptHint": MessageLookupByLibrary.simpleMessage(
      "選択したアプリ以外はすべて VPN を通ります。",
    ),
    "edAModeSelected": MessageLookupByLibrary.simpleMessage("選択"),
    "edAModeSelectedHint": MessageLookupByLibrary.simpleMessage(
      "選択したアプリだけが VPN を通り、その他は通りません。",
    ),
    "edAModeSwitched": m38,
    "edAMore": MessageLookupByLibrary.simpleMessage("詳細"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("詳細条件"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage("ポート、ネットワーク、比較方法"),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage("上書き、YAML、エクスポート"),
    "edANamesMore": m39,
    "edANamesTwo": m40,
    "edANetAny": MessageLookupByLibrary.simpleMessage("任意"),
    "edANeverUpdated": MessageLookupByLibrary.simpleMessage("まだ更新されていません"),
    "edANewList": MessageLookupByLibrary.simpleMessage("新しいリスト"),
    "edANewRule": MessageLookupByLibrary.simpleMessage("新しいルール"),
    "edANewScenario": MessageLookupByLibrary.simpleMessage("新しいシナリオ"),
    "edANoApps": MessageLookupByLibrary.simpleMessage("アプリが見つかりません"),
    "edANoLists": MessageLookupByLibrary.simpleMessage(
      "プロファイルにリストがありません。「リスト」タブで追加してください。",
    ),
    "edANoLists2": MessageLookupByLibrary.simpleMessage("まだリストはありません"),
    "edANoResolve": MessageLookupByLibrary.simpleMessage("IP のみで判定"),
    "edANoResolveHint": MessageLookupByLibrary.simpleMessage("ドメインの IP を調べない"),
    "edANoRules": MessageLookupByLibrary.simpleMessage("まだルールはありません"),
    "edANoRulesText": MessageLookupByLibrary.simpleMessage(
      "すべて「その他すべて」の行き先へ送られます。",
    ),
    "edANoScenarioForCombined": MessageLookupByLibrary.simpleMessage(
      "複合ルールはシナリオに送れません",
    ),
    "edANoScenarios": MessageLookupByLibrary.simpleMessage("まだシナリオはありません"),
    "edANobodyUses": MessageLookupByLibrary.simpleMessage("どのアプリも使用していません"),
    "edANodes": MessageLookupByLibrary.simpleMessage("ノード"),
    "edANodesCount": m41,
    "edANotFound": MessageLookupByLibrary.simpleMessage("このプロファイルはもうありません"),
    "edANotUsed": MessageLookupByLibrary.simpleMessage("未使用"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage("見つかりません"),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("すべての条件"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("どれも該当しない"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("いずれかの条件"),
    "edAOtherType": MessageLookupByLibrary.simpleMessage("別の種類…"),
    "edAOverride": MessageLookupByLibrary.simpleMessage("上書き"),
    "edAPickApp": MessageLookupByLibrary.simpleMessage("アプリを選択"),
    "edAPickCategory": MessageLookupByLibrary.simpleMessage("カテゴリを選択"),
    "edAPickCountry": MessageLookupByLibrary.simpleMessage("国を選択"),
    "edAPortAny": MessageLookupByLibrary.simpleMessage("任意"),
    "edAPortInvalid": MessageLookupByLibrary.simpleMessage("1〜65535"),
    "edAPresetAdded": m42,
    "edAPresetLan": MessageLookupByLibrary.simpleMessage("ローカルネットワーク"),
    "edAPresetQuic": MessageLookupByLibrary.simpleMessage("QUIC、STUN、DoT"),
    "edAPresetSystem": MessageLookupByLibrary.simpleMessage("システムサービス"),
    "edAPresetTorrent": MessageLookupByLibrary.simpleMessage("BitTorrent"),
    "edAPresets": MessageLookupByLibrary.simpleMessage("既製"),
    "edAProfileName": MessageLookupByLibrary.simpleMessage("プロファイル名"),
    "edARename": MessageLookupByLibrary.simpleMessage("名前を変更"),
    "edAReplaceFile": MessageLookupByLibrary.simpleMessage("ファイルを置き換え"),
    "edAResetApps": MessageLookupByLibrary.simpleMessage("リセット"),
    "edAResetAppsConfirm": MessageLookupByLibrary.simpleMessage(
      "すべてのアプリがモードの設定に戻ります。",
    ),
    "edARouteBlock": MessageLookupByLibrary.simpleMessage("ブロック"),
    "edARouteBlockHint": MessageLookupByLibrary.simpleMessage(
      "アプリはネットワークに接続できません",
    ),
    "edARouteByRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "edARouteByRulesHint": MessageLookupByLibrary.simpleMessage(
      "ルールと「その他すべて」に従います",
    ),
    "edARouteDirectHint": MessageLookupByLibrary.simpleMessage("トンネルを使わず直接"),
    "edARouteDirectly": MessageLookupByLibrary.simpleMessage("直接"),
    "edARouteDirectlyHint": m43,
    "edARouteGroupHint": MessageLookupByLibrary.simpleMessage(
      "プロファイルのこのグループ経由",
    ),
    "edARouteSheetCrumb": MessageLookupByLibrary.simpleMessage("アプリの通信の行き先"),
    "edARouteVpnHint": MessageLookupByLibrary.simpleMessage(
      "アプリの通信をすべてサーバー経由に",
    ),
    "edARuleAdded": MessageLookupByLibrary.simpleMessage("ルールを追加しました"),
    "edARuleDeleted": MessageLookupByLibrary.simpleMessage("ルールを削除しました"),
    "edARuleMoved": MessageLookupByLibrary.simpleMessage("ルールを移動しました"),
    "edARuleRouted": m44,
    "edARules": MessageLookupByLibrary.simpleMessage("ルール"),
    "edARulesCount": m45,
    "edARulesHint": MessageLookupByLibrary.simpleMessage(
      "上から順に、最初に一致するまで確認されます。",
    ),
    "edASaveFailed": m46,
    "edAScenarioGoes": m47,
    "edAScenarioInUse": m48,
    "edAScenarioMenu": MessageLookupByLibrary.simpleMessage("その他: 名前を変更、削除"),
    "edAScenarioName": MessageLookupByLibrary.simpleMessage("シナリオ名"),
    "edAScenarioRulesHint": m49,
    "edAScenarioSubtitle": m50,
    "edAScenariosCount": m51,
    "edAScenariosHint": MessageLookupByLibrary.simpleMessage(
      "シナリオは独自のルールの集まりです。アプリやルールの「行き先」として指定します。",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("検索"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("アプリを検索"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("ルールを検索"),
    "edASegLists": MessageLookupByLibrary.simpleMessage("リスト"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("シナリオ"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("システムアプリを表示"),
    "edASpareMatch": m52,
    "edASpareMatchHint": m53,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("アドレス"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("リストから"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("サブスクリプション"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage("サブスクリプションリンク"),
    "edASubscriptionsCount": m54,
    "edASwitch": MessageLookupByLibrary.simpleMessage("切り替え"),
    "edATurnOff": MessageLookupByLibrary.simpleMessage("オフにする"),
    "edATypeApp": MessageLookupByLibrary.simpleMessage("アプリ"),
    "edATypeAppPath": MessageLookupByLibrary.simpleMessage("アプリのパス"),
    "edATypeAppPathRegex": MessageLookupByLibrary.simpleMessage("正規表現のアプリのパス"),
    "edATypeAppPathWildcard": MessageLookupByLibrary.simpleMessage(
      "マスクで指定したアプリのパス",
    ),
    "edATypeAppRegex": MessageLookupByLibrary.simpleMessage("正規表現のアプリ"),
    "edATypeAppWildcard": MessageLookupByLibrary.simpleMessage("マスクで指定したアプリ"),
    "edATypeAsn": MessageLookupByLibrary.simpleMessage("ネットワーク事業者 (ASN)"),
    "edATypeChip": MessageLookupByLibrary.simpleMessage("種類"),
    "edATypeComposite": MessageLookupByLibrary.simpleMessage("複合"),
    "edATypeCountry": MessageLookupByLibrary.simpleMessage("国"),
    "edATypeDomain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "edATypeGeosite": MessageLookupByLibrary.simpleMessage("ジオカテゴリ"),
    "edATypeIp": MessageLookupByLibrary.simpleMessage("IP 範囲"),
    "edATypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP サフィックス"),
    "edATypeKeyword": MessageLookupByLibrary.simpleMessage("アドレス内の語"),
    "edATypeList": MessageLookupByLibrary.simpleMessage("リスト"),
    "edATypeNetwork": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "edATypeOther": MessageLookupByLibrary.simpleMessage("ルール"),
    "edATypePort": MessageLookupByLibrary.simpleMessage("ポート"),
    "edATypeRegex": MessageLookupByLibrary.simpleMessage("正規表現のアドレス"),
    "edATypeSrcAsn": MessageLookupByLibrary.simpleMessage("送信元事業者 (ASN)"),
    "edATypeSrcCountry": MessageLookupByLibrary.simpleMessage("送信元の国"),
    "edATypeSrcIp": MessageLookupByLibrary.simpleMessage("送信元 IP"),
    "edATypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage("送信元 IP サフィックス"),
    "edATypeSrcPort": MessageLookupByLibrary.simpleMessage("送信元ポート"),
    "edATypeSuffix": MessageLookupByLibrary.simpleMessage("ドメインとサブドメイン"),
    "edATypeUid": MessageLookupByLibrary.simpleMessage("ユーザー ID (UID)"),
    "edATypeWildcard": MessageLookupByLibrary.simpleMessage("マスクで指定したドメイン"),
    "edAUpdateFailed": m55,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("今すぐ更新"),
    "edAUpdatedAgo": m56,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("リンクではありません"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "更新するとシナリオ、リスト、グループは置き換えられ、アプリのルートは残ります。残したいルールは「詳細 → 上書き」に追加してください。",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションは一部の編集を置き換えます",
    ),
    "edAUsedBy": m57,
    "edAUsedByTitle": m58,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage(
      "アドレス、IP、国、アプリのいずれでもありません",
    ),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage("アドレス、IP、国、またはアプリ"),
    "edAValueNotType": m59,
    "edAWhat": MessageLookupByLibrary.simpleMessage("対象"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(" · 入力から判断、変更可"),
    "edAWhere": MessageLookupByLibrary.simpleMessage("行き先"),
    "edit": MessageLookupByLibrary.simpleMessage("編集"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("グローバルルールを編集"),
    "editRule": MessageLookupByLibrary.simpleMessage("ルールを編集"),
    "emptyTip": m60,
    "en": MessageLookupByLibrary.simpleMessage("英語"),
    "engine": MessageLookupByLibrary.simpleMessage("エンジン"),
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポート成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("エクスプレッシブ"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("外部取得"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("ハイファイデリティー"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("プロファイルを直接アップロード"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検出"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage("すべての接続"),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage(
      "ルールで必要な場合のみ",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "コアを強制再起動してもよろしいですか？",
    ),
    "forkOf": m61,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("フルーツサラダ"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低メモリモード"),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "go": MessageLookupByLibrary.simpleMessage("移動"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("スクリプト設定に移動"),
    "groupNow": MessageLookupByLibrary.simpleMessage("現在"),
    "groupOpen": m62,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "homeActive": MessageLookupByLibrary.simpleMessage("有効"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("追加"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("リンクで追加"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("プロファイルを追加中…"),
    "homeAgoDays": m63,
    "homeAgoHours": m64,
    "homeAgoJustNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "homeAgoMinutes": m65,
    "homeAllServers": MessageLookupByLibrary.simpleMessage("すべてのサーバー"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("許可"),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage(
      "プロファイルが時間内に適用されませんでした",
    ),
    "homeApplying": MessageLookupByLibrary.simpleMessage("適用中…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("適用中…"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage("接続をキャンセル"),
    "homeCheckFailedText": m66,
    "homeCheckFailedTitle": MessageLookupByLibrary.simpleMessage(
      "VPN経由でインターネットが使えません",
    ),
    "homeCheckingFirst": MessageLookupByLibrary.simpleMessage("確認中…"),
    "homeCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "インターネットを確認中…",
    ),
    "homeClipboardHasLink": MessageLookupByLibrary.simpleMessage(
      "クリップボードにリンクがあります",
    ),
    "homeClipboardNote": MessageLookupByLibrary.simpleMessage(
      "クリップボードはこの画面が開いている間だけ読み取られます。",
    ),
    "homeClipboardText": MessageLookupByLibrary.simpleMessage("プロファイルのテキスト"),
    "homeConnectManual": MessageLookupByLibrary.simpleMessage(
      "ネットワークが変わるまで手動でオン",
    ),
    "homeConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "homeConnecting": MessageLookupByLibrary.simpleMessage("接続中…"),
    "homeCopyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "homeCoreDownloaded": m67,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage("コアが起動しませんでした"),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("コア"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage("内蔵に戻す"),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("再起動"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "homeDeleteActiveText": m68,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "最後のプロファイルです: VPNはオフになります。",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "プロファイルとそのファイルは完全に削除されます。",
    ),
    "homeDeleteTitle": m69,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("診断"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("ドラッグ"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("空のプロファイル"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage(
      "ノードとルールを自分で作る",
    ),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("新しいプロファイル"),
    "homeErrCheckText": m70,
    "homeErrCheckTextPort": m71,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage("サーバーが応答しません"),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage("リンクを認識できません"),
    "homeErrNoReplyText": MessageLookupByLibrary.simpleMessage(
      "コアが再び応答したら再試行してください。",
    ),
    "homeErrNoReplyTitle": MessageLookupByLibrary.simpleMessage(
      "コアが応答しません — プロファイルは保存済み",
    ),
    "homeErrPermText": MessageLookupByLibrary.simpleMessage(
      "プロファイルは保存済みです。FlintにVPN接続の作成を許可してください。",
    ),
    "homeErrPermTitle": MessageLookupByLibrary.simpleMessage(
      "AndroidがVPNを許可しませんでした",
    ),
    "homeExport": MessageLookupByLibrary.simpleMessage("エクスポート"),
    "homeExported": MessageLookupByLibrary.simpleMessage("プロファイルを保存しました"),
    "homeFile": MessageLookupByLibrary.simpleMessage("ファイル"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage("端末のYAMLプロファイル"),
    "homeFirstConnect": m72,
    "homeGroupAuto": MessageLookupByLibrary.simpleMessage("自動"),
    "homeGroupBalance": MessageLookupByLibrary.simpleMessage("負荷分散"),
    "homeGroupFallback": MessageLookupByLibrary.simpleMessage("フォールバック"),
    "homeGroupManual": MessageLookupByLibrary.simpleMessage("手動"),
    "homeGroupRelay": MessageLookupByLibrary.simpleMessage("チェーン"),
    "homeGroupSection": m73,
    "homeGroups": m74,
    "homeLater": MessageLookupByLibrary.simpleMessage("後で"),
    "homeLink": MessageLookupByLibrary.simpleMessage("リンク"),
    "homeLinkCopied": MessageLookupByLibrary.simpleMessage("リンクをコピーしました"),
    "homeLinkField": MessageLookupByLibrary.simpleMessage(
      "リンクまたはサブスクリプションのアドレス",
    ),
    "homeLinkFieldHint": MessageLookupByLibrary.simpleMessage(
      "vless://, https://…",
    ),
    "homeLinkHint": MessageLookupByLibrary.simpleMessage("サブスクリプションのアドレスを入力"),
    "homeLinkInvalid": MessageLookupByLibrary.simpleMessage(
      "ここにリンクやプロファイルが見つかりません",
    ),
    "homeManualProfile": MessageLookupByLibrary.simpleMessage("手動で選んだプロファイル: "),
    "homeManualTitle": MessageLookupByLibrary.simpleMessage("ネットワークが変わるまで手動"),
    "homeManualVpnOff": MessageLookupByLibrary.simpleMessage("ルールに反してVPNオフ: "),
    "homeManualVpnOn": MessageLookupByLibrary.simpleMessage("ルールに反してVPNオン: "),
    "homeModeDirect": MessageLookupByLibrary.simpleMessage("プロキシなし"),
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage("直接接続、トンネルは維持"),
    "homeModeGlobal": MessageLookupByLibrary.simpleMessage("すべてプロキシ経由"),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage("選んだノード経由"),
    "homeModeRule": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "homeModeRuleHint": MessageLookupByLibrary.simpleMessage("プロファイルの設定どおり"),
    "homeMoveDown": MessageLookupByLibrary.simpleMessage("下へ移動"),
    "homeMoveUp": MessageLookupByLibrary.simpleMessage("上へ移動"),
    "homeNetworkCellular": MessageLookupByLibrary.simpleMessage("モバイルデータ"),
    "homeNetworkEthernet": MessageLookupByLibrary.simpleMessage("イーサネット"),
    "homeNetworkNone": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "homeNetworkWifi": m75,
    "homeNetworkWifiUnnamed": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "homeNoGroups": MessageLookupByLibrary.simpleMessage(
      "プロファイルが読み込まれるとグループが表示されます",
    ),
    "homeNoGroupsToPick": MessageLookupByLibrary.simpleMessage("選べるグループがありません"),
    "homeNoInternet": MessageLookupByLibrary.simpleMessage("インターネットなし"),
    "homeNoServersNotice": MessageLookupByLibrary.simpleMessage(
      "プロファイルにサーバーがありません — 通信はルールに従って直接送られます",
    ),
    "homeNodes": m76,
    "homeOff": MessageLookupByLibrary.simpleMessage("切断中"),
    "homeOnboardText": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションまたはサーバーのリンク。形式はFlintが判断します。",
    ),
    "homeOnboardTitle": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "homeOpenDiagnostics": MessageLookupByLibrary.simpleMessage("診断を開く"),
    "homeOtherLink": MessageLookupByLibrary.simpleMessage("別のリンク"),
    "homeOtherWays": MessageLookupByLibrary.simpleMessage("または別の方法で"),
    "homePasteAndConnect": MessageLookupByLibrary.simpleMessage("貼り付けて接続"),
    "homePasteClipboard": MessageLookupByLibrary.simpleMessage("クリップボードから貼り付け"),
    "homePortOnlyLink": MessageLookupByLibrary.simpleMessage(
      "VPNオフ · 「ポートのみ」モード",
    ),
    "homePortWorks": m77,
    "homeProfileActions": m78,
    "homeProfileRefused": m79,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QRコード"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("カメラでスキャン"),
    "homeQuota": m80,
    "homeQuotaUntil": m81,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("復元中…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage(
      "トンネルが切れたため再接続しています",
    ),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage("自動に戻す"),
    "homeRetry": MessageLookupByLibrary.simpleMessage("再試行"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("ルート"),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage("ネットワークルールでオフ: "),
    "homeServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "homeStepDone": MessageLookupByLibrary.simpleMessage("完了"),
    "homeStepFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "homeStepGranted": MessageLookupByLibrary.simpleMessage("許可済み"),
    "homeStepInternet": MessageLookupByLibrary.simpleMessage("VPN経由のインターネット"),
    "homeStepInternetProxy": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由のインターネット",
    ),
    "homeStepLink": MessageLookupByLibrary.simpleMessage("リンクを認識"),
    "homeStepLinkFailed": MessageLookupByLibrary.simpleMessage("認識できません"),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("応答なし"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("サーバーなし"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("未適用"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("未許可"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("不要"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage("Androidの許可"),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("ポートのみ"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("実行中"),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("トンネル"),
    "homeStepTunnelUp": MessageLookupByLibrary.simpleMessage("稼働中"),
    "homeStepWaiting": MessageLookupByLibrary.simpleMessage("待機中"),
    "homeStopPort": MessageLookupByLibrary.simpleMessage("プロキシポートを停止"),
    "homeTapManual": MessageLookupByLibrary.simpleMessage(
      "タップするとネットワークが変わるまでオンにします",
    ),
    "homeTapToConnect": MessageLookupByLibrary.simpleMessage("タップして接続"),
    "homeTunnelOnFor": m82,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("すべて更新"),
    "homeUpdateFailed": m83,
    "homeUpdatedAgo": m84,
    "homeUpdatedAgoTitle": m85,
    "homeVerified": MessageLookupByLibrary.simpleMessage("VPN経由で確認済み"),
    "homeWaitingConsent": MessageLookupByLibrary.simpleMessage(
      "Androidの許可を待っています",
    ),
    "homeWaitingConsentHint": MessageLookupByLibrary.simpleMessage(
      "AndroidのウィンドウでVPN接続を許可してください",
    ),
    "homeYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "host": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hosts": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hoursAgo": m86,
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "バックアップにWebDAVの認証情報を含める",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("長期有効"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("イントラネットIP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage("無効なバックアップファイル"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IPアドレス"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("不正利用報告あり"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("フラグ"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("組織"),
    "ipQualityCheck": MessageLookupByLibrary.simpleMessage("IP品質チェック"),
    "ipQualityCheckAction": MessageLookupByLibrary.simpleMessage("チェック"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "すべてのサービスが応答しませんでした",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("良好"),
    "ipQualityIntro": m87,
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("品質"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("普通"),
    "ipQualityResult": MessageLookupByLibrary.simpleMessage("結果"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("再試行"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("リスクあり"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("サービス"),
    "ipSourceFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage("IPが一致しません"),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("種別を取得できません"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("リクエスト制限超過"),
    "ipType": MessageLookupByLibrary.simpleMessage("種別"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("法人用"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("ホスティング"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("モバイル"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("住宅用"),
    "ipv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "ja": MessageLookupByLibrary.simpleMessage("日本語"),
    "justNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("測定中"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("遅延をテスト"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("ms"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage("遅延は未測定"),
    "layout": MessageLookupByLibrary.simpleMessage("レイアウト"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage("法務と免責事項"),
    "libBundled": MessageLookupByLibrary.simpleMessage("同梱（デフォルト）"),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("同梱"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("同梱"),
    "libDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("非対応(古いコア)"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("インストール済み"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("リリースの読み込みに失敗しました"),
    "libLoadFailed": m88,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("アプリの更新が必要です"),
    "libNotAttached": m89,
    "libRunning": MessageLookupByLibrary.simpleMessage("動作中"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("特定できません"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "切り替えるとエンジンが再読み込みされ、現在の接続が切断されます。続行しますか？",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage("コアバージョンを切り替え"),
    "libUse": MessageLookupByLibrary.simpleMessage("使用"),
    "license": MessageLookupByLibrary.simpleMessage("ライセンス"),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "list": MessageLookupByLibrary.simpleMessage("リスト"),
    "listen": MessageLookupByLibrary.simpleMessage("リスン"),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "Wi-Fiネットワーク名を取得するため、Androidは位置情報の権限を必要とします。SSIDの読み取りにのみ使用し、座標は保存しません。",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage("位置情報の権限"),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "権限はありますが、端末の位置情報がオフです。Wi-Fiネットワーク名を読み取れるよう、システム設定で位置情報をオンにしてください。",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("これはメッセージです。"),
    "min": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了せずに最小化"),
    "minutesAgo": m90,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合ポート"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "monthsAgo": m91,
    "more": MessageLookupByLibrary.simpleMessage("詳細"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "nameserver": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("ネームサーバーポリシー"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("ネットワーク検出"),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "ネットワーク例外、接続を確認してもう一度お試しください",
    ),
    "networkRulesConditionAnyCellular": MessageLookupByLibrary.simpleMessage(
      "モバイル通信",
    ),
    "networkRulesConditionAnyEthernet": MessageLookupByLibrary.simpleMessage(
      "イーサネット",
    ),
    "networkRulesConditionAnyWifi": MessageLookupByLibrary.simpleMessage(
      "任意のWi-Fi",
    ),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "このルールを削除しますか?",
    ),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage("ネットワークルール"),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("ネットワーク速度"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("ニュートラル"),
    "noData": MessageLookupByLibrary.simpleMessage("データなし"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "noProxy": MessageLookupByLibrary.simpleMessage("利用可能なプロキシがありません"),
    "noResolve": MessageLookupByLibrary.simpleMessage("IPを解決しない"),
    "none": MessageLookupByLibrary.simpleMessage("なし"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "現在のプロキシグループは選択できません",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルがありません。追加してください",
    ),
    "nullTip": m92,
    "openSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "override": MessageLookupByLibrary.simpleMessage("上書き"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNS上書き"),
    "overrideMode": MessageLookupByLibrary.simpleMessage("上書きモード"),
    "overrideScript": MessageLookupByLibrary.simpleMessage("上書きスクリプト"),
    "palette": MessageLookupByLibrary.simpleMessage("パレット"),
    "password": MessageLookupByLibrary.simpleMessage("パスワード"),
    "paste": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("未適用の変更があります"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("許可"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("今はしない"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage("権限が必要です"),
    "pinAction": MessageLookupByLibrary.simpleMessage("固定"),
    "pinNowVia": m93,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("自動に戻す"),
    "pinnedNode": m94,
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("接続"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("切断"),
    "preferH3": MessageLookupByLibrary.simpleMessage("H3を優先"),
    "preview": MessageLookupByLibrary.simpleMessage("プレビュー"),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileGroupCount": m95,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されました。自動更新を無効化しますか？",
    ),
    "profileNodeCount": m96,
    "profiles": MessageLookupByLibrary.simpleMessage("プロファイル一覧"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイルの並び替え"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("キャッシュの削除"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "QRコードは読み取れましたが、サブスクリプション・リンク・設定のいずれでもありません",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage(
      "画像からQRコードを検出できませんでした",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QRコード"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("QRコードをスキャンしてプロファイルを取得"),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("取り込み済み"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage(
      "貼り付けた内容にサーバーが見つかりません",
    ),
    "quickStartPasteHint": MessageLookupByLibrary.simpleMessage(
      "プロバイダーから届いたリンク、QR、コードを貼り付けてください",
    ),
    "quickStartPasteKey": MessageLookupByLibrary.simpleMessage("キーを貼り付け"),
    "quickTileAdded": MessageLookupByLibrary.simpleMessage("タイルを追加しました"),
    "quickTileCollapsePanel": MessageLookupByLibrary.simpleMessage(
      "タップ後にクイック設定パネルを閉じる",
    ),
    "quickTileCollapsePanelDesc": MessageLookupByLibrary.simpleMessage(
      "オフにすると、パネルを閉じずにタイルを切り替えられます",
    ),
    "quickTileDesc": MessageLookupByLibrary.simpleMessage(
      "ライトの隣に Flint の切り替えを追加",
    ),
    "quickTileManual": MessageLookupByLibrary.simpleMessage(
      "クイック設定の編集から追加してください。通知シェードを最後まで開き、鉛筆をタップして Flint をドラッグします",
    ),
    "quickTileNotAdded": MessageLookupByLibrary.simpleMessage("タイルは追加されませんでした"),
    "quickTileTitle": MessageLookupByLibrary.simpleMessage("クイック設定タイル"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("レインボー"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redirポート"),
    "redo": MessageLookupByLibrary.simpleMessage("やり直す"),
    "refresh": MessageLookupByLibrary.simpleMessage("更新"),
    "releases": MessageLookupByLibrary.simpleMessage("Releases"),
    "remote": MessageLookupByLibrary.simpleMessage("リモート"),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage("デフォルトに戻しますか？"),
    "resetTip": MessageLookupByLibrary.simpleMessage("リセットを確定"),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage("CPU 時間"),
    "resourceUsageSinceBoot": MessageLookupByLibrary.simpleMessage("端末の起動以降"),
    "resourceUsageSinceConnect": MessageLookupByLibrary.simpleMessage(
      "今回の接続以降",
    ),
    "resourceUsageTitle": MessageLookupByLibrary.simpleMessage("リソース使用状況"),
    "resourceUsageTraffic": MessageLookupByLibrary.simpleMessage("通信量"),
    "resourceUsageTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi とモバイル、システムが計上した値",
    ),
    "resourceUsageUnavailable": MessageLookupByLibrary.simpleMessage(
      "システムからこのアプリの使用状況データが返りませんでした。",
    ),
    "resourceUsageWakeLock": MessageLookupByLibrary.simpleMessage("ウェイクロック"),
    "resourceUsageWakeLockDesc": MessageLookupByLibrary.simpleMessage(
      "画面点灯中のみ保持し、Doze では解放されます",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage("計測期間"),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "このレポートが対象とするバッテリー駆動時間",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("リソース"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルール尊重"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("コアを再起動してもよろしいですか？"),
    "restore": MessageLookupByLibrary.simpleMessage("復元"),
    "restoreException": MessageLookupByLibrary.simpleMessage("復元例外"),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("復元ストラテジー"),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage("互換"),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage("上書き"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("ルートアドレス"),
    "routeBlock": MessageLookupByLibrary.simpleMessage("ブロック"),
    "routeDirect": MessageLookupByLibrary.simpleMessage("VPN を経由しない"),
    "routeMode": MessageLookupByLibrary.simpleMessage("ルートモード"),
    "routeMode_bypassPrivate": MessageLookupByLibrary.simpleMessage(
      "プライベートルートをバイパス",
    ),
    "routeMode_config": MessageLookupByLibrary.simpleMessage("設定を使用"),
    "routeViaVpn": MessageLookupByLibrary.simpleMessage("VPN 経由"),
    "routingAddList": MessageLookupByLibrary.simpleMessage("リストを追加"),
    "routingAddServer": MessageLookupByLibrary.simpleMessage("サーバーを追加"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage("変更を適用できませんでした"),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage("混合ルール"),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage("IP 範囲"),
    "routingCreateGroup": MessageLookupByLibrary.simpleMessage("グループを作成"),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "削除できません：まだ使用中です。先に参照を外してください。",
    ),
    "routingEditGroup": MessageLookupByLibrary.simpleMessage("グループを編集"),
    "routingEditProxy": MessageLookupByLibrary.simpleMessage("サーバーを編集"),
    "routingGroupAuto": MessageLookupByLibrary.simpleMessage("自動（最速）"),
    "routingGroupBehavior": MessageLookupByLibrary.simpleMessage("モード"),
    "routingGroupFailover": MessageLookupByLibrary.simpleMessage("フェイルオーバー"),
    "routingGroupFilter": MessageLookupByLibrary.simpleMessage("フィルター（正規表現）"),
    "routingGroupFilterHint": MessageLookupByLibrary.simpleMessage(
      "例: main|premium",
    ),
    "routingGroupHidden": MessageLookupByLibrary.simpleMessage("非表示"),
    "routingGroupInterval": MessageLookupByLibrary.simpleMessage("テスト間隔（秒）"),
    "routingGroupLazy": MessageLookupByLibrary.simpleMessage("遅延テスト"),
    "routingGroupManual": MessageLookupByLibrary.simpleMessage("手動選択"),
    "routingGroupNameHint": MessageLookupByLibrary.simpleMessage("グループ名"),
    "routingGroupSource": MessageLookupByLibrary.simpleMessage("ソース"),
    "routingGroupSourceServers": MessageLookupByLibrary.simpleMessage(
      "サーバーを選択",
    ),
    "routingGroupSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションから",
    ),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage("ヘルスチェック URL"),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage("許容差 (ms)"),
    "routingGroupVia": m97,
    "routingGroups": MessageLookupByLibrary.simpleMessage("グループ"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage("リンクを読めませんでした"),
    "routingListName": MessageLookupByLibrary.simpleMessage("リスト名"),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "モードを切り替えますか？",
    ),
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("グループがありません"),
    "routingNoServers": MessageLookupByLibrary.simpleMessage("サーバーがありません"),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage("1行に1ドメイン"),
    "routingProxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "この高度なグループは YAML で編集してください",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage("ルーティングルール"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage("サーバーを追加しました"),
    "routingServerCount": m98,
    "routingServerHint": MessageLookupByLibrary.simpleMessage(
      "リンクかサブスクリプションURLを貼り付け",
    ),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "非対応の種類のノードは一部スキップされました",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("国から"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("リンクから"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage("ドメインを貼り付け"),
    "routingSubscription": MessageLookupByLibrary.simpleMessage("サブスクリプション"),
    "routingSubscriptionAdded": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを追加しました",
    ),
    "routingSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション URL",
    ),
    "routingSwitchBodyAll": MessageLookupByLibrary.simpleMessage(
      "すべてのアプリが VPN を経由します（例外なし）。切り替え時に接続が一瞬途切れます。",
    ),
    "routingSwitchBodyAllExcept": MessageLookupByLibrary.simpleMessage(
      "選択したアプリ以外のすべてが VPN を経由します。切り替え時に接続が一瞬途切れます。",
    ),
    "routingSwitchBodyOnlySelected": MessageLookupByLibrary.simpleMessage(
      "選択したアプリだけが VPN を経由し、ほかは直接接続します。切り替え時に接続が一瞬途切れます。",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("ロシア語"),
    "rule": MessageLookupByLibrary.simpleMessage("ルール"),
    "ruleName": MessageLookupByLibrary.simpleMessage("ルール名"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルール対象"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "script": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプトモード、外部拡張スクリプトを使用し、ワンクリックで設定を上書きする機能を提供",
    ),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectedCountTitle": m99,
    "serverHttpError": m100,
    "setAbout": MessageLookupByLibrary.simpleMessage("アプリについて"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "更新の自動確認と開発者モードが既定値に戻ります。",
    ),
    "setAccentColor": m101,
    "setAccentCustom": MessageLookupByLibrary.simpleMessage("カスタムカラー"),
    "setAccentRemove": MessageLookupByLibrary.simpleMessage("この色を削除"),
    "setAccentWallpaper": MessageLookupByLibrary.simpleMessage("壁紙から"),
    "setAccentWallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "Material You: 壁紙から色を取得します",
    ),
    "setAccentWallpaperShort": MessageLookupByLibrary.simpleMessage("壁紙から"),
    "setAdd": MessageLookupByLibrary.simpleMessage("追加"),
    "setAdvanced": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "setAdvancedDesc": MessageLookupByLibrary.simpleMessage(
      "トンネル、DNS、コア、ジオデータ、ログ",
    ),
    "setAdvancedResetText": MessageLookupByLibrary.simpleMessage(
      "トンネル、DNS、サイト判別、コア、ジオデータ、動作、ログが既定値に戻ります。ルール、スクリプト、プロファイルは残ります。",
    ),
    "setAllowBypass": MessageLookupByLibrary.simpleMessage("アプリによる VPN バイパス"),
    "setAllowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "アプリが自分で VPN を迂回できます",
    ),
    "setAppVersion": m102,
    "setAppearance": MessageLookupByLibrary.simpleMessage("外観"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "テーマ、アクセント、背景、文字サイズ、言語が既定値に戻ります。",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("アプリ"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("除外"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("選択したもの"),
    "setAppsSummary": m103,
    "setAsnDesc": MessageLookupByLibrary.simpleMessage("プロバイダーのネットワーク"),
    "setAutoRun": MessageLookupByLibrary.simpleMessage("起動時に接続"),
    "setAutoStart": MessageLookupByLibrary.simpleMessage("端末の起動時に接続"),
    "setAutoStartDesc": MessageLookupByLibrary.simpleMessage("Flint の更新後も"),
    "setBackup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "setBackupBound": m104,
    "setBackupDone": MessageLookupByLibrary.simpleMessage("バックアップを保存しました"),
    "setBackupMake": MessageLookupByLibrary.simpleMessage("バックアップを作成"),
    "setBackupNotBound": MessageLookupByLibrary.simpleMessage("WebDAV 未連携"),
    "setBackupResetText": MessageLookupByLibrary.simpleMessage(
      "復元方法とバックアップ内の WebDAV データが既定値に戻ります。WebDAV の連携は残ります。",
    ),
    "setBackupRestoreFile": MessageLookupByLibrary.simpleMessage("ファイルから復元"),
    "setBatteryText": MessageLookupByLibrary.simpleMessage(
      "許可しないと Android が VPN を停止することがあります",
    ),
    "setBatteryTitle": MessageLookupByLibrary.simpleMessage("バックグラウンド動作を許可"),
    "setBehavior": MessageLookupByLibrary.simpleMessage("動作"),
    "setBehaviorDesc": MessageLookupByLibrary.simpleMessage("ノード切替、「戻る」"),
    "setBehaviorResetText": MessageLookupByLibrary.simpleMessage(
      "接続を閉じる、「戻る」、履歴から隠すが既定値に戻ります。",
    ),
    "setBypass": MessageLookupByLibrary.simpleMessage("プロキシの除外"),
    "setBypassAdd": MessageLookupByLibrary.simpleMessage("アドレスを追加"),
    "setBypassDesc": MessageLookupByLibrary.simpleMessage("プロキシを通らないアドレス"),
    "setBypassField": MessageLookupByLibrary.simpleMessage("アドレスまたはパターン"),
    "setBypassHint": MessageLookupByLibrary.simpleMessage(
      "システムプロキシがオンの間に有効です。",
    ),
    "setChangeRefused": MessageLookupByLibrary.simpleMessage(
      "コアが設定の変更を受け付けなかったため、以前の値に戻しました",
    ),
    "setClearData": MessageLookupByLibrary.simpleMessage("すべてのデータをリセット"),
    "setClearDataConfirm": MessageLookupByLibrary.simpleMessage(
      "すべてのデータをリセットしますか?",
    ),
    "setClearDataText": MessageLookupByLibrary.simpleMessage(
      "プロファイル、ルール、設定は完全に削除されます。Flint は初期状態から始まります。",
    ),
    "setCloseConnections": MessageLookupByLibrary.simpleMessage(
      "ノード切替時に接続を閉じる",
    ),
    "setCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "開いている接続を切断し、新しい接続がすぐ新しいノードを通るようにします",
    ),
    "setCopied": MessageLookupByLibrary.simpleMessage("コピーしました"),
    "setCopy": MessageLookupByLibrary.simpleMessage("コピー"),
    "setCore": MessageLookupByLibrary.simpleMessage("コア"),
    "setCoreAlreadyBundled": MessageLookupByLibrary.simpleMessage(
      "すでに内蔵コアが選択されています",
    ),
    "setCoreCheckVersions": MessageLookupByLibrary.simpleMessage(
      "利用可能なバージョンを確認",
    ),
    "setCoreDownload": MessageLookupByLibrary.simpleMessage("ダウンロード"),
    "setCoreMatch": MessageLookupByLibrary.simpleMessage("選択中と実行中のコアは一致しています。"),
    "setCoreNoReleases": MessageLookupByLibrary.simpleMessage(
      "この端末向けの他のバージョンはまだありません。",
    ),
    "setCoreProblem": MessageLookupByLibrary.simpleMessage("別のコア"),
    "setCoreResetText": MessageLookupByLibrary.simpleMessage(
      "テストアドレス、User-Agent、プロセス検索、TCP 並列、ジオデータ読み込み、hosts が既定値に戻ります。",
    ),
    "setCoreRestoreBundled": MessageLookupByLibrary.simpleMessage("内蔵コアに戻す"),
    "setCoreRestoreBundledDesc": MessageLookupByLibrary.simpleMessage(
      "Flint はアプリ同梱のコアを起動し、再接続します",
    ),
    "setCoreRunningSummary": m105,
    "setCoreSearching": MessageLookupByLibrary.simpleMessage("バージョンを検索中…"),
    "setCoreStopped": MessageLookupByLibrary.simpleMessage("停止中"),
    "setCoreStoppedHint": MessageLookupByLibrary.simpleMessage("コアは接続時に起動します。"),
    "setCoreVersion": MessageLookupByLibrary.simpleMessage("コアのバージョン"),
    "setDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "setDeletePicked": MessageLookupByLibrary.simpleMessage("選択したものを削除"),
    "setDeveloper": MessageLookupByLibrary.simpleMessage("開発者"),
    "setDeveloperResetText": MessageLookupByLibrary.simpleMessage(
      "開発者モードがオフになり、この項目は「詳細設定」から消えます。",
    ),
    "setDiagnostics": MessageLookupByLibrary.simpleMessage("診断"),
    "setDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "setDnsAddServer": MessageLookupByLibrary.simpleMessage("サーバーを追加"),
    "setDnsAppendSystem": MessageLookupByLibrary.simpleMessage("システム DNS を追加"),
    "setDnsAppendSystemDesc": MessageLookupByLibrary.simpleMessage(
      "システムのサーバーをネームサーバーの末尾に追加",
    ),
    "setDnsBootstrapInvalid": MessageLookupByLibrary.simpleMessage(
      "ブートストラップサーバーは IP アドレスのみです",
    ),
    "setDnsDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "ブートストラップサーバー",
    ),
    "setDnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "他のネームサーバーのアドレスを解決します。IP のみ",
    ),
    "setDnsDomainField": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "setDnsEnable": MessageLookupByLibrary.simpleMessage("コア DNS"),
    "setDnsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "mihomo 内蔵のネームサーバー",
    ),
    "setDnsFakeIpFilter": MessageLookupByLibrary.simpleMessage("fake-ip 除外"),
    "setDnsFakeIpFilterAdd": MessageLookupByLibrary.simpleMessage("ドメインを追加"),
    "setDnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage(
      "これらのドメインは実アドレスを受け取ります",
    ),
    "setDnsFakeIpRange": MessageLookupByLibrary.simpleMessage("fake-ip 範囲"),
    "setDnsHijack": MessageLookupByLibrary.simpleMessage("DNS 乗っ取り"),
    "setDnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "アプリの DNS クエリに自分で応答する",
    ),
    "setDnsKeyDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "ブートストラップ DNS",
    ),
    "setDnsKeyEnable": MessageLookupByLibrary.simpleMessage("コア DNS 有効"),
    "setDnsKeyEnhancedMode": MessageLookupByLibrary.simpleMessage("DNS モード"),
    "setDnsKeyFakeIpFilter": MessageLookupByLibrary.simpleMessage("fake-ip 除外"),
    "setDnsKeyFakeIpRange": MessageLookupByLibrary.simpleMessage("fake-ip 範囲"),
    "setDnsKeyIpv6": MessageLookupByLibrary.simpleMessage("IPv6 応答"),
    "setDnsKeyListen": MessageLookupByLibrary.simpleMessage("DNS サーバーアドレス"),
    "setDnsKeyNameserver": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "setDnsKeyNameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "サーバーポリシー",
    ),
    "setDnsKeyPreferH3": MessageLookupByLibrary.simpleMessage("DoH に HTTP/3"),
    "setDnsKeyProxyNameserver": MessageLookupByLibrary.simpleMessage(
      "ノード用 DNS",
    ),
    "setDnsKeyProxyPolicy": MessageLookupByLibrary.simpleMessage("ノード用ポリシー"),
    "setDnsKeyRespectRules": MessageLookupByLibrary.simpleMessage("ルールに従う DNS"),
    "setDnsKeyUseHosts": MessageLookupByLibrary.simpleMessage("独自の hosts"),
    "setDnsKeyUseSystemHosts": MessageLookupByLibrary.simpleMessage(
      "システムの hosts",
    ),
    "setDnsKeys": MessageLookupByLibrary.simpleMessage("上書きする項目"),
    "setDnsKeysAll": m106,
    "setDnsKeysCounter": m107,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint はプロファイルの DNS のうち選択した項目だけを置き換え、残りはプロファイルのものを使います。変更した設定は自動で選択されます。",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("なし"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint はプロファイルの DNS 項目を上書きしなくなります。",
    ),
    "setDnsKeysSome": m108,
    "setDnsListen": MessageLookupByLibrary.simpleMessage("DNS サーバーアドレス"),
    "setDnsListenInvalid": MessageLookupByLibrary.simpleMessage(
      "0.0.0.0:1053 の形式で入力してください",
    ),
    "setDnsModeFakeIp": MessageLookupByLibrary.simpleMessage(
      "fakeIp — 最速: アプリはすぐに仮のアドレスを受け取り、名前はサーバーが解決します。",
    ),
    "setDnsModeNormal": MessageLookupByLibrary.simpleMessage(
      "normal — 通常の DNS 応答。アドレスの置き換えなし。",
    ),
    "setDnsModeRedirHost": MessageLookupByLibrary.simpleMessage(
      "redirHost — 実アドレスを返し、名前はルールで照合します。",
    ),
    "setDnsModeUnsupported": m109,
    "setDnsMore": MessageLookupByLibrary.simpleMessage("その他"),
    "setDnsMoreDesc": MessageLookupByLibrary.simpleMessage(
      "既定・プロキシ用サーバー、ポリシー、fake-ip フィルター、ルール、システム DNS",
    ),
    "setDnsOverride": MessageLookupByLibrary.simpleMessage(
      "プロファイルより独自 DNS を優先",
    ),
    "setDnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "オフにするとプロファイルの DNS を使います",
    ),
    "setDnsOwn": m110,
    "setDnsPlain": MessageLookupByLibrary.simpleMessage("通常の DNS"),
    "setDnsPolicy": MessageLookupByLibrary.simpleMessage("ネームサーバーポリシー"),
    "setDnsPolicyAdd": MessageLookupByLibrary.simpleMessage("エントリを追加"),
    "setDnsPolicyDesc": MessageLookupByLibrary.simpleMessage("特定ドメイン用の専用サーバー"),
    "setDnsPolicyKey": MessageLookupByLibrary.simpleMessage(
      "ドメインまたはセット (geosite:…)",
    ),
    "setDnsPolicyValue": MessageLookupByLibrary.simpleMessage("サーバー (カンマ区切り)"),
    "setDnsPreferH3": MessageLookupByLibrary.simpleMessage("DoH に HTTP/3"),
    "setDnsProfile": MessageLookupByLibrary.simpleMessage("プロファイルから"),
    "setDnsProxyNameserver": MessageLookupByLibrary.simpleMessage(
      "ノードアドレス用サーバー",
    ),
    "setDnsProxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシサーバーのドメインを解決します",
    ),
    "setDnsProxyPolicy": MessageLookupByLibrary.simpleMessage("ノードアドレス用ポリシー"),
    "setDnsProxyPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "ノードのドメイン用の専用サーバー",
    ),
    "setDnsResetText": MessageLookupByLibrary.simpleMessage(
      "DNS 設定がすべて既定値に戻り、Flint はプロファイルの DNS を何も上書きしません。",
    ),
    "setDnsRespectRules": MessageLookupByLibrary.simpleMessage("ルールに従う DNS"),
    "setDnsRespectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "ネームサーバーへの問い合わせがプロファイルのルールに従います",
    ),
    "setDnsServerField": MessageLookupByLibrary.simpleMessage("サーバーアドレス"),
    "setDnsServerInvalid": MessageLookupByLibrary.simpleMessage(
      "サーバーを入力してください: IP、名前、または https://、tls://、quic://…",
    ),
    "setDnsServersEmpty": MessageLookupByLibrary.simpleMessage(
      "サーバーが 1 つ以上必要です。リストが空の間は、プロファイルまたは既定のサーバーを使います。",
    ),
    "setDnsServersEmptyWarning": MessageLookupByLibrary.simpleMessage(
      "サーバーリストが空のため、代わりにプロファイルまたは既定のサーバーを使っています。ここか「その他」でサーバーを追加してください。",
    ),
    "setDnsSystem": MessageLookupByLibrary.simpleMessage("システム"),
    "setDnsUseHosts": MessageLookupByLibrary.simpleMessage("独自の hosts"),
    "setDnsUseHostsDesc": MessageLookupByLibrary.simpleMessage(
      "「コア › 独自のアドレス」から応答",
    ),
    "setDnsUseSystemHosts": MessageLookupByLibrary.simpleMessage("システムの hosts"),
    "setDnsUsingFlint": MessageLookupByLibrary.simpleMessage(
      "プロファイルに DNS がないため、Flint の DNS を使用中です。",
    ),
    "setDnsUsingProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルの DNS を使用中です。",
    ),
    "setDnsUsingProfileWithSystem": MessageLookupByLibrary.simpleMessage(
      "プロファイルの DNS を使用中です。末尾にシステム DNS を追加しています。",
    ),
    "setEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "setErrorDuplicate": MessageLookupByLibrary.simpleMessage("この値はすでにあります"),
    "setErrorEmpty": MessageLookupByLibrary.simpleMessage("値を入力してください"),
    "setErrorNumber": MessageLookupByLibrary.simpleMessage("数値を入力してください"),
    "setErrorPassphraseMismatch": MessageLookupByLibrary.simpleMessage(
      "パスワードが一致しません",
    ),
    "setErrorPortConflict": MessageLookupByLibrary.simpleMessage(
      "このポートは別の受信口で使用中です",
    ),
    "setErrorPortRange": MessageLookupByLibrary.simpleMessage(
      "1024〜49151 のポート",
    ),
    "setErrorUrl": MessageLookupByLibrary.simpleMessage(
      "https://… の形式で入力してください",
    ),
    "setFindAlways": MessageLookupByLibrary.simpleMessage("常に"),
    "setFindHint": MessageLookupByLibrary.simpleMessage(
      "「常に」はバッテリーを消費します。プロファイルで指定されている場合はそちらが優先されます。",
    ),
    "setFindStrict": MessageLookupByLibrary.simpleMessage("ルール用"),
    "setGeoDaily": MessageLookupByLibrary.simpleMessage("毎日"),
    "setGeoEvery3Days": MessageLookupByLibrary.simpleMessage("3 日ごと"),
    "setGeoLoader": MessageLookupByLibrary.simpleMessage("ジオデータの軽量読み込み"),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "メモリが少なく済むが、読み込みは遅め",
    ),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage("未ダウンロード"),
    "setGeoSource": m111,
    "setGeoSourceMixed": MessageLookupByLibrary.simpleMessage(
      "データベースごとに取得元が異なります。タップするとアドレスを変更できます。",
    ),
    "setGeoSummaryDaily": MessageLookupByLibrary.simpleMessage("毎日更新"),
    "setGeoSummaryEvery3Days": MessageLookupByLibrary.simpleMessage("3 日ごとに更新"),
    "setGeoSummaryOff": MessageLookupByLibrary.simpleMessage("自動更新しない"),
    "setGeoSummaryWeekly": MessageLookupByLibrary.simpleMessage("毎週更新"),
    "setGeoUpdate": m112,
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage("すべて更新"),
    "setGeoUpdated": MessageLookupByLibrary.simpleMessage("データベースを更新しました"),
    "setGeoUrl": MessageLookupByLibrary.simpleMessage("データベースのアドレス"),
    "setGeoWeekly": MessageLookupByLibrary.simpleMessage("毎週"),
    "setGeodata": MessageLookupByLibrary.simpleMessage("ジオデータ"),
    "setGeodataHint": MessageLookupByLibrary.simpleMessage(
      "ルールはこれらのデータで国、サイト、プロバイダーのネットワークを判別します。",
    ),
    "setGeodataResetText": MessageLookupByLibrary.simpleMessage(
      "データベースのアドレスと自動更新が既定値に戻ります。",
    ),
    "setGeoipDesc": MessageLookupByLibrary.simpleMessage("IP アドレスから国"),
    "setGeositeDesc": MessageLookupByLibrary.simpleMessage("サイトのカテゴリ"),
    "setGlobalRules": MessageLookupByLibrary.simpleMessage("すべてのプロファイル用のルール"),
    "setGlobalRulesAdd": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "setGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage("独自のルールはありません"),
    "setGlobalRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "これらのルールはどのプロファイルにも優先して適用され、サブスクリプションを更新しても消えません。例: 銀行のサイトは VPN を通さない。",
    ),
    "setGlobalRulesHint": MessageLookupByLibrary.simpleMessage(
      "どのプロファイルにも適用され、そのルールより先に上から順に評価されます。",
    ),
    "setGlobalRulesResetText": MessageLookupByLibrary.simpleMessage(
      "すべてのプロファイル用ルールが削除されます。",
    ),
    "setHide": MessageLookupByLibrary.simpleMessage("隠す"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage("履歴から隠す"),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "バックグラウンド実行中、Flint を最近のアプリに表示しません",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("独自のアドレス (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("アドレスを追加"),
    "setHostsCount": m113,
    "setHostsHint": MessageLookupByLibrary.simpleMessage(
      "ドメイン → アドレス。DNS の「独自の hosts」がオンのとき有効です。",
    ),
    "setHostsNone": MessageLookupByLibrary.simpleMessage("未設定"),
    "setHostsValue": MessageLookupByLibrary.simpleMessage("IP アドレス (カンマ区切り)"),
    "setHttpPort": MessageLookupByLibrary.simpleMessage("HTTP ポート"),
    "setIncludeDav": MessageLookupByLibrary.simpleMessage(
      "バックアップに WebDAV 情報を含める",
    ),
    "setIncludeDavWarn": MessageLookupByLibrary.simpleMessage(
      "WebDAV のパスワードがバックアップファイルに入ります",
    ),
    "setIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "setIpv6Desc": MessageLookupByLibrary.simpleMessage("IPv6 通信をトンネルに通す"),
    "setLan": MessageLookupByLibrary.simpleMessage("ローカルネットワークからのアクセス"),
    "setLanDesc": m114,
    "setLanguage": MessageLookupByLibrary.simpleMessage("言語"),
    "setLanguageSystem": MessageLookupByLibrary.simpleMessage("システム"),
    "setLogCap": MessageLookupByLibrary.simpleMessage(
      "コアは「記録する量」で選んだ以上は書きません。",
    ),
    "setLogDebug": MessageLookupByLibrary.simpleMessage("すべて"),
    "setLogDebugDesc": MessageLookupByLibrary.simpleMessage(
      "詳細。問題調査用。バッテリーを消費します",
    ),
    "setLogError": MessageLookupByLibrary.simpleMessage("エラー"),
    "setLogErrorDesc": MessageLookupByLibrary.simpleMessage("障害のみ"),
    "setLogFile": MessageLookupByLibrary.simpleMessage("debug.log ファイル"),
    "setLogFileDesc": MessageLookupByLibrary.simpleMessage(
      "古い記録は自動で削除されます。ファイルは診断から書き出せます",
    ),
    "setLogInApp": MessageLookupByLibrary.simpleMessage("アプリ内ログ"),
    "setLogInAppDesc": MessageLookupByLibrary.simpleMessage(
      "最近のイベントは診断の「ログ」タブに表示されます",
    ),
    "setLogInfo": MessageLookupByLibrary.simpleMessage("通常"),
    "setLogInfoDesc": MessageLookupByLibrary.simpleMessage("各接続も"),
    "setLogOpen": MessageLookupByLibrary.simpleMessage("ログを開く"),
    "setLogOpenDesc": MessageLookupByLibrary.simpleMessage("診断 › ログ"),
    "setLogRotation": MessageLookupByLibrary.simpleMessage(
      "ファイルにはサイズ上限があり、古い記録は削除されます。",
    ),
    "setLogSilent": MessageLookupByLibrary.simpleMessage("なし"),
    "setLogSilentDesc": MessageLookupByLibrary.simpleMessage("コアはエラーも記録しません"),
    "setLogSilentSwitch": MessageLookupByLibrary.simpleMessage("何も記録しない"),
    "setLogSinks": MessageLookupByLibrary.simpleMessage("ファイルと logcat のレベル"),
    "setLogSinksDesc": m115,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("重要"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage("警告も"),
    "setLogging": MessageLookupByLibrary.simpleMessage("ログ"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "ログのレベルと出力先が既定値に戻ります。",
    ),
    "setLoggingSummary": m116,
    "setLogin": MessageLookupByLibrary.simpleMessage("ログイン"),
    "setMinimizeOnBack": MessageLookupByLibrary.simpleMessage(
      "「戻る」で Flint を最小化",
    ),
    "setMinimizeOnBackDesc": MessageLookupByLibrary.simpleMessage(
      "アプリを閉じずにバックグラウンドへ移します",
    ),
    "setMixedPort": MessageLookupByLibrary.simpleMessage("ミックスポート"),
    "setMixedPortDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP と SOCKS を 1 つのポートで",
    ),
    "setMmdbDesc": MessageLookupByLibrary.simpleMessage("IP から国 (MaxMind 形式)"),
    "setMtuCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "setMtuCustomValue": m117,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("カスタム MTU を編集"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "小さいほどモバイル通信やトンネルで安定し、大きいほど自宅で速くなります。",
    ),
    "setMtuRange": m118,
    "setMtuTitle": MessageLookupByLibrary.simpleMessage("カスタム MTU"),
    "setNetActionLeave": MessageLookupByLibrary.simpleMessage("VPN はそのまま"),
    "setNetActionOff": MessageLookupByLibrary.simpleMessage("VPN をオフ"),
    "setNetActionOn": MessageLookupByLibrary.simpleMessage("VPN をオン"),
    "setNetAddCondition": MessageLookupByLibrary.simpleMessage("条件"),
    "setNetAnd": MessageLookupByLibrary.simpleMessage("かつ"),
    "setNetConditionTitle": MessageLookupByLibrary.simpleMessage("条件"),
    "setNetDefaultSection": MessageLookupByLibrary.simpleMessage("どれにも一致しない場合"),
    "setNetIf": MessageLookupByLibrary.simpleMessage("条件"),
    "setNetJoinAnd": MessageLookupByLibrary.simpleMessage("かつ"),
    "setNetJoinOr": MessageLookupByLibrary.simpleMessage("または"),
    "setNetKindProfile": MessageLookupByLibrary.simpleMessage("有効なプロファイル"),
    "setNetKindWifiNamed": MessageLookupByLibrary.simpleMessage(
      "名前で Wi-Fi を指定",
    ),
    "setNetLeave": MessageLookupByLibrary.simpleMessage("そのまま"),
    "setNetLocationNeeded": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 名を見るには位置情報へのアクセスが必要です",
    ),
    "setNetLocationOff": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 名を見るには位置情報をオンにしてください",
    ),
    "setNetManualProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルを手動で選択しました",
    ),
    "setNetManualTitle": MessageLookupByLibrary.simpleMessage("ネットワークが変わるまで手動"),
    "setNetManualVpnOff": MessageLookupByLibrary.simpleMessage(
      "VPN を手動でオフにしました",
    ),
    "setNetManualVpnOn": MessageLookupByLibrary.simpleMessage(
      "VPN を手動でオンにしました",
    ),
    "setNetMatchContains": MessageLookupByLibrary.simpleMessage("部分一致"),
    "setNetMatchExact": MessageLookupByLibrary.simpleMessage("完全一致"),
    "setNetMatchHint": MessageLookupByLibrary.simpleMessage(
      "「または」はいずれか 1 つ、「かつ」はすべての条件が必要です。",
    ),
    "setNetMatchPrefix": MessageLookupByLibrary.simpleMessage("前方一致"),
    "setNetMoveEarlier": MessageLookupByLibrary.simpleMessage("先に評価"),
    "setNetMoveLater": MessageLookupByLibrary.simpleMessage("後で評価"),
    "setNetNegate": MessageLookupByLibrary.simpleMessage("反転"),
    "setNetNegateDesc": MessageLookupByLibrary.simpleMessage(
      "条件を満たさないときに一致します",
    ),
    "setNetNone": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "setNetNot": m119,
    "setNetNow": m120,
    "setNetNowDefault": m121,
    "setNetNowRule": m122,
    "setNetOr": MessageLookupByLibrary.simpleMessage("または"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "特定のネットワークが優先されます。同じ場合は上から順です。",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "条件を 1 つ以上追加してください。",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "このルールは何も変更しません。VPN の動作かプロファイルを選んでください。",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "setNetProfileIs": m123,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("切り替えない"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("自動に戻す"),
    "setNetRuleEdit": m124,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage("ルールを認識できません"),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("一致"),
    "setNetRuleN": m125,
    "setNetRuleName": MessageLookupByLibrary.simpleMessage("名前"),
    "setNetRuleNameHint": MessageLookupByLibrary.simpleMessage("任意"),
    "setNetRuleNew": MessageLookupByLibrary.simpleMessage("新しいルール"),
    "setNetRulesEmpty": MessageLookupByLibrary.simpleMessage("ルールはまだありません"),
    "setNetRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "例: 自宅の Wi-Fi では VPN をオフ、モバイル通信ではオン。",
    ),
    "setNetRulesManualSummary": MessageLookupByLibrary.simpleMessage(
      "オン · ネットワークが変わるまで手動",
    ),
    "setNetRulesOnSummary": m126,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "ルールは残ります。全体スイッチと「どれにも一致しない場合」が既定値に戻ります。",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage("VPN はそのまま"),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN オフ"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN オン"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("ネットワーク名 (SSID)"),
    "setNetThisNetwork": m127,
    "setNetTieAfter": m128,
    "setNetTieBefore": m129,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("オン"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN そのまま"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN オフ"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN オン"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m130,
    "setOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "setOn": MessageLookupByLibrary.simpleMessage("オン"),
    "setPassphrase": MessageLookupByLibrary.simpleMessage("パスワード"),
    "setPassphraseBackupText": MessageLookupByLibrary.simpleMessage(
      "WebDAV のバックアップは暗号化されます。このパスワードがないと復元できません。",
    ),
    "setPassphraseBackupTitle": MessageLookupByLibrary.simpleMessage(
      "バックアップのパスワード",
    ),
    "setPassphraseRepeat": MessageLookupByLibrary.simpleMessage("パスワードを再入力"),
    "setPassphraseRestoreTitle": MessageLookupByLibrary.simpleMessage(
      "バックアップのパスワード",
    ),
    "setPassword": MessageLookupByLibrary.simpleMessage("パスワード"),
    "setPasswordAuto": MessageLookupByLibrary.simpleMessage("設定済み"),
    "setPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "接続にログインとパスワードを求める",
    ),
    "setPasswordNone": MessageLookupByLibrary.simpleMessage("不要"),
    "setPasswordOffText": MessageLookupByLibrary.simpleMessage(
      "現在、コアはパスワードなしでポートへの接続を受け付けています。",
    ),
    "setPasswordPending": MessageLookupByLibrary.simpleMessage("最初の接続後に表示されます"),
    "setPasswordProfile": MessageLookupByLibrary.simpleMessage("プロファイルから"),
    "setPasswordProfileText": MessageLookupByLibrary.simpleMessage(
      "プロファイルまたはそのスクリプトがポートのログインを独自に設定しており、コアは Flint のパスワードではなくそれを使います。",
    ),
    "setPasswordText": m131,
    "setPasswordTitle": MessageLookupByLibrary.simpleMessage("ポートのログインとパスワード"),
    "setPasswordUnknown": MessageLookupByLibrary.simpleMessage("接続後"),
    "setPasswordUnknownText": MessageLookupByLibrary.simpleMessage(
      "ポートのログインとパスワードは最初の接続後にわかります。プロファイル、そのスクリプト、または Flint が設定します。",
    ),
    "setPick": MessageLookupByLibrary.simpleMessage("選択"),
    "setPicked": m132,
    "setPirateIcon": MessageLookupByLibrary.simpleMessage("海賊アイコン"),
    "setPirateIconDesc": MessageLookupByLibrary.simpleMessage("ホーム画面にフリント船長"),
    "setPortZeroHint": MessageLookupByLibrary.simpleMessage("0 でポートをオフにします。"),
    "setProfileAdd": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "setProfileNone": MessageLookupByLibrary.simpleMessage("プロファイル未選択"),
    "setProfileUpdated": m133,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("黒い背景"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage("OLED 画面向け"),
    "setRedirPort": MessageLookupByLibrary.simpleMessage("Redir ポート"),
    "setRemove": MessageLookupByLibrary.simpleMessage("削除"),
    "setReorder": MessageLookupByLibrary.simpleMessage("ドラッグして並べ替え"),
    "setRestoreAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "setRestoreAllDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルとルール。設定はバックアップのものに置き換わります",
    ),
    "setRestoreDone": MessageLookupByLibrary.simpleMessage("データを復元しました"),
    "setRestoreHint": MessageLookupByLibrary.simpleMessage(
      "「統合」はバックアップのプロファイル、スクリプト、ルールを現在のものに追加します。「置き換え」は現在のものを削除します。「すべて」を復元すると、設定はどちらの場合もバックアップのものになります。",
    ),
    "setRestoreMerge": MessageLookupByLibrary.simpleMessage("統合"),
    "setRestoreProfiles": MessageLookupByLibrary.simpleMessage("プロファイルのみ"),
    "setRestoreProfilesDesc": MessageLookupByLibrary.simpleMessage("設定は現在のまま"),
    "setRestoreReplace": MessageLookupByLibrary.simpleMessage("置き換え"),
    "setRestoreWhatTitle": MessageLookupByLibrary.simpleMessage("復元する内容"),
    "setRouteAddress": MessageLookupByLibrary.simpleMessage("ルートアドレス"),
    "setRouteAddressAdd": MessageLookupByLibrary.simpleMessage("サブネットを追加"),
    "setRouteAddressDesc": MessageLookupByLibrary.simpleMessage("トンネルに送るアドレス"),
    "setRouteAddressField": MessageLookupByLibrary.simpleMessage(
      "サブネット (CIDR)",
    ),
    "setRouteAddressHint": MessageLookupByLibrary.simpleMessage(
      "空のリストでは全通信がトンネルに入ります。",
    ),
    "setRouteAddressOff": MessageLookupByLibrary.simpleMessage(
      "「プライベート網を除外」選択中は無効",
    ),
    "setRouteBypassHint": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワーク (192.168.*、10.* など) はトンネルを通りません。",
    ),
    "setRouteBypassPrivate": MessageLookupByLibrary.simpleMessage("プライベート網を除外"),
    "setRouteConfig": MessageLookupByLibrary.simpleMessage("プロファイルから"),
    "setRouteConfigHint": MessageLookupByLibrary.simpleMessage(
      "下のリストのアドレスがトンネルに入ります。空なら全通信。",
    ),
    "setRuleContentInvalid": MessageLookupByLibrary.simpleMessage(
      "この値はこの種類のルールに合いません",
    ),
    "setRuleDeleted": MessageLookupByLibrary.simpleMessage("ルールを削除しました"),
    "setRules": MessageLookupByLibrary.simpleMessage("ルール"),
    "setRulesCount": m134,
    "setRulesDeleteConfirm": m135,
    "setRulesDeleted": m136,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("ルールなし"),
    "setScriptDeleteConfirm": m137,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage(
      "リンクから何も取得できませんでした",
    ),
    "setScriptMissingTargets": m138,
    "setScriptName": MessageLookupByLibrary.simpleMessage("スクリプト名"),
    "setScriptNameTaken": MessageLookupByLibrary.simpleMessage(
      "同じ名前のスクリプトがあります",
    ),
    "setScriptNoProxies": MessageLookupByLibrary.simpleMessage(
      "スクリプト適用後、設定にサーバーが残りません",
    ),
    "setScriptNoUrl": MessageLookupByLibrary.simpleMessage("スクリプトにリンクがありません"),
    "setScriptRefused": m139,
    "setScriptSync": MessageLookupByLibrary.simpleMessage("リンクから更新"),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage("スクリプトは変わっていません"),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("スクリプトを更新しました"),
    "setScripts": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("スクリプトを追加"),
    "setScriptsCount": m140,
    "setScriptsEmpty": MessageLookupByLibrary.simpleMessage("スクリプトはありません"),
    "setScriptsEmptyText": MessageLookupByLibrary.simpleMessage(
      "スクリプトは読み込みのたびにプロファイルを変更し、ルール、グループ、ノードを追加します。ファイルかリンクから取得し、プロファイル編集の「上書き」で有効にします。",
    ),
    "setScriptsHint": MessageLookupByLibrary.simpleMessage(
      "プロファイル編集の「上書き」で有効にします。",
    ),
    "setScriptsNone": MessageLookupByLibrary.simpleMessage("スクリプトなし"),
    "setScriptsResetText": MessageLookupByLibrary.simpleMessage(
      "すべてのスクリプトが削除されます。",
    ),
    "setSectionAccent": MessageLookupByLibrary.simpleMessage("アクセント"),
    "setSectionApp": MessageLookupByLibrary.simpleMessage("アプリ"),
    "setSectionAvailable": MessageLookupByLibrary.simpleMessage("ダウンロード可能"),
    "setSectionBehavior": MessageLookupByLibrary.simpleMessage("動作"),
    "setSectionConnection": MessageLookupByLibrary.simpleMessage("接続"),
    "setSectionConnections": MessageLookupByLibrary.simpleMessage("接続"),
    "setSectionCoreTrouble": MessageLookupByLibrary.simpleMessage("コアが起動しない場合"),
    "setSectionData": MessageLookupByLibrary.simpleMessage("データ"),
    "setSectionDevTools": MessageLookupByLibrary.simpleMessage("テスト"),
    "setSectionDnsMode": MessageLookupByLibrary.simpleMessage("モード"),
    "setSectionFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "setSectionFindProcess": MessageLookupByLibrary.simpleMessage("接続元アプリの検索"),
    "setSectionGeoAuto": MessageLookupByLibrary.simpleMessage("自動更新"),
    "setSectionGeoBases": MessageLookupByLibrary.simpleMessage("データベース"),
    "setSectionHelp": MessageLookupByLibrary.simpleMessage("ヘルプ"),
    "setSectionInstalled": MessageLookupByLibrary.simpleMessage("端末にインストール済み"),
    "setSectionLinks": MessageLookupByLibrary.simpleMessage("リンク"),
    "setSectionLogLevel": MessageLookupByLibrary.simpleMessage("記録する量"),
    "setSectionLogSinks": MessageLookupByLibrary.simpleMessage("記録先"),
    "setSectionMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "setSectionNameservers": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "setSectionNetCore": MessageLookupByLibrary.simpleMessage("ネットワークとコア"),
    "setSectionPhone": MessageLookupByLibrary.simpleMessage("端末内"),
    "setSectionPorts": MessageLookupByLibrary.simpleMessage("ポート"),
    "setSectionProtocols": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "setSectionRestore": MessageLookupByLibrary.simpleMessage("復元時"),
    "setSectionRouting": MessageLookupByLibrary.simpleMessage("ルーティング"),
    "setSectionScreen": MessageLookupByLibrary.simpleMessage("画面"),
    "setSectionServers": MessageLookupByLibrary.simpleMessage("サーバー"),
    "setSectionSnifferPolicy": MessageLookupByLibrary.simpleMessage(
      "プロファイルに独自の設定がある場合",
    ),
    "setSectionSnifferSkips": MessageLookupByLibrary.simpleMessage("除外"),
    "setSectionStack": MessageLookupByLibrary.simpleMessage("スタック"),
    "setSectionSystemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "setSectionTheme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "setSectionUpdates": MessageLookupByLibrary.simpleMessage("アップデート"),
    "setSectionUserAgent": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの User-Agent",
    ),
    "setSectionView": MessageLookupByLibrary.simpleMessage("表示"),
    "setSectionWebdav": MessageLookupByLibrary.simpleMessage("WebDAV"),
    "setSelectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "setShow": MessageLookupByLibrary.simpleMessage("表示"),
    "setSniffer": MessageLookupByLibrary.simpleMessage("サイト判別"),
    "setSnifferDnsMapping": MessageLookupByLibrary.simpleMessage("DNS と照合"),
    "setSnifferDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 応答のドメインを使う",
    ),
    "setSnifferEnable": MessageLookupByLibrary.simpleMessage("通信からサイトを判別"),
    "setSnifferEnableDesc": MessageLookupByLibrary.simpleMessage(
      "アプリが IP で接続してもドメインのルールが効きます: Chrome 独自の DNS、QUIC、HTTP/3",
    ),
    "setSnifferFromFlint": m141,
    "setSnifferFromProfile": m142,
    "setSnifferKeep": MessageLookupByLibrary.simpleMessage("プロファイルのまま"),
    "setSnifferMore": MessageLookupByLibrary.simpleMessage("詳細"),
    "setSnifferMoreDnsMapping": MessageLookupByLibrary.simpleMessage("DNS と照合"),
    "setSnifferMoreNoSkips": MessageLookupByLibrary.simpleMessage("除外なし"),
    "setSnifferMoreOverride": MessageLookupByLibrary.simpleMessage("アドレスを置き換え"),
    "setSnifferMorePureIp": MessageLookupByLibrary.simpleMessage("IP のみの接続"),
    "setSnifferMoreSkips": m143,
    "setSnifferNone": m144,
    "setSnifferOverProfile": m145,
    "setSnifferOverrideDest": MessageLookupByLibrary.simpleMessage("アドレスを書き換え"),
    "setSnifferOverrideDestDesc": MessageLookupByLibrary.simpleMessage(
      "接続先を IP ではなく判別したドメインにします",
    ),
    "setSnifferOverrideDestTitle": MessageLookupByLibrary.simpleMessage(
      "アドレスを置き換える",
    ),
    "setSnifferPolicyHint": MessageLookupByLibrary.simpleMessage(
      "置き換えを選ぶまで、Flint は YAML の設定に手を加えません。",
    ),
    "setSnifferPorts": m146,
    "setSnifferPortsEdit": m147,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "1〜65535 のポートか 8080-8880 のような範囲を指定してください",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage("ポートと範囲"),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "カンマ区切り。例: 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m148,
    "setSnifferProfileOff": m149,
    "setSnifferPureIp": MessageLookupByLibrary.simpleMessage("IP のみの接続も判別"),
    "setSnifferPureIpDesc": MessageLookupByLibrary.simpleMessage(
      "アプリが DNS を問い合わせていなくても",
    ),
    "setSnifferReplace": MessageLookupByLibrary.simpleMessage("これに置き換え"),
    "setSnifferResetText": MessageLookupByLibrary.simpleMessage(
      "サイト判別が既定値に戻ります: オン、プロファイルの設定は維持。",
    ),
    "setSnifferScriptNote": MessageLookupByLibrary.simpleMessage(
      "プロファイルの上書きスクリプトがこれを変更する場合があります。",
    ),
    "setSnifferSkipDomain": MessageLookupByLibrary.simpleMessage("判別しないドメイン"),
    "setSnifferSkipDomainAdd": MessageLookupByLibrary.simpleMessage("ドメインを追加"),
    "setSnifferSkipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "これらのドメインではアドレスを置き換えません",
    ),
    "setSnifferSkipDst": MessageLookupByLibrary.simpleMessage("判別しないアドレス"),
    "setSnifferSkipDstAdd": MessageLookupByLibrary.simpleMessage("サブネットを追加"),
    "setSnifferSkipDstDesc": MessageLookupByLibrary.simpleMessage(
      "サイト判別を適用しない IP とサブネット",
    ),
    "setSocksPort": MessageLookupByLibrary.simpleMessage("SOCKS ポート"),
    "setSourceCode": MessageLookupByLibrary.simpleMessage("ソースコード"),
    "setStackGvisor": MessageLookupByLibrary.simpleMessage(
      "gvisor — 独自のネットワークスタック: 互換性は高いが遅め。",
    ),
    "setStackMixed": MessageLookupByLibrary.simpleMessage(
      "mixed — TCP は system、UDP は gvisor。",
    ),
    "setStackSystem": MessageLookupByLibrary.simpleMessage(
      "system — システムのスタック: 速いが一部のファームウェアで不具合あり。",
    ),
    "setSystemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "setSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "アプリにポートのアドレスを伝えます。VPN と併用します",
    ),
    "setTcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 並列接続"),
    "setTcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "最速のサーバーアドレスを使う",
    ),
    "setTestUrl": MessageLookupByLibrary.simpleMessage("遅延テストのアドレス"),
    "setTextScale": MessageLookupByLibrary.simpleMessage("文字サイズを指定"),
    "setTextScaleSystem": MessageLookupByLibrary.simpleMessage("現在はシステムと同じ"),
    "setTextScaleValue": m150,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("ライト"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("システム"),
    "setTile": MessageLookupByLibrary.simpleMessage("クイック設定タイル"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage(
      "タイルをタップした後、再びパネルを閉じます。",
    ),
    "setTitle": MessageLookupByLibrary.simpleMessage("設定"),
    "setTproxyPort": MessageLookupByLibrary.simpleMessage("TProxy ポート"),
    "setTransfer": MessageLookupByLibrary.simpleMessage("別の Flint ビルドから移行"),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("移行"),
    "setTransferDesc": m151,
    "setTunnel": MessageLookupByLibrary.simpleMessage("トンネル"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6、DNS 乗っ取り、VPN バイパス、スタック、MTU、ルーティングが既定値に戻ります。",
    ),
    "setTunnelSummary": m152,
    "setUaCustomHint": m153,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage("カスタム User-Agent"),
    "setUaEdit": MessageLookupByLibrary.simpleMessage("カスタム User-Agent を編集"),
    "setUaHint": m154,
    "setUaStandard": MessageLookupByLibrary.simpleMessage("標準"),
    "setUpdatesNeverChecked": MessageLookupByLibrary.simpleMessage(
      "まだ確認していません",
    ),
    "setWebdavAddress": MessageLookupByLibrary.simpleMessage("アドレス"),
    "setWebdavAddressHelp": MessageLookupByLibrary.simpleMessage(
      "例: https://dav.example.com/remote.php/dav",
    ),
    "setWebdavBackup": MessageLookupByLibrary.simpleMessage("WebDAV にバックアップ"),
    "setWebdavBind": MessageLookupByLibrary.simpleMessage("連携"),
    "setWebdavChecking": MessageLookupByLibrary.simpleMessage("接続を確認中…"),
    "setWebdavEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "setWebdavFile": MessageLookupByLibrary.simpleMessage("ファイル名"),
    "setWebdavHint": MessageLookupByLibrary.simpleMessage(
      "バックアップはあなたの WebDAV サーバーに保存されます: アドレス、ログイン、パスワード",
    ),
    "setWebdavLastBackup": m155,
    "setWebdavNotBound": MessageLookupByLibrary.simpleMessage("未連携"),
    "setWebdavOffline": MessageLookupByLibrary.simpleMessage("接続なし"),
    "setWebdavOnline": MessageLookupByLibrary.simpleMessage("接続済み"),
    "setWebdavPassword": MessageLookupByLibrary.simpleMessage("パスワード"),
    "setWebdavRestore": MessageLookupByLibrary.simpleMessage("WebDAV から復元"),
    "setWebdavTitle": MessageLookupByLibrary.simpleMessage("WebDAV サーバー"),
    "setWebdavUnbind": MessageLookupByLibrary.simpleMessage("連携解除"),
    "setWebdavUnbindConfirm": MessageLookupByLibrary.simpleMessage(
      "WebDAV の連携を解除しますか?",
    ),
    "setWebdavUnbindText": MessageLookupByLibrary.simpleMessage(
      "サーバー上のバックアップは残ります。",
    ),
    "setWebdavUser": MessageLookupByLibrary.simpleMessage("ログイン"),
    "setWorkMode": MessageLookupByLibrary.simpleMessage("動作モード"),
    "setWorkModePort": MessageLookupByLibrary.simpleMessage("ポートのみ"),
    "setWorkModePortHint": m156,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("ポートのみ"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "モード、ポート、LAN アクセス、システムプロキシが既定値に戻ります。",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage("VPN — 端末全体"),
    "setWorkModeVpnHint": m157,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "size": MessageLookupByLibrary.simpleMessage("サイズ"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socksポート"),
    "sort": MessageLookupByLibrary.simpleMessage("並び替え"),
    "source": MessageLookupByLibrary.simpleMessage("ソース"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("送信元IP"),
    "srvAllServers": MessageLookupByLibrary.simpleMessage("すべてのサーバー"),
    "srvCollapseAll": MessageLookupByLibrary.simpleMessage("すべてのグループを折りたたむ"),
    "srvDirectText": MessageLookupByLibrary.simpleMessage(
      "サーバーを経由せず直接通信します。モードを変えるまでグループは使われません。",
    ),
    "srvEmptyText": MessageLookupByLibrary.simpleMessage(
      "ホームでプロファイルを追加すると、そのグループとノードがここに表示されます。",
    ),
    "srvEmptyTitle": MessageLookupByLibrary.simpleMessage("サーバーはまだありません"),
    "srvGroupsJump": MessageLookupByLibrary.simpleMessage("グループ"),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage(
      "遅延をタップすると、そのノードだけをテストします。",
    ),
    "srvModeChip": m158,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("プロキシなし"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage("すべてプロキシ経由"),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "srvNodeCount": m159,
    "srvPinNode": m160,
    "srvPinnedLine": m161,
    "srvPinnedVia": m162,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage("プロバイダーは更新中です"),
    "srvProviderDone": m163,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("ファイルから"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "組み込み、更新するものはありません",
    ),
    "srvProviderLoaded": m164,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "ローカルファイル、更新するものはありません",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "コアが読み込みを確認しなかったため、ファイルは読み込まれませんでした",
    ),
    "srvProviderNodeCount": m165,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "プロファイルが切り替わったため、ファイルは読み込まれませんでした",
    ),
    "srvProviderQuota": m166,
    "srvProviderRuleCount": m167,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "コアが更新を確認しませんでした",
    ),
    "srvProviderUpdated": m168,
    "srvProviders": MessageLookupByLibrary.simpleMessage("プロバイダー"),
    "srvProvidersDone": MessageLookupByLibrary.simpleMessage("プロバイダーを更新しました"),
    "srvProvidersEmpty": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにはプロバイダーがありません",
    ),
    "srvProvidersEmptyText": MessageLookupByLibrary.simpleMessage(
      "プロファイルで設定されている場合、ノードのサブスクリプションとルールリストがここに表示されます。",
    ),
    "srvProvidersFailed": MessageLookupByLibrary.simpleMessage(
      "一部のプロバイダーを更新できませんでした",
    ),
    "srvProvidersHint": MessageLookupByLibrary.simpleMessage(
      "プロバイダーはプロファイルから取得されます。残りの通信量はプロバイダーが報告する場合に表示されます。",
    ),
    "srvProvidersNodes": MessageLookupByLibrary.simpleMessage("ノード"),
    "srvProvidersRules": MessageLookupByLibrary.simpleMessage("ルール"),
    "srvProvidersUpdateAll": MessageLookupByLibrary.simpleMessage("すべて更新"),
    "srvRoute": MessageLookupByLibrary.simpleMessage("現在の経路"),
    "srvRuleFileEmpty": MessageLookupByLibrary.simpleMessage(
      "このリストに使えるルールがファイルにありません",
    ),
    "srvRuleFileNotList": MessageLookupByLibrary.simpleMessage(
      "プロバイダーの形式のルールリストではありません",
    ),
    "srvRuleFilePartial": m169,
    "srvRuleFileRefused": MessageLookupByLibrary.simpleMessage(
      "コアがファイルを受け付けなかったため、元のファイルに戻しました",
    ),
    "srvRuleFileUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "コアが新しいリストを読み込んだことを確認できなかったため、元に戻しました",
    ),
    "srvRuleFileUnverifiable": MessageLookupByLibrary.simpleMessage(
      "コアがこのリストを読み込むか確認できないため、ファイルは読み込みませんでした",
    ),
    "srvSearch": MessageLookupByLibrary.simpleMessage("検索"),
    "srvSearchClose": MessageLookupByLibrary.simpleMessage("検索を閉じる"),
    "srvSearchEmpty": MessageLookupByLibrary.simpleMessage("見つかりませんでした"),
    "srvSearchEmptyText": MessageLookupByLibrary.simpleMessage(
      "すべてのグループのノード名から検索します。",
    ),
    "srvSearchHint": MessageLookupByLibrary.simpleMessage("ノード名"),
    "srvSearchInGroups": m170,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage("選択中のノードを表示"),
    "srvSort": m171,
    "srvSortDelay": MessageLookupByLibrary.simpleMessage("遅延"),
    "srvSortName": MessageLookupByLibrary.simpleMessage("名前"),
    "srvSortProfile": MessageLookupByLibrary.simpleMessage("プロファイルの順"),
    "srvTestAll": MessageLookupByLibrary.simpleMessage("すべてのグループ"),
    "srvTestAllTooltip": MessageLookupByLibrary.simpleMessage("すべてのグループをテスト"),
    "srvTypeFallback": MessageLookupByLibrary.simpleMessage("フォールバック"),
    "srvTypeLoadBalance": MessageLookupByLibrary.simpleMessage("負荷分散"),
    "srvTypeRelay": MessageLookupByLibrary.simpleMessage("リレー"),
    "srvTypeSelect": MessageLookupByLibrary.simpleMessage("手動"),
    "srvTypeUrlTest": MessageLookupByLibrary.simpleMessage("自動"),
    "srvUnpinNode": m172,
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "標準モード、基本設定を上書きし、シンプルなルール追加機能を提供",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("VPNを開始中..."),
    "status": MessageLookupByLibrary.simpleMessage("ステータス"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("VPNを停止中..."),
    "style": MessageLookupByLibrary.simpleMessage("スタイル"),
    "subDaysLeft": m173,
    "subExpired": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "subHoursLeft": m174,
    "subRemaining": m175,
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "HTTPプロキシをVpnServiceに接続",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("タブ"),
    "tabHome": MessageLookupByLibrary.simpleMessage("ホーム"),
    "tabServers": MessageLookupByLibrary.simpleMessage("サーバー"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("設定"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP並列処理"),
    "testUrl": MessageLookupByLibrary.simpleMessage("URLテスト"),
    "textScale": MessageLookupByLibrary.simpleMessage("テキストスケーリング"),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeMode": MessageLookupByLibrary.simpleMessage("テーマモード"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "toggle": MessageLookupByLibrary.simpleMessage("トグル"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("トーンスポット"),
    "tools": MessageLookupByLibrary.simpleMessage("ツール"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxyポート"),
    "traffic": MessageLookupByLibrary.simpleMessage("通信量"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("トラフィック使用量"),
    "transferConfirm": m176,
    "transferFrom": m177,
    "transferSuccess": MessageLookupByLibrary.simpleMessage("データを移行しました"),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("不明なネットワークエラー"),
    "unnamed": MessageLookupByLibrary.simpleMessage("無題"),
    "upToDate": MessageLookupByLibrary.simpleMessage("最新バージョンです"),
    "updateAvailable": m178,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage(
      "アップデートの確認に失敗しました",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "アップデートをダウンロード中…",
    ),
    "updateInstall": MessageLookupByLibrary.simpleMessage("インストール"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "アップデートのインストールに失敗しました",
    ),
    "updateInstalling": MessageLookupByLibrary.simpleMessage("アップデートをインストール中…"),
    "updateLater": MessageLookupByLibrary.simpleMessage("後で"),
    "updateOpenSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "updatePermissionBody": MessageLookupByLibrary.simpleMessage(
      "Flint からアップデートをインストールするには Android の権限が必要です。設定で許可してから戻ってください。",
    ),
    "updatePermissionTitle": MessageLookupByLibrary.simpleMessage(
      "アプリのインストールを許可",
    ),
    "updateReleaseBuildsOnly": MessageLookupByLibrary.simpleMessage(
      "アップデートはリリースビルドにのみ配信されます",
    ),
    "updateTapToInstall": MessageLookupByLibrary.simpleMessage(
      "タップして詳細を表示・インストール",
    ),
    "updateToVersion": m179,
    "updates": MessageLookupByLibrary.simpleMessage("アップデート"),
    "upload": MessageLookupByLibrary.simpleMessage("アップロード"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URL経由でプロファイルを取得"),
    "urlTip": m180,
    "useHosts": MessageLookupByLibrary.simpleMessage("ホストを使用"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムホストを使用"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "1行の印字可能なASCII文字のみ",
    ),
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("ビブラント"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService経由で全システムトラフィックをルーティング",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "変更を適用するため再接続しています。アクティブな接続が一瞬途切れます。",
    ),
    "yearsAgo": m181,
    "zh_CN": MessageLookupByLibrary.simpleMessage("簡体字中国語"),
  };
}
