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

  static String m61(label) => "現在の${label}は既に存在しています";

  static String m62(upstream) => "${upstream} (GPL-3.0) をベースに2026年より独自開発 · 無保証";

  static String m63(name) => "グループ ${name} を開く";

  static String m64(count) => "${count}日前";

  static String m65(count) => "${count}時間前";

  static String m66(count) => "${count}分前";

  static String m67(name) => "サーバー ${name} が応答しませんでした。";

  static String m68(version) => "現在のコア ${version}（ダウンロード版）。";

  static String m69(next) => "これは使用中のプロファイルです。${next} が有効になります。";

  static String m70(name) => "${name} を削除しますか？";

  static String m71(name) =>
      "トンネルは起動しましたが、${name} が応答しませんでした。プロファイルは保存済みなので、後で再試行できます。";

  static String m72(name) =>
      "プロキシポートは稼働していますが、${name} が応答しませんでした。プロファイルは保存済みなので、後で再試行できます。";

  static String m73(name) => "${name} への初回接続";

  static String m74(name) => "グループ ${name}";

  static String m75(count) => "${count} グループ";

  static String m76(name) => "Wi‑Fi ${name}";

  static String m77(count) => "${count} ノード";

  static String m78(port) => "ポート ${port} 稼働中";

  static String m79(name) => "${name} の操作";

  static String m80(reason, kept) =>
      "コアがプロファイルを受け付けませんでした: ${reason} · ${kept} のまま";

  static String m81(used, total) => "${used} / ${total}";

  static String m82(date) => "${date} まで";

  static String m83(time) => "トンネル稼働中 · ${time}";

  static String m84(reason) => "更新できませんでした: ${reason}";

  static String m85(when) => "更新 ${when}";

  static String m86(when) => "更新 ${when}";

  static String m87(count) => "${count}時間前";

  static String m88(ip) =>
      "チェックすると、${ip} は所有者・リスク・回線種別を調べるために以下の各サービスへHTTPSで送信されます。";

  static String m89(version) => "選択した ${version} の読み込みに失敗しました";

  static String m90(version) => "選択した ${version} を読み込めませんでした";

  static String m91(count) => "${count}分前";

  static String m92(count) => "${count}ヶ月前";

  static String m93(ssid) => "Wi-Fi「${ssid}」";

  static String m94(label) => "まだ${label}はありません";

  static String m95(label) => "${label}は数字でなければなりません";

  static String m96(name) => "現在は ${name} 経由";

  static String m97(name) => "${name} を固定中";

  static String m98(label) => "${label} は 1024 から 49151 の間でなければなりません";

  static String m99(count) => "${count} グループ";

  static String m100(count) => "${count} ノード";

  static String m101(source) => "${source} 経由";

  static String m102(count) => "${count} サーバー";

  static String m103(count) => "${count} 項目が選択されています";

  static String m104(code) => "サーバーが HTTP ${code} を返しました";

  static String m105(mode) => "ルーティングモード: ${mode}";

  static String m106(count) => "${Intl.plural(count, other: '${count} ノード')}";

  static String m107(name) => "${name} を固定";

  static String m108(pin) => "${pin} を固定";

  static String m109(pin, now) => "${pin} を固定 · 現在 ${now} 経由";

  static String m110(name) => "${name} を更新しました";

  static String m111(name) => "${name} をファイルから読み込みました";

  static String m112(count, n) => "${Intl.plural(count, other: '${n} ノード')}";

  static String m113(used, total, left) => "${total} 中 ${used} · 残り ${left}";

  static String m114(count, n) => "${Intl.plural(count, other: '${n} ルール')}";

  static String m115(ago) => "${ago}に更新";

  static String m116(held, total) =>
      "コアが受け付けたのは ${total} 件中 ${held} 件のため、ファイルは読み込まず元に戻しました";

  static String m117(count) => "${Intl.plural(count, other: '${count} グループ内')}";

  static String m118(order) => "並べ替え: ${order}";

  static String m119(name) => "${name} の固定を解除";

  static String m120(count) => "${Intl.plural(count, other: '残り${count}日')}";

  static String m121(count) => "${Intl.plural(count, other: '残り${count}時間')}";

  static String m122(value) => "残り${value}";

  static String m123(app) =>
      "ここのすべてのデータを ${app} のデータで置き換えますか？Android の権限はアプリごとに付与されるため、改めて確認されます。";

  static String m124(app) => "${app} から移行";

  static String m125(version) => "Flint ${version} が利用可能です";

  static String m126(version) => "バージョン ${version} に更新";

  static String m127(label) => "${label}はURLである必要があります";

  static String m128(count) => "${count}年前";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("について"),
    "account": MessageLookupByLibrary.simpleMessage("アカウント"),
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
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAVサーバーアドレス"),
    "addressTip": MessageLookupByLibrary.simpleMessage("有効なWebDAVアドレスを入力"),
    "advanced": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApplications": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("アプリがVPNをバイパスすることを許可"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "有効化すると一部アプリがVPNをバイパス",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LANを許可"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("LAN経由でのプロキシアクセスを許可"),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "appRoutingSearchHint": MessageLookupByLibrary.simpleMessage("アプリを検索"),
    "appearance": MessageLookupByLibrary.simpleMessage("外観"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを追加"),
    "appendSystemDnsTip": MessageLookupByLibrary.simpleMessage(
      "設定にシステムDNSを強制的に追加します",
    ),
    "application": MessageLookupByLibrary.simpleMessage("アプリケーション"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("アプリ関連設定を変更"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage("自動で更新を確認"),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "1日1回 GitHub のリリースを確認します",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "ノード切替時に接続を切断",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシノードの変更時に既存の接続を切断し、新しい接続が新しいノードを使うようにします",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("アプリ起動時に接続"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("アプリ起動と同時にトンネルを開始します"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "アプリがバックグラウンドにあるときも自動で切り替えるには、位置情報へのアクセスを常に許可してください。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage("バックアップと復元"),
    "backupAndRestoreDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVまたはファイルを介してデータを同期する",
    ),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "このバックアップは新しいバージョンのアプリで作成されています。先にこのアプリを更新してください",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("バックアップ成功"),
    "bind": MessageLookupByLibrary.simpleMessage("バインド"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("バイパスドメイン"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage("アップデートを確認"),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage("アップデートを確認中…"),
    "clearData": MessageLookupByLibrary.simpleMessage("データを消去"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("カラースキーム"),
    "comingSoon": MessageLookupByLibrary.simpleMessage("近日公開"),
    "confirm": MessageLookupByLibrary.simpleMessage("確認"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "すべてのデータをクリアしてもよろしいですか？",
    ),
    "confirmDeleteWebDAV": MessageLookupByLibrary.simpleMessage(
      "WebDAVの設定を削除しますか？",
    ),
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
    "coreDesc": MessageLookupByLibrary.simpleMessage(
      "ポート、IPv6、hosts、find-process、geodata loader、test URL",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コアステータス"),
    "crashReporting": MessageLookupByLibrary.simpleMessage("クラッシュレポート"),
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ダッシュボード"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("デフォルトネームサーバー"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "DNSサーバーの解決用",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "delay": MessageLookupByLibrary.simpleMessage("遅延"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "mihomo ベースの Android プロキシクライアント。オープンソース、広告・テレメトリなし。",
    ),
    "detailsSection": MessageLookupByLibrary.simpleMessage("詳細"),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("サードパーティAPIに依存（参考値）"),
    "developerMode": MessageLookupByLibrary.simpleMessage("デベロッパーモード"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "診断アクション付きの開発者画面を追加します。",
    ),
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
    "dnsBehaviorSection": MessageLookupByLibrary.simpleMessage("動作"),
    "dnsCoreSection": MessageLookupByLibrary.simpleMessage("コア"),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS関連設定の更新"),
    "dnsFakeIpSection": MessageLookupByLibrary.simpleMessage("Fake-IP"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNSハイジャッキング"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("上書きするキー"),
    "dnsOverrideKeysAll": MessageLookupByLibrary.simpleMessage(
      "すべて：アプリの DNS ブロックでプロファイルのものを置き換えます",
    ),
    "dnsOverrideKeysNone": MessageLookupByLibrary.simpleMessage(
      "まだありません：プロファイルの DNS はそのままです",
    ),
    "dnsOverrideKeysTip": MessageLookupByLibrary.simpleMessage(
      "チェックしたキーだけがプロファイルの値を置き換えます。設定を変更するとそのキーは自動でチェックされます。",
    ),
    "dnsServersSection": MessageLookupByLibrary.simpleMessage("サーバー"),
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
    "existsTip": m61,
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポート成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("エクスプレッシブ"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("外部取得"),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fakeipフィルター"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fakeip範囲"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("ハイファイデリティー"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("プロファイルを直接アップロード"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検出"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage("すべての接続"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルYAMLにfind-process-modeが指定されていない場合に使用します。すべての接続でアプリを検出するとバッテリーを消費します。",
    ),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage(
      "ルールで必要な場合のみ",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "コアを強制再起動してもよろしいですか？",
    ),
    "forkOf": m62,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("フルーツサラダ"),
    "generalSettings": MessageLookupByLibrary.simpleMessage("一般設定"),
    "geoAutoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "geoDatabases": MessageLookupByLibrary.simpleMessage("Geo データベース"),
    "geoDatabasesDesc": MessageLookupByLibrary.simpleMessage(
      "GeoIP, GeoSite, MMDB, ASN の更新",
    ),
    "geoUpdateDaily": MessageLookupByLibrary.simpleMessage("毎日"),
    "geoUpdateEvery3Days": MessageLookupByLibrary.simpleMessage("3 日ごと"),
    "geoUpdateOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "geoUpdateWeekly": MessageLookupByLibrary.simpleMessage("毎週"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低メモリモード"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "有効化するとGeo低メモリローダーを使用",
    ),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "go": MessageLookupByLibrary.simpleMessage("移動"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("スクリプト設定に移動"),
    "groupNow": MessageLookupByLibrary.simpleMessage("現在"),
    "groupOpen": m63,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage("最近使用したアプリに非表示"),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "バックグラウンド時に最近使用したアプリの一覧にアイコンを表示しません",
    ),
    "homeActive": MessageLookupByLibrary.simpleMessage("有効"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("追加"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("リンクで追加"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("プロファイルを追加中…"),
    "homeAgoDays": m64,
    "homeAgoHours": m65,
    "homeAgoJustNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "homeAgoMinutes": m66,
    "homeAllServers": MessageLookupByLibrary.simpleMessage("すべてのサーバー"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("許可"),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage(
      "プロファイルが時間内に適用されませんでした",
    ),
    "homeApplying": MessageLookupByLibrary.simpleMessage("適用中…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("適用中…"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage("接続をキャンセル"),
    "homeCheckFailedText": m67,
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
    "homeCoreDownloaded": m68,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage("コアが起動しませんでした"),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("コア"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage("内蔵に戻す"),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("再起動"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "homeDeleteActiveText": m69,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "最後のプロファイルです: VPNはオフになります。",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "プロファイルとそのファイルは完全に削除されます。",
    ),
    "homeDeleteTitle": m70,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("診断"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("ドラッグ"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("空のプロファイル"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage(
      "ノードとルールを自分で作る",
    ),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("新しいプロファイル"),
    "homeErrCheckText": m71,
    "homeErrCheckTextPort": m72,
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
    "homeFirstConnect": m73,
    "homeGroupAuto": MessageLookupByLibrary.simpleMessage("自動"),
    "homeGroupBalance": MessageLookupByLibrary.simpleMessage("負荷分散"),
    "homeGroupFallback": MessageLookupByLibrary.simpleMessage("フォールバック"),
    "homeGroupManual": MessageLookupByLibrary.simpleMessage("手動"),
    "homeGroupRelay": MessageLookupByLibrary.simpleMessage("チェーン"),
    "homeGroupSection": m74,
    "homeGroups": m75,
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
    "homeNetworkWifi": m76,
    "homeNetworkWifiUnnamed": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "homeNoGroups": MessageLookupByLibrary.simpleMessage(
      "プロファイルが読み込まれるとグループが表示されます",
    ),
    "homeNoGroupsToPick": MessageLookupByLibrary.simpleMessage("選べるグループがありません"),
    "homeNoInternet": MessageLookupByLibrary.simpleMessage("インターネットなし"),
    "homeNoServersNotice": MessageLookupByLibrary.simpleMessage(
      "プロファイルにサーバーがありません — 通信はルールに従って直接送られます",
    ),
    "homeNodes": m77,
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
    "homePortWorks": m78,
    "homeProfileActions": m79,
    "homeProfileRefused": m80,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QRコード"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("カメラでスキャン"),
    "homeQuota": m81,
    "homeQuotaUntil": m82,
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
    "homeTunnelOnFor": m83,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("すべて更新"),
    "homeUpdateFailed": m84,
    "homeUpdatedAgo": m85,
    "homeUpdatedAgoTitle": m86,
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
    "hostsDesc": MessageLookupByLibrary.simpleMessage("ホストを追加"),
    "hoursAgo": m87,
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("アプリ内ログバッファ"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "最近のイベントをログ画面に保持します（内部バッファ、adb logcat とは別）",
    ),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "バックアップにWebDAVの認証情報を含める",
    ),
    "includeDavCredsInBackupDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトは無効。バックアップの保存先を信頼できる場合のみ有効にしてください。",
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
    "ipQualityIntro": m88,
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
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("有効化するとIPv6トラフィックを受信可能"),
    "ja": MessageLookupByLibrary.simpleMessage("日本語"),
    "justNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("測定中"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("遅延をテスト"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("ms"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage("遅延は未測定"),
    "launchAndBackground": MessageLookupByLibrary.simpleMessage("起動とバックグラウンド"),
    "layout": MessageLookupByLibrary.simpleMessage("レイアウト"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage("法務と免責事項"),
    "libActive": MessageLookupByLibrary.simpleMessage("有効"),
    "libAvailable": MessageLookupByLibrary.simpleMessage("利用可能"),
    "libBundled": MessageLookupByLibrary.simpleMessage("同梱（デフォルト）"),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("同梱"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("同梱"),
    "libDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "libInUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage("非対応(古いコア)"),
    "libInstalled": MessageLookupByLibrary.simpleMessage("インストール済み"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("インストール済み"),
    "libLoadError": MessageLookupByLibrary.simpleMessage("リリースの読み込みに失敗しました"),
    "libLoadFailed": m89,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage("アプリの更新が必要です"),
    "libNotAttached": m90,
    "libRefresh": MessageLookupByLibrary.simpleMessage("更新"),
    "libReset": MessageLookupByLibrary.simpleMessage("同梱版にリセット"),
    "libRunning": MessageLookupByLibrary.simpleMessage("動作中"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("特定できません"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "切り替えるとエンジンが再読み込みされ、現在の接続が切断されます。続行しますか？",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage("コアバージョンを切り替え"),
    "libUse": MessageLookupByLibrary.simpleMessage("使用"),
    "libraryVersion": MessageLookupByLibrary.simpleMessage("コアバージョン"),
    "libraryVersionDesc": MessageLookupByLibrary.simpleMessage(
      "mihomoコアのバージョンをダウンロードして切り替え",
    ),
    "license": MessageLookupByLibrary.simpleMessage("ライセンス"),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "list": MessageLookupByLibrary.simpleMessage("リスト"),
    "listen": MessageLookupByLibrary.simpleMessage("リスン"),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("ローカルにデータをバックアップ"),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "Wi-Fiネットワーク名を取得するため、Androidは位置情報の権限を必要とします。SSIDの読み取りにのみ使用し、座標は保存しません。",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage("位置情報の権限"),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "権限はありますが、端末の位置情報がオフです。Wi-Fiネットワーク名を読み取れるよう、システム設定で位置情報をオンにしてください。",
    ),
    "loggingDesc": MessageLookupByLibrary.simpleMessage(
      "logcat の詳細度、ファイルシンク、アプリ内バッファ",
    ),
    "loggingFileEnabled": MessageLookupByLibrary.simpleMessage("ファイルにログを書き込む"),
    "loggingFileEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "アプリ専用外部ディレクトリにローテーションされたファイルへ追記します",
    ),
    "loggingFileLevel": MessageLookupByLibrary.simpleMessage("ファイルレベル"),
    "loggingFileLevelDesc": MessageLookupByLibrary.simpleMessage(
      "ファイルシンクのフィルタ",
    ),
    "loggingFilePathLabel": MessageLookupByLibrary.simpleMessage("ファイルパス"),
    "loggingFileRotationHint": MessageLookupByLibrary.simpleMessage(
      "5 MB でローテーション、5 ファイル保持 (.log + .1 .. .4)",
    ),
    "loggingFileSection": MessageLookupByLibrary.simpleMessage("永続ファイル"),
    "loggingHintAdb": MessageLookupByLibrary.simpleMessage(
      "ADB ヒント: adb pull <ファイルパス> でルートなしにログを取得",
    ),
    "loggingInAppSection": MessageLookupByLibrary.simpleMessage("アプリ内ビューア"),
    "loggingLogcatLevel": MessageLookupByLibrary.simpleMessage("logcat レベル"),
    "loggingLogcatLevelDesc": MessageLookupByLibrary.simpleMessage(
      "常時 ON の logcat シンクのフィルタ。表示: adb logcat -s libclash:V libclash-stderr:V proxy:V Flint:V flutter:V",
    ),
    "loggingLogcatSection": MessageLookupByLibrary.simpleMessage(
      "Android logcat (adb)",
    ),
    "loggingOpenViewer": MessageLookupByLibrary.simpleMessage("ログビューアを開く"),
    "loggingSourceLevel": MessageLookupByLibrary.simpleMessage("ソースログレベル"),
    "loggingSourceLevelDesc": MessageLookupByLibrary.simpleMessage(
      "mihomo が出力する最大詳細度。下のシンクごとのフィルタはこれより上には設定できません。",
    ),
    "loggingSourceSection": MessageLookupByLibrary.simpleMessage("ソース"),
    "loggingTitle": MessageLookupByLibrary.simpleMessage("ロギング"),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("これはメッセージです。"),
    "min": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了せずに最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "戻るボタンでアプリを終了せずバックグラウンドに移動します",
    ),
    "minutesAgo": m91,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合ポート"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "monthsAgo": m92,
    "more": MessageLookupByLibrary.simpleMessage("詳細"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "nameserver": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("ドメイン解決用"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("ネームサーバーポリシー"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインごとのネームサーバー。複数はカンマで区切ります",
    ),
    "networkDesc": MessageLookupByLibrary.simpleMessage("ネットワーク関連設定の変更"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("ネットワーク検出"),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "ネットワーク例外、接続を確認してもう一度お試しください",
    ),
    "networkRulesActionNoProfile": MessageLookupByLibrary.simpleMessage(
      "切り替えない",
    ),
    "networkRulesActionProfile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "networkRulesActionShortLeave": MessageLookupByLibrary.simpleMessage("維持"),
    "networkRulesActionShortOff": MessageLookupByLibrary.simpleMessage("OFF"),
    "networkRulesActionShortOn": MessageLookupByLibrary.simpleMessage("ON"),
    "networkRulesAdd": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "networkRulesAddCondition": MessageLookupByLibrary.simpleMessage("条件を追加"),
    "networkRulesConditionAnyCellular": MessageLookupByLibrary.simpleMessage(
      "モバイル通信",
    ),
    "networkRulesConditionAnyEthernet": MessageLookupByLibrary.simpleMessage(
      "イーサネット",
    ),
    "networkRulesConditionAnyWifi": MessageLookupByLibrary.simpleMessage(
      "任意のWi-Fi",
    ),
    "networkRulesConditionEdit": MessageLookupByLibrary.simpleMessage("条件を編集"),
    "networkRulesConditionNegate": MessageLookupByLibrary.simpleMessage(
      "否定（反転）",
    ),
    "networkRulesConditionProfileIs": MessageLookupByLibrary.simpleMessage(
      "プロファイル: ",
    ),
    "networkRulesConditionWifiNamed": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi名を指定",
    ),
    "networkRulesConditionsLabel": MessageLookupByLibrary.simpleMessage("条件"),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "このルールを削除しますか?",
    ),
    "networkRulesDefaultActionTitle": MessageLookupByLibrary.simpleMessage(
      "一致するルールがない場合",
    ),
    "networkRulesDefaultLeave": MessageLookupByLibrary.simpleMessage("変更しない"),
    "networkRulesDefaultTurnOff": MessageLookupByLibrary.simpleMessage(
      "VPN をオフにする",
    ),
    "networkRulesDefaultTurnOn": MessageLookupByLibrary.simpleMessage(
      "VPN をオンにする",
    ),
    "networkRulesDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "networkRulesDisable": MessageLookupByLibrary.simpleMessage("無効にする"),
    "networkRulesEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "networkRulesEmpty": MessageLookupByLibrary.simpleMessage("最初のルールを追加"),
    "networkRulesEnable": MessageLookupByLibrary.simpleMessage(
      "ネットワークルールを有効にする",
    ),
    "networkRulesEnableShort": MessageLookupByLibrary.simpleMessage("有効にする"),
    "networkRulesInvalidRule": MessageLookupByLibrary.simpleMessage(
      "サポートされていない条件です。アプリを更新してください",
    ),
    "networkRulesJoinAnd": MessageLookupByLibrary.simpleMessage("かつ"),
    "networkRulesJoinOr": MessageLookupByLibrary.simpleMessage("または"),
    "networkRulesMatchAll": MessageLookupByLibrary.simpleMessage("すべて一致"),
    "networkRulesMatchAny": MessageLookupByLibrary.simpleMessage("いずれか一致"),
    "networkRulesNetNone": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "networkRulesNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "networkRulesNetWifiNamed": m93,
    "networkRulesOverrideActive": MessageLookupByLibrary.simpleMessage(
      "ネットワークが変わるまで手動選択を維持します",
    ),
    "networkRulesPermissionBanner": MessageLookupByLibrary.simpleMessage(
      "SSIDを照合するため、ネットワークルールにはWi-Fi権限が必要です",
    ),
    "networkRulesStatusLabel": MessageLookupByLibrary.simpleMessage("現在の判定"),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage("ネットワークルール"),
    "networkRulesVpnKeep": MessageLookupByLibrary.simpleMessage("維持"),
    "networkRulesVpnOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "networkRulesVpnOn": MessageLookupByLibrary.simpleMessage("オン"),
    "networkRulesWifiMatchContains": MessageLookupByLibrary.simpleMessage(
      "部分一致",
    ),
    "networkRulesWifiMatchExact": MessageLookupByLibrary.simpleMessage("完全一致"),
    "networkRulesWifiMatchPrefix": MessageLookupByLibrary.simpleMessage("前方一致"),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("ネットワーク速度"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("ニュートラル"),
    "noData": MessageLookupByLibrary.simpleMessage("データなし"),
    "noInfo": MessageLookupByLibrary.simpleMessage("情報なし"),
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
    "nullTip": m94,
    "numberTip": m95,
    "openSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "otherBuild": MessageLookupByLibrary.simpleMessage("別のビルド"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "override": MessageLookupByLibrary.simpleMessage("上書き"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNS上書き"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "コアが使う DNS をプロファイルとアプリのどちらにするかを決めます",
    ),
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
    "pinNowVia": m96,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("自動に戻す"),
    "pinnedNode": m97,
    "pirateIcon": MessageLookupByLibrary.simpleMessage("キャプテン・フリントのアイコン"),
    "pirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "OSが対応する範囲でランチャー、起動画面、タイル、通知に海賊アイコンを使用する",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "WebDAVをバインドしてください",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "スクリプト名を入力してください",
    ),
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("別のポートを入力してください"),
    "portTip": m98,
    "powerConnect": MessageLookupByLibrary.simpleMessage("接続"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("切断"),
    "preferH3": MessageLookupByLibrary.simpleMessage("H3を優先"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DOHのHTTP/3を優先使用"),
    "preview": MessageLookupByLibrary.simpleMessage("プレビュー"),
    "privacyAndSecurity": MessageLookupByLibrary.simpleMessage("プライバシーとセキュリティ"),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileGroupCount": m99,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されました。自動更新を無効化しますか？",
    ),
    "profileNodeCount": m100,
    "profiles": MessageLookupByLibrary.simpleMessage("プロファイル一覧"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイルの並び替え"),
    "project": MessageLookupByLibrary.simpleMessage("プロジェクト"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("プロキシネームサーバー"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシノード解決用ドメイン",
    ),
    "proxyNameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "プロキシネームサーバーポリシー",
    ),
    "proxyNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシサーバーの名前解決に使うドメインごとのネームサーバー。複数はカンマで区切ります",
    ),
    "pruneCache": MessageLookupByLibrary.simpleMessage("キャッシュの削除"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("純黒モード"),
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
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVにデータをバックアップ",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage("デフォルトに戻しますか？"),
    "resetSection": MessageLookupByLibrary.simpleMessage("リセット"),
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
    "resourcesUpToDate": MessageLookupByLibrary.simpleMessage("リソースは最新です"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルール尊重"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS接続がルールに従う（proxy-server-nameserverの設定が必要）",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("コアを再起動してもよろしいですか？"),
    "restore": MessageLookupByLibrary.simpleMessage("復元"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage("すべてのデータを復元する"),
    "restoreException": MessageLookupByLibrary.simpleMessage("復元例外"),
    "restoreFromFileDesc": MessageLookupByLibrary.simpleMessage(
      "ファイルを介してデータを復元する",
    ),
    "restoreFromWebDAVDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVを介してデータを復元する",
    ),
    "restoreOnlyProfiles": MessageLookupByLibrary.simpleMessage(
      "プロファイルのみを復元する",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("復元ストラテジー"),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage("互換"),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage("上書き"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage("復元に成功しました"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("ルートアドレス"),
    "routeAddressBypassPrivateHint": MessageLookupByLibrary.simpleMessage(
      "Bypass privateモードでは使用されません",
    ),
    "routeAddressDesc": MessageLookupByLibrary.simpleMessage("ルートアドレスを設定"),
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
    "routingGroupVia": m101,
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
    "routingServerCount": m102,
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
    "ruleNameOptional": MessageLookupByLibrary.simpleMessage("名前（任意）"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルール対象"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "script": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプトモード、外部拡張スクリプトを使用し、ワンクリックで設定を上書きする機能を提供",
    ),
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("スクリプトを更新しました"),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectedCountTitle": m103,
    "serverHttpError": m104,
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
    "srvModeChip": m105,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("プロキシなし"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage("すべてプロキシ経由"),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "srvNodeCount": m106,
    "srvPinNode": m107,
    "srvPinnedLine": m108,
    "srvPinnedVia": m109,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage("プロバイダーは更新中です"),
    "srvProviderDone": m110,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("ファイルから"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "組み込み、更新するものはありません",
    ),
    "srvProviderLoaded": m111,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "ローカルファイル、更新するものはありません",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "コアが読み込みを確認しなかったため、ファイルは読み込まれませんでした",
    ),
    "srvProviderNodeCount": m112,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "プロファイルが切り替わったため、ファイルは読み込まれませんでした",
    ),
    "srvProviderQuota": m113,
    "srvProviderRuleCount": m114,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("更新"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "コアが更新を確認しませんでした",
    ),
    "srvProviderUpdated": m115,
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
    "srvRuleFilePartial": m116,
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
    "srvSearchInGroups": m117,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage("選択中のノードを表示"),
    "srvSort": m118,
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
    "srvUnpinNode": m119,
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "標準モード、基本設定を上書きし、シンプルなルール追加機能を提供",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("VPNを開始中..."),
    "status": MessageLookupByLibrary.simpleMessage("ステータス"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("無効時はシステムDNSを使用"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("VPNを停止中..."),
    "style": MessageLookupByLibrary.simpleMessage("スタイル"),
    "subDaysLeft": m120,
    "subExpired": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "subHoursLeft": m121,
    "subRemaining": m122,
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "HTTPプロキシをVpnServiceに接続",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("タブ"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("タブアニメーション"),
    "tabAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "タブ間をスムーズにスライド(モバイルレイアウトのみ)",
    ),
    "tabHome": MessageLookupByLibrary.simpleMessage("ホーム"),
    "tabServers": MessageLookupByLibrary.simpleMessage("サーバー"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("設定"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP並列処理"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("TCP並列処理を許可"),
    "testUrl": MessageLookupByLibrary.simpleMessage("URLテスト"),
    "textScale": MessageLookupByLibrary.simpleMessage("テキストスケーリング"),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeColor": MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("ダークモードの設定、色の調整"),
    "themeMode": MessageLookupByLibrary.simpleMessage("テーマモード"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "toggle": MessageLookupByLibrary.simpleMessage("トグル"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("トーンスポット"),
    "tools": MessageLookupByLibrary.simpleMessage("ツール"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxyポート"),
    "traffic": MessageLookupByLibrary.simpleMessage("通信量"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("トラフィック使用量"),
    "transferConfirm": m123,
    "transferFrom": m124,
    "transferFromDesc": MessageLookupByLibrary.simpleMessage(
      "ここのすべてのプロファイルと設定が、あちらのデータに置き換わります",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage("データを移行しました"),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("不明なネットワークエラー"),
    "unnamed": MessageLookupByLibrary.simpleMessage("無題"),
    "upToDate": MessageLookupByLibrary.simpleMessage("最新バージョンです"),
    "updateAvailable": m125,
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
    "updateToVersion": m126,
    "updates": MessageLookupByLibrary.simpleMessage("アップデート"),
    "upload": MessageLookupByLibrary.simpleMessage("アップロード"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URL経由でプロファイルを取得"),
    "urlTip": m127,
    "useHosts": MessageLookupByLibrary.simpleMessage("ホストを使用"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムホストを使用"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "userAgentDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションとプロバイダーの更新時に送信されます",
    ),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "1行の印字可能なASCII文字のみ",
    ),
    "userInterface": MessageLookupByLibrary.simpleMessage("ユーザーインターフェース"),
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("ビブラント"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService経由で全システムトラフィックをルーティング",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "変更を適用するため再接続しています。アクティブな接続が一瞬途切れます。",
    ),
    "vpnSettings": MessageLookupByLibrary.simpleMessage("VPN設定"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV設定"),
    "yearsAgo": m128,
    "zh_CN": MessageLookupByLibrary.simpleMessage("簡体字中国語"),
  };
}
