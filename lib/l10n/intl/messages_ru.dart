// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(count) =>
      "${count} целей маршрутизации больше не существует после обновления";

  static String m1(overlaid, conflicts) =>
      "Маршрутизация приложений обновлена: ${overlaid} восстановлено, ${conflicts} оставлено ваших";

  static String m2(count) =>
      "${Intl.plural(count, one: '${count} день назад', few: '${count} дня назад', many: '${count} дней назад', other: '${count} дня назад')}";

  static String m3(label) =>
      "Вы уверены, что хотите удалить выбранные ${label}?";

  static String m4(label) => "Вы уверены, что хотите удалить текущий ${label}?";

  static String m5(label) => "${label}: подробности";

  static String m6(key, name) =>
      "«${name}», ${key}: ошибка в регулярном выражении";

  static String m7(name, section) =>
      "список «${name}» такого типа не подходит для настроек ${section}";

  static String m8(key, name, reason) => "узел «${name}», ${key}: ${reason}";

  static String m9(line) => "у правила «${line}» нет цели";

  static String m10(group) =>
      "Нельзя удалить: группа ${group} останется пустой, а на неё ссылаются правила";

  static String m11(node) =>
      "Нельзя удалить: через группу подключается узел ${node}";

  static String m12(number) =>
      "Нельзя удалить: на группу ссылается правило ${number}";

  static String m13(scenario) =>
      "Нельзя удалить: на группу ссылается сценарий ${scenario}";

  static String m14(section) =>
      "Нельзя удалить: на него ссылаются настройки ${section} профиля";

  static String m15(name, node) =>
      "Нельзя удалить: через ${name} подключается узел ${node}";

  static String m16(name) =>
      "Нельзя удалить: ${name} используется во «Всём остальном»";

  static String m17(name, number) =>
      "Нельзя удалить: ${name} используется в правиле ${number}";

  static String m18(name, scenario) =>
      "Нельзя удалить: ${name} используется в сценарии ${scenario}";

  static String m19(group) =>
      "Нельзя удалить: правила «Через VPN» в Переопределении идут через группу ${group}";

  static String m20(seconds) => "Проверка раз в ${seconds} с";

  static String m21(profile) => "${profile} · собранный конфиг";

  static String m22(error) => "Ядро не приняло: ${error}";

  static String m23(names) => "ссылаются друг на друга по кругу: ${names}";

  static String m24(next) =>
      "Это активный профиль: активным станет ${next}. Отменить это нельзя.";

  static String m25(name) => "Удалить ${name}?";

  static String m26(profile) => "Удалить ${profile}?";

  static String m27(count) => "Удалить (${count})";

  static String m28(name) => "Удалено: ${name}";

  static String m29(name) => "сценарий ${name}";

  static String m30(name) => "Дублировать ${name}";

  static String m31(name) => "Добавлена копия: ${name}";

  static String m32(count) =>
      "${Intl.plural(count, one: '${count} запись', few: '${count} записи', many: '${count} записей', other: '${count} записи')}";

  static String m33(profile) => "Сохранить ${profile} в файл";

  static String m34(profile) => "${profile} · для этого профиля";

  static String m35(name) => "из подписки ${name}";

  static String m36(count) =>
      "${Intl.plural(count, one: '${count} группа', few: '${count} группы', many: '${count} групп', other: '${count} группы')}";

  static String m37(profile) => "Группа · ${profile}";

  static String m38(field) => "Скрыть ${field}";

  static String m39(section) =>
      "Этот тип не подходит: список используется в настройках ${section} профиля";

  static String m40(number) =>
      "Нельзя переименовать: правило ${number} ссылается на список так, что поправить его можно только в YAML";

  static String m41(scenario) =>
      "Нельзя переименовать: сценарий ${scenario} ссылается на список так, что поправить его можно только в YAML";

  static String m42(profile) => "${profile} · Правила";

  static String m43(number) =>
      "Нельзя удалить: список используется в правиле ${number}";

  static String m44(scenario) =>
      "Нельзя удалить: список используется в сценарии ${scenario}";

  static String m45(name) => "в профиле нет ничего с именем «${name}»";

  static String m46(mode) => "режим ${mode}";

  static String m47(name) => "Ещё: ${name}";

  static String m48(profile) => "в ${profile}";

  static String m49(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m50(profile) => "Узел · ${profile}";

  static String m51(count) =>
      "${Intl.plural(count, one: 'Добавлен ${count} узел', few: 'Добавлено ${count} узла', many: 'Добавлено ${count} узлов', other: 'Добавлено ${count} узла')}";

  static String m52(mode) =>
      "Свои правила, которые переживут обновление · ${mode}";

  static String m53(path) => "путь ${path}";

  static String m54(mask) => "Ключ и short-id: ${mask}";

  static String m55(name) => "Убрать ${name} из группы";

  static String m56(count) =>
      "${Intl.plural(count, one: 'Удалено ${count} правило', few: 'Удалено ${count} правила', many: 'Удалено ${count} правил', other: 'Удалено ${count} правила')}";

  static String m57(field) => "Показать ${field}";

  static String m58(ago) => "Обновлён ${ago}";

  static String m59(number) => "Правило ${number}";

  static String m60(dest) => "Правила → ${dest}";

  static String m61(name, dest) => "Сценарий ${name} → ${dest}";

  static String m62(text, count) => "${text} и ещё ${count}";

  static String m63(profile) => "${profile} · правка";

  static String m64(label) => "${label} не может быть пустым";

  static String m65(label) => "Текущий ${label} уже существует";

  static String m66(upstream) =>
      "На основе ${upstream} (GPL-3.0), развивается независимо с 2026 · Без гарантий";

  static String m67(name) => "Открыть группу ${name}";

  static String m68(count) =>
      "${Intl.plural(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часа назад')}";

  static String m69(ip) =>
      "При проверке ${ip} будет отправлен по HTTPS в каждый из сервисов ниже, чтобы узнать его владельца, риск и тип сети.";

  static String m70(version) => "Ядро ${version}";

  static String m71(version) => "Выбранное ${version} не загрузилось";

  static String m72(version) => "Выбранное ${version} не подключилось";

  static String m73(count) =>
      "${Intl.plural(count, one: '${count} минута назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минуты назад')}";

  static String m74(count) =>
      "${Intl.plural(count, one: '${count} месяц назад', few: '${count} месяца назад', many: '${count} месяцев назад', other: '${count} месяца назад')}";

  static String m75(ssid) => "Wi-Fi «${ssid}»";

  static String m76(label) => "${label} пока отсутствуют";

  static String m77(label) => "${label} должно быть числом";

  static String m78(name) => "сейчас идёт через ${name}";

  static String m79(name) => "Закреплён ${name}";

  static String m80(label) => "${label} должен быть числом от 1024 до 49151";

  static String m81(count) => "${count} групп";

  static String m82(count) => "${count} узлов";

  static String m83(count) => "${count} правил";

  static String m84(count) => "${count} списков";

  static String m85(count) => "${count} сценариев";

  static String m86(count) => "${count} правил";

  static String m87(count) => "Серверов: ${count}";

  static String m88(count) => "Выбрано ${count} элементов";

  static String m89(code) => "Сервер ответил HTTP ${code}";

  static String m90(count) =>
      "${Intl.plural(count, one: 'остался ${count} день', few: 'осталось ${count} дня', many: 'осталось ${count} дней', other: 'осталось ${count} дня')}";

  static String m91(count) =>
      "${Intl.plural(count, one: 'остался ${count} час', few: 'осталось ${count} часа', many: 'осталось ${count} часов', other: 'осталось ${count} часа')}";

  static String m92(value) => "осталось ${value}";

  static String m93(app) =>
      "Заменить все данные здесь данными из ${app}? Разрешения Android выдаются каждому приложению отдельно, их спросят заново.";

  static String m94(app) => "Перенести из ${app}";

  static String m95(version) => "Доступен Flint ${version}";

  static String m96(version) => "Обновить до ${version}";

  static String m97(label) => "${label} должен быть URL";

  static String m98(count) =>
      "${Intl.plural(count, one: '${count} год назад', few: '${count} года назад', many: '${count} лет назад', other: '${count} года назад')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "actionApply": MessageLookupByLibrary.simpleMessage("Применить"),
    "actionBack": MessageLookupByLibrary.simpleMessage("Назад"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("Отменить"),
    "actionClear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "actionClose": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "actionDiscard": MessageLookupByLibrary.simpleMessage("Не сохранять"),
    "actionDone": MessageLookupByLibrary.simpleMessage("Готово"),
    "actionMore": MessageLookupByLibrary.simpleMessage("Ещё"),
    "actionReset": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "actionSave": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "add": MessageLookupByLibrary.simpleMessage("Добавить"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "addRule": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "addedRules": MessageLookupByLibrary.simpleMessage("Добавленные правила"),
    "address": MessageLookupByLibrary.simpleMessage("Адрес"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("Адрес сервера WebDAV"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите действительный адрес WebDAV",
    ),
    "advanced": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "agree": MessageLookupByLibrary.simpleMessage("Согласен"),
    "allApplications": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Разрешить приложениям обходить VPN",
    ),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Некоторые приложения могут обходить VPN при включении",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Разрешить LAN"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить доступ к прокси через локальную сеть",
    ),
    "appListRestrictedBody": MessageLookupByLibrary.simpleMessage(
      "Телефон скрывает от Flint часть установленных приложений. Разрешите «Список установленных приложений» в разрешениях Flint, чтобы видеть все.",
    ),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "appRoutingSearchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск приложений",
    ),
    "appearance": MessageLookupByLibrary.simpleMessage("Внешний вид"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Добавить системный DNS",
    ),
    "appendSystemDnsTip": MessageLookupByLibrary.simpleMessage(
      "Принудительно добавить системный DNS к конфигурации",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Приложение"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Изменение настроек, связанных с приложением",
    ),
    "auto": MessageLookupByLibrary.simpleMessage("Авто"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Проверять автоматически",
    ),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "Проверять релизы на GitHub раз в день",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Закрывать соединения при смене узла",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "После переключения прокси-узла активные соединения обрываются, чтобы новые шли через новый узел",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage(
      "Подключаться при открытии",
    ),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Туннель поднимается сразу при запуске приложения",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления (минуты)",
    ),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "Чтобы переключение работало в фоне, разрешите доступ к местоположению всегда.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Резервное копирование"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование и восстановление",
    ),
    "backupAndRestoreDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация данных через WebDAV или файлы",
    ),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "Копия сделана более новой версией приложения: сначала обновите это",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование успешно",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Привязать"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Обход домена"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Кэш поврежден. Хотите очистить его?",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage(
      "Проверить обновления",
    ),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage(
      "Проверка обновлений…",
    ),
    "clearData": MessageLookupByLibrary.simpleMessage("Очистить данные"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Цветовые схемы"),
    "comingSoon": MessageLookupByLibrary.simpleMessage("Скоро"),
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите очистить все данные?",
    ),
    "confirmDeleteWebDAV": MessageLookupByLibrary.simpleMessage(
      "Удалить настройки WebDAV?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите принудительно аварийно завершить работу ядра?",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "connecting": MessageLookupByLibrary.simpleMessage("Подключение..."),
    "connection": MessageLookupByLibrary.simpleMessage("Соединение"),
    "connections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр текущих данных о соединениях",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Связь："),
    "content": MessageLookupByLibrary.simpleMessage("Содержание"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Контентная тема"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Управление глобальными добавленными правилами",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Копировать ссылку"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Копирование успешно"),
    "core": MessageLookupByLibrary.simpleMessage("Ядро"),
    "coreDesc": MessageLookupByLibrary.simpleMessage(
      "Порты, IPv6, hosts, find-process, geodata loader, test URL",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Основной статус"),
    "crashReporting": MessageLookupByLibrary.simpleMessage("Отчёты о сбоях"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Тест на сбои"),
    "create": MessageLookupByLibrary.simpleMessage("Создать"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Время создания"),
    "cut": MessageLookupByLibrary.simpleMessage("Вырезать"),
    "dark": MessageLookupByLibrary.simpleMessage("Темный"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Панель управления"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Сервер имен по умолчанию",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Для разрешения DNS-сервера",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "delay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Тест задержки"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android-клиент на основе mihomo. Открытый исходный код, без рекламы и телеметрии.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Назначение"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Геолокация назначения",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("ASN назначения"),
    "details": m5,
    "detailsSection": MessageLookupByLibrary.simpleMessage("Подробности"),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("таймаут"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Опирается на сторонний API, только для справки",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "Добавляет экран разработчика с диагностическими действиями.",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика активирован.",
    ),
    "diagnostics": MessageLookupByLibrary.simpleMessage("Диагностика"),
    "direct": MessageLookupByLibrary.simpleMessage("Прямой"),
    "disclaimer": MessageLookupByLibrary.simpleMessage(
      "Отказ от ответственности",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint — свободное ПО с открытым исходным кодом под лицензией GNU GPL-3.0. Программа предоставляется «как есть», без каких-либо гарантий. Вы сами отвечаете за соблюдение применимого законодательства.",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("Отключено"),
    "dnsBehaviorSection": MessageLookupByLibrary.simpleMessage("Поведение"),
    "dnsCoreSection": MessageLookupByLibrary.simpleMessage("Ядро"),
    "dnsDesc": MessageLookupByLibrary.simpleMessage(
      "Обновление настроек, связанных с DNS",
    ),
    "dnsFakeIpSection": MessageLookupByLibrary.simpleMessage("Fake-IP"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS-перехват"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage(
      "Какие ключи перекрывать",
    ),
    "dnsOverrideKeysAll": MessageLookupByLibrary.simpleMessage(
      "Все: блок DNS приложения заменяет блок профиля",
    ),
    "dnsOverrideKeysNone": MessageLookupByLibrary.simpleMessage(
      "Пока никакие: DNS профиля остаётся как есть",
    ),
    "dnsOverrideKeysTip": MessageLookupByLibrary.simpleMessage(
      "Значения профиля заменяются только в отмеченных ключах. Изменённая настройка отмечается сама.",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS-запросы"),
    "dnsQueriesDesc": MessageLookupByLibrary.simpleMessage(
      "Последние DNS-запросы, обработанные ядром",
    ),
    "dnsServersSection": MessageLookupByLibrary.simpleMessage("Серверы"),
    "dnsSourceAppFallback": MessageLookupByLibrary.simpleMessage(
      "В профиле нет своего DNS, поэтому применяются настройки ниже",
    ),
    "dnsSourceAppOverride": MessageLookupByLibrary.simpleMessage(
      "Отмеченные ниже ключи DNS перекрывают профиль",
    ),
    "dnsSourceProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль задаёт свой DNS. Включите, чтобы применить отмеченные ниже ключи",
    ),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Вы хотите пропустить",
    ),
    "download": MessageLookupByLibrary.simpleMessage("Скачивание"),
    "edBAdd": MessageLookupByLibrary.simpleMessage("Добавить"),
    "edBAddByLink": MessageLookupByLibrary.simpleMessage(
      "Вставить ссылку или URL подписки",
    ),
    "edBAddByLinkSub": MessageLookupByLibrary.simpleMessage(
      "vless://, ss://, trojan://… Подписка добавит все свои узлы",
    ),
    "edBAddByQr": MessageLookupByLibrary.simpleMessage("QR-код"),
    "edBAddByQrSub": MessageLookupByLibrary.simpleMessage(
      "Отсканировать камерой",
    ),
    "edBAddManually": MessageLookupByLibrary.simpleMessage("Вручную"),
    "edBAddManuallySub": MessageLookupByLibrary.simpleMessage(
      "Заполнить адрес, порт и ключи",
    ),
    "edBAddNode": MessageLookupByLibrary.simpleMessage("Добавить узел"),
    "edBAddSubscription": MessageLookupByLibrary.simpleMessage(
      "Добавить подписку",
    ),
    "edBAddToGroup": MessageLookupByLibrary.simpleMessage("Добавить в группу"),
    "edBAlsoNodes": MessageLookupByLibrary.simpleMessage("Также узлы"),
    "edBApplyRefused": MessageLookupByLibrary.simpleMessage(
      "профиль с этой правкой не запустился, работает прежний",
    ),
    "edBApplyRefusedKeptNewer": MessageLookupByLibrary.simpleMessage(
      "профиль с этой правкой не запустился, а файл тем временем обновился: оставлен новый",
    ),
    "edBBadFilter": m6,
    "edBBadListKind": m7,
    "edBBadNode": m8,
    "edBBadRule": m9,
    "edBBlockedCascade": m10,
    "edBBlockedGroupChain": m11,
    "edBBlockedGroupFallback": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: на группу ссылается «Всё остальное»",
    ),
    "edBBlockedGroupRule": m12,
    "edBBlockedGroupScenario": m13,
    "edBBlockedLast": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: профиль останется без узлов или групп",
    ),
    "edBBlockedSection": m14,
    "edBBlockedServerChain": m15,
    "edBBlockedServerFallback": m16,
    "edBBlockedServerRule": m17,
    "edBBlockedServerScenario": m18,
    "edBBlockedVpnRules": m19,
    "edBCheckDefault": MessageLookupByLibrary.simpleMessage(
      "Проверка по умолчанию",
    ),
    "edBCheckEvery": m20,
    "edBCommaList": MessageLookupByLibrary.simpleMessage(
      "Значения через запятую",
    ),
    "edBCompiledSubtitle": m21,
    "edBContentsDomains": MessageLookupByLibrary.simpleMessage("Домены"),
    "edBContentsDomainsHint": MessageLookupByLibrary.simpleMessage(
      "Каждая строка — домен; поддомены совпадут тоже",
    ),
    "edBContentsIpHint": MessageLookupByLibrary.simpleMessage(
      "Каждая строка — IP-адрес или подсеть",
    ),
    "edBContentsMixed": MessageLookupByLibrary.simpleMessage("Смешанные"),
    "edBContentsMixedHint": MessageLookupByLibrary.simpleMessage(
      "Каждая строка — правило, например DOMAIN-SUFFIX,example.com",
    ),
    "edBCopied": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "edBCopy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "edBCoreRefused": m22,
    "edBCreateGroup": MessageLookupByLibrary.simpleMessage("Создать группу"),
    "edBCycle": m23,
    "edBDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "edBDeleteActiveProfileText": m24,
    "edBDeleteConfirm": m25,
    "edBDeleteLastProfileText": MessageLookupByLibrary.simpleMessage(
      "Это единственный профиль: VPN выключится. Отменить это нельзя.",
    ),
    "edBDeleteProfile": MessageLookupByLibrary.simpleMessage("Удалить профиль"),
    "edBDeleteProfileSubtitle": MessageLookupByLibrary.simpleMessage(
      "Спросит подтверждение",
    ),
    "edBDeleteProfileText": MessageLookupByLibrary.simpleMessage(
      "Профиль и его настройки удалятся. Отменить это нельзя.",
    ),
    "edBDeleteProfileTitle": m26,
    "edBDeleteSelected": m27,
    "edBDeleted": m28,
    "edBDestScenario": m29,
    "edBDuplicate": MessageLookupByLibrary.simpleMessage("Дублировать"),
    "edBDuplicateNode": m30,
    "edBDuplicated": m31,
    "edBEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "edBEntryCount": m32,
    "edBErrEntries": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одну запись",
    ),
    "edBErrFilter": MessageLookupByLibrary.simpleMessage(
      "Ошибка в регулярном выражении",
    ),
    "edBErrLink": MessageLookupByLibrary.simpleMessage("Введите ссылку"),
    "edBErrName": MessageLookupByLibrary.simpleMessage("Введите название"),
    "edBErrNameTaken": MessageLookupByLibrary.simpleMessage(
      "Такое имя уже есть",
    ),
    "edBErrNoMembers": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы один узел",
    ),
    "edBErrNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одну подписку",
    ),
    "edBErrPort": MessageLookupByLibrary.simpleMessage("Порт от 1 до 65535"),
    "edBErrRealityKey": MessageLookupByLibrary.simpleMessage(
      "Ключ Reality — 43 символа base64url",
    ),
    "edBErrRequired": MessageLookupByLibrary.simpleMessage(
      "Нужно для этого протокола",
    ),
    "edBErrServer": MessageLookupByLibrary.simpleMessage("Введите адрес"),
    "edBErrShortId": MessageLookupByLibrary.simpleMessage(
      "short-id — чётное число шестнадцатеричных цифр, до 16",
    ),
    "edBErrSsKey": MessageLookupByLibrary.simpleMessage(
      "Ключ не подходит к этому шифру",
    ),
    "edBErrUnsupported": MessageLookupByLibrary.simpleMessage(
      "Ядро не знает такого значения",
    ),
    "edBExport": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "edBExportSubtitle": m33,
    "edBExported": MessageLookupByLibrary.simpleMessage("Сохранено в файл"),
    "edBFieldCipher": MessageLookupByLibrary.simpleMessage("Шифр"),
    "edBFieldCongestion": MessageLookupByLibrary.simpleMessage(
      "Контроль перегрузки",
    ),
    "edBFieldDown": MessageLookupByLibrary.simpleMessage("Скорость загрузки"),
    "edBFieldFingerprint": MessageLookupByLibrary.simpleMessage("Отпечаток"),
    "edBFieldMode": MessageLookupByLibrary.simpleMessage("Режим"),
    "edBFieldName": MessageLookupByLibrary.simpleMessage("Название"),
    "edBFieldNetwork": MessageLookupByLibrary.simpleMessage("Сеть"),
    "edBFieldObfs": MessageLookupByLibrary.simpleMessage("Обфускация"),
    "edBFieldObfsPassword": MessageLookupByLibrary.simpleMessage(
      "Пароль обфускации",
    ),
    "edBFieldPacketEncoding": MessageLookupByLibrary.simpleMessage(
      "Кодирование пакетов",
    ),
    "edBFieldPassword": MessageLookupByLibrary.simpleMessage("Пароль"),
    "edBFieldPath": MessageLookupByLibrary.simpleMessage("Путь"),
    "edBFieldPort": MessageLookupByLibrary.simpleMessage("Порт"),
    "edBFieldRealityKey": MessageLookupByLibrary.simpleMessage(
      "Публичный ключ",
    ),
    "edBFieldServer": MessageLookupByLibrary.simpleMessage("Адрес"),
    "edBFieldServiceName": MessageLookupByLibrary.simpleMessage("Имя сервиса"),
    "edBFieldSkipCert": MessageLookupByLibrary.simpleMessage(
      "Не проверять сертификат",
    ),
    "edBFieldSni": MessageLookupByLibrary.simpleMessage("Имя сервера (SNI)"),
    "edBFieldType": MessageLookupByLibrary.simpleMessage("Тип"),
    "edBFieldUdpRelay": MessageLookupByLibrary.simpleMessage(
      "Режим UDP-ретрансляции",
    ),
    "edBFieldUp": MessageLookupByLibrary.simpleMessage("Скорость отдачи"),
    "edBFind": MessageLookupByLibrary.simpleMessage("Найти"),
    "edBFineTune": MessageLookupByLibrary.simpleMessage("Точнее"),
    "edBForThisProfile": m34,
    "edBFromSubscription": m35,
    "edBGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Правила для всех профилей",
    ),
    "edBGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "Общих правил пока нет",
    ),
    "edBGlobalRulesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Настройки › Расширенные",
    ),
    "edBGroupChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "Группа изменилась, пока была открыта (обновилась подписка?). Откройте её заново",
    ),
    "edBGroupCount": m36,
    "edBGroupMember": MessageLookupByLibrary.simpleMessage("группа"),
    "edBGroupMenu": MessageLookupByLibrary.simpleMessage(
      "Ещё: дублировать, удалить",
    ),
    "edBGroupSubtitle": m37,
    "edBGroupYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "Группа · YAML",
    ),
    "edBGroupsEmpty": MessageLookupByLibrary.simpleMessage("Групп пока нет"),
    "edBGroupsEmptyText": MessageLookupByLibrary.simpleMessage(
      "Группа выбирает узел для правил: сама или по вашему выбору",
    ),
    "edBGroupsTitle": MessageLookupByLibrary.simpleMessage("Группы"),
    "edBHideField": m38,
    "edBHowToPick": MessageLookupByLibrary.simpleMessage("Как выбирать узел"),
    "edBLinkField": MessageLookupByLibrary.simpleMessage("Ссылка или URL"),
    "edBListByLink": MessageLookupByLibrary.simpleMessage("По ссылке"),
    "edBListChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "Список изменился, пока был открыт (обновилась подписка?). Откройте его заново",
    ),
    "edBListContents": MessageLookupByLibrary.simpleMessage("Что внутри"),
    "edBListEntries": MessageLookupByLibrary.simpleMessage("Записи"),
    "edBListEntriesHint": MessageLookupByLibrary.simpleMessage(
      "По одной в строке",
    ),
    "edBListFromFile": MessageLookupByLibrary.simpleMessage("Из файла"),
    "edBListKindBlocked": m39,
    "edBListLink": MessageLookupByLibrary.simpleMessage("Ссылка"),
    "edBListLoadFile": MessageLookupByLibrary.simpleMessage(
      "Загрузить из файла",
    ),
    "edBListLocalFile": MessageLookupByLibrary.simpleMessage(
      "Файл рядом с профилем",
    ),
    "edBListLocalFileHint": MessageLookupByLibrary.simpleMessage(
      "Записи лежат в файле; здесь меняется только, что внутри",
    ),
    "edBListMixedMrs": MessageLookupByLibrary.simpleMessage(
      "В файле .mrs только домены или только IP. Выберите, что внутри",
    ),
    "edBListNotLoaded": MessageLookupByLibrary.simpleMessage(
      "Посчитается, когда профиль подключён",
    ),
    "edBListRenameBlockedRule": m40,
    "edBListRenameBlockedScenario": m41,
    "edBListSource": MessageLookupByLibrary.simpleMessage("Откуда"),
    "edBListSubtitle": m42,
    "edBListTitle": MessageLookupByLibrary.simpleMessage("Список"),
    "edBListUsedByRule": m43,
    "edBListUsedByScenario": m44,
    "edBMissingReference": m45,
    "edBModeAuto": MessageLookupByLibrary.simpleMessage("Авто"),
    "edBModeAutoHint": MessageLookupByLibrary.simpleMessage(
      "Сам берёт узел с наименьшей задержкой",
    ),
    "edBModeFallback": MessageLookupByLibrary.simpleMessage("Резерв"),
    "edBModeFallbackHint": MessageLookupByLibrary.simpleMessage(
      "Берёт первый рабочий узел по порядку",
    ),
    "edBModeManual": MessageLookupByLibrary.simpleMessage("Вручную"),
    "edBModeManualHint": MessageLookupByLibrary.simpleMessage(
      "Узел выбираете вы на вкладке «Серверы»",
    ),
    "edBModeScript": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "edBModeStandard": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "edBModeValue": m46,
    "edBMoreFor": m47,
    "edBMoreOptions": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "edBMoreTitle": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "edBMoveDown": MessageLookupByLibrary.simpleMessage("Ниже"),
    "edBMoveUp": MessageLookupByLibrary.simpleMessage("Выше"),
    "edBNewGroup": MessageLookupByLibrary.simpleMessage("Новая группа"),
    "edBNewList": MessageLookupByLibrary.simpleMessage("Новый список"),
    "edBNewNode": MessageLookupByLibrary.simpleMessage("Новый узел"),
    "edBNoSubscriptions": MessageLookupByLibrary.simpleMessage(
      "В профиле нет подписок",
    ),
    "edBNodeAddCrumb": m48,
    "edBNodeChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "Узел изменился, пока был открыт (обновилась подписка?). Откройте его заново",
    ),
    "edBNodeCount": m49,
    "edBNodeSubtitle": m50,
    "edBNodeYamlSubtitle": MessageLookupByLibrary.simpleMessage("Узел · YAML"),
    "edBNodesAdded": m51,
    "edBNodesEmpty": MessageLookupByLibrary.simpleMessage("Узлов пока нет"),
    "edBNodesEmptyText": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку или подписку либо заполните узел вручную",
    ),
    "edBNodesSearchHint": MessageLookupByLibrary.simpleMessage("Поиск узлов"),
    "edBNodesTitle": MessageLookupByLibrary.simpleMessage("Узлы"),
    "edBNoneYet": MessageLookupByLibrary.simpleMessage("пока нет"),
    "edBNotSavedTitle": MessageLookupByLibrary.simpleMessage("Не сохранено"),
    "edBNotSet": MessageLookupByLibrary.simpleMessage("не задано"),
    "edBNotUsed": MessageLookupByLibrary.simpleMessage("Пока не используется"),
    "edBNothingFound": MessageLookupByLibrary.simpleMessage(
      "Ничего не найдено",
    ),
    "edBNothingToAdd": MessageLookupByLibrary.simpleMessage("Всё уже в группе"),
    "edBOnUpdateApps": MessageLookupByLibrary.simpleMessage(
      "Маршруты приложений",
    ),
    "edBOnUpdateReplace": MessageLookupByLibrary.simpleMessage("заменятся"),
    "edBOnUpdateReplaced": MessageLookupByLibrary.simpleMessage(
      "Узлы, группы, правила, сценарии и списки из подписки — с вашими правками",
    ),
    "edBOnUpdateRules": MessageLookupByLibrary.simpleMessage(
      "Правила на этом экране",
    ),
    "edBOnUpdateStay": MessageLookupByLibrary.simpleMessage("останутся"),
    "edBOnUpdateTitle": MessageLookupByLibrary.simpleMessage(
      "При обновлении по ссылке",
    ),
    "edBOpenNodeYaml": MessageLookupByLibrary.simpleMessage(
      "Открыть YAML узла",
    ),
    "edBOverride": MessageLookupByLibrary.simpleMessage("Переопределение"),
    "edBOverrideSubtitle": m52,
    "edBOwnRules": MessageLookupByLibrary.simpleMessage("Свои правила"),
    "edBPathValue": m53,
    "edBProfileChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "Профиль изменился, пока шло сохранение. Откройте его заново и повторите правку",
    ),
    "edBRealitySubtitle": m54,
    "edBRedoStep": MessageLookupByLibrary.simpleMessage("Повторить"),
    "edBRefreshList": MessageLookupByLibrary.simpleMessage("Обновить список"),
    "edBRemoveFromGroup": m55,
    "edBResult": MessageLookupByLibrary.simpleMessage("Итог"),
    "edBRuleBadValue": MessageLookupByLibrary.simpleMessage(
      "Не подходит для этого типа",
    ),
    "edBRuleDeleted": MessageLookupByLibrary.simpleMessage("Правило удалено"),
    "edBRuleEdit": MessageLookupByLibrary.simpleMessage("Правило"),
    "edBRuleMoved": MessageLookupByLibrary.simpleMessage("Правило перемещено"),
    "edBRuleNew": MessageLookupByLibrary.simpleMessage("Новое правило"),
    "edBRuleType": MessageLookupByLibrary.simpleMessage("Тип правила"),
    "edBRuleValue": MessageLookupByLibrary.simpleMessage(
      "Адрес, IP, страна или приложение",
    ),
    "edBRuleWhere": MessageLookupByLibrary.simpleMessage("Куда"),
    "edBRulesDeleted": m56,
    "edBSaved": MessageLookupByLibrary.simpleMessage("Сохранено"),
    "edBScriptHint": MessageLookupByLibrary.simpleMessage(
      "Скрипт получает собранный конфиг и может его изменить. Сам профиль не меняется.",
    ),
    "edBScriptPickAnother": MessageLookupByLibrary.simpleMessage(
      "Выбранный скрипт не работает, поэтому режим ещё не включён. Выберите другой",
    ),
    "edBScripts": MessageLookupByLibrary.simpleMessage("Скрипты"),
    "edBScriptsEmpty": MessageLookupByLibrary.simpleMessage(
      "Скриптов пока нет",
    ),
    "edBScriptsManage": MessageLookupByLibrary.simpleMessage(
      "Управлять скриптами",
    ),
    "edBSectionTls": MessageLookupByLibrary.simpleMessage("Шифрование"),
    "edBSelect": MessageLookupByLibrary.simpleMessage("Выбрать"),
    "edBSelectAll": MessageLookupByLibrary.simpleMessage("Все"),
    "edBShow": MessageLookupByLibrary.simpleMessage("Показать"),
    "edBShowField": m57,
    "edBSourcePick": MessageLookupByLibrary.simpleMessage("Выбрать узлы"),
    "edBSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "Из подписки",
    ),
    "edBStandardHint": MessageLookupByLibrary.simpleMessage(
      "Ваши правила добавляются к профилю и проверяются раньше его правил. Сам профиль не меняется.",
    ),
    "edBSubscriptionsSection": MessageLookupByLibrary.simpleMessage(
      "Из подписок",
    ),
    "edBTransport": MessageLookupByLibrary.simpleMessage("Транспорт"),
    "edBUndoConflict": MessageLookupByLibrary.simpleMessage(
      "Отменить нельзя: профиль уже изменился",
    ),
    "edBUndoStep": MessageLookupByLibrary.simpleMessage("Шаг назад"),
    "edBUnknownType": MessageLookupByLibrary.simpleMessage(
      "Форма не знает этот протокол: остальные поля правьте в YAML",
    ),
    "edBUpdatedAgo": m58,
    "edBUsed": MessageLookupByLibrary.simpleMessage("Используется"),
    "edBUsedInRule": m59,
    "edBUsedInRules": m60,
    "edBUsedInScenario": m61,
    "edBUsedMore": m62,
    "edBYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "edBYamlEditing": m63,
    "edBYamlMenu": MessageLookupByLibrary.simpleMessage(
      "Ещё: копировать, экспорт",
    ),
    "edBYamlNotMap": MessageLookupByLibrary.simpleMessage("Нужен YAML-словарь"),
    "edBYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "Просмотр и правка профиля целиком",
    ),
    "edBYamlUpdateWarning": MessageLookupByLibrary.simpleMessage(
      "Обновление по ссылке перезапишет правки. Постоянные — в ",
    ),
    "edBYamlUpdateWarningLink": MessageLookupByLibrary.simpleMessage(
      "Переопределении",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editRule": MessageLookupByLibrary.simpleMessage("Редактировать правило"),
    "emptyTip": m64,
    "en": MessageLookupByLibrary.simpleMessage("Английский"),
    "engine": MessageLookupByLibrary.simpleMessage("Движок"),
    "entries": MessageLookupByLibrary.simpleMessage(" записей"),
    "existsTip": m65,
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "expand": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Экспорт логов"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивные"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("Внешнее получение"),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Фильтр Fakeip"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Диапазон Fakeip"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Точная передача"),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Прямая загрузка профиля"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Файл был изменен. Хотите сохранить изменения?",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage(
      "Режим поиска процесса",
    ),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage(
      "Для каждого соединения",
    ),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Используется, только если в YAML профиля не задан find-process-mode. Поиск приложения для каждого соединения расходует батарею.",
    ),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("Выключен"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage(
      "Только когда нужно правилам",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите принудительно перезапустить ядро?",
    ),
    "forkOf": m66,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Фруктовый микс"),
    "generalSettings": MessageLookupByLibrary.simpleMessage("Общие настройки"),
    "geoAutoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "geoDatabases": MessageLookupByLibrary.simpleMessage("Гео-базы"),
    "geoDatabasesDesc": MessageLookupByLibrary.simpleMessage(
      "Обновление GeoIP, GeoSite, MMDB, ASN",
    ),
    "geoUpdateDaily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "geoUpdateEvery3Days": MessageLookupByLibrary.simpleMessage("Каждые 3 дня"),
    "geoUpdateOff": MessageLookupByLibrary.simpleMessage("Выкл"),
    "geoUpdateWeekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Режим низкого потребления памяти для геоданных",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Включение будет использовать загрузчик геоданных с низким потреблением памяти",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Глобальный"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "groupNow": MessageLookupByLibrary.simpleMessage("сейчас"),
    "groupOpen": m67,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Хотите сохранить изменения в кэше?",
    ),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Прятать из недавних задач",
    ),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Иконка не показывается в списке недавних приложений, когда оно уходит в фон",
    ),
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hosts": MessageLookupByLibrary.simpleMessage("Хосты"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("Добавить Hosts"),
    "hoursAgo": m68,
    "iconStyle": MessageLookupByLibrary.simpleMessage("Стиль иконки"),
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Импорт из URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("Внутренний журнал"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "Хранить последние события на экране Логи (внутренний буфер, не Android logcat)",
    ),
    "inUse": MessageLookupByLibrary.simpleMessage("Сейчас"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "Включить учётные данные WebDAV в резервную копию",
    ),
    "includeDavCredsInBackupDesc": MessageLookupByLibrary.simpleMessage(
      "По умолчанию выключено. Включайте, только если доверяете хранилищу, где будет лежать бэкап.",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage(
      "Долгосрочное действие",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Внутренний IP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Неверный файл резервной копии",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP-адрес"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage(
      "Жалобы на злоупотребления",
    ),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Прокси"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Метки"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Организация"),
    "ipQualityCheck": MessageLookupByLibrary.simpleMessage(
      "Проверка качества IP",
    ),
    "ipQualityCheckAction": MessageLookupByLibrary.simpleMessage("Проверить"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Ни один сервис не ответил",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Хорошее"),
    "ipQualityIntro": m69,
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Качество"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Обычное"),
    "ipQualityResult": MessageLookupByLibrary.simpleMessage("Результат"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("Рискованное"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Сервисы"),
    "ipSourceFailed": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "IP не совпадает",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("Тип не определён"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage(
      "Превышен лимит запросов",
    ),
    "ipType": MessageLookupByLibrary.simpleMessage("Тип"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Корпоративный"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Хостинг"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Мобильный"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Домашний"),
    "ipv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "При включении будет возможно получать IPv6 трафик",
    ),
    "ja": MessageLookupByLibrary.simpleMessage("Японский"),
    "justNow": MessageLookupByLibrary.simpleMessage("Только что"),
    "key": MessageLookupByLibrary.simpleMessage("Ключ"),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("измеряем"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("Проверить задержку"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("таймаут"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("мс"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage(
      "Задержка не измерялась",
    ),
    "launchAndBackground": MessageLookupByLibrary.simpleMessage("Запуск и фон"),
    "layout": MessageLookupByLibrary.simpleMessage("Макет"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Правовая информация",
    ),
    "libActive": MessageLookupByLibrary.simpleMessage("Активно"),
    "libAvailable": MessageLookupByLibrary.simpleMessage("Доступно"),
    "libBundled": MessageLookupByLibrary.simpleMessage(
      "Встроенное (по умолчанию)",
    ),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("Встроенное"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("Встроенное"),
    "libCore": m70,
    "libDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "libInUse": MessageLookupByLibrary.simpleMessage("Используется"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage(
      "Несовместимо (устаревшее ядро)",
    ),
    "libInstalled": MessageLookupByLibrary.simpleMessage("Установлено"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("Установлено"),
    "libLoadError": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить релизы",
    ),
    "libLoadFailed": m71,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Требуется обновление приложения",
    ),
    "libNotAttached": m72,
    "libRefresh": MessageLookupByLibrary.simpleMessage("Обновить"),
    "libReset": MessageLookupByLibrary.simpleMessage("Сбросить на встроенное"),
    "libRunning": MessageLookupByLibrary.simpleMessage("Работает"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удалось определить",
    ),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "Переключение перезапустит ядро и разорвёт текущее соединение. Продолжить?",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Переключить версию ядра",
    ),
    "libUse": MessageLookupByLibrary.simpleMessage("Использовать"),
    "libraryVersion": MessageLookupByLibrary.simpleMessage("Версия ядра"),
    "libraryVersionDesc": MessageLookupByLibrary.simpleMessage(
      "Загрузка и переключение версии ядра mihomo",
    ),
    "license": MessageLookupByLibrary.simpleMessage("Лицензия"),
    "light": MessageLookupByLibrary.simpleMessage("Светлый"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "listen": MessageLookupByLibrary.simpleMessage("Слушать"),
    "local": MessageLookupByLibrary.simpleMessage("Локальный"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование локальных данных на локальный диск",
    ),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "Чтобы определять имя Wi-Fi сети, Android требует разрешение на местоположение. Мы используем его только для чтения имени точки и не сохраняем координаты.",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Разрешение на геолокацию",
    ),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "Разрешение выдано, но геолокация на устройстве выключена. Включите её в системных настройках, чтобы можно было читать имя Wi-Fi-сети.",
    ),
    "loggingDesc": MessageLookupByLibrary.simpleMessage(
      "Уровень logcat, файловый sink, внутренний буфер",
    ),
    "loggingFileEnabled": MessageLookupByLibrary.simpleMessage(
      "Писать лог в файл",
    ),
    "loggingFileEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "Дописывать события в файл с ротацией во внешней директории приложения",
    ),
    "loggingFileLevel": MessageLookupByLibrary.simpleMessage("Уровень файла"),
    "loggingFileLevelDesc": MessageLookupByLibrary.simpleMessage(
      "Фильтр для файлового sink\'а",
    ),
    "loggingFilePathLabel": MessageLookupByLibrary.simpleMessage(
      "Путь к файлу",
    ),
    "loggingFileRotationHint": MessageLookupByLibrary.simpleMessage(
      "Ротация при 5 МБ, хранится 5 файлов (.log + .1 .. .4)",
    ),
    "loggingFileSection": MessageLookupByLibrary.simpleMessage(
      "Постоянный файл",
    ),
    "loggingHintAdb": MessageLookupByLibrary.simpleMessage(
      "Подсказка ADB: adb pull <путь к файлу>, забрать лог на компьютер без root",
    ),
    "loggingInAppSection": MessageLookupByLibrary.simpleMessage(
      "Внутренний просмотр",
    ),
    "loggingLogcatLevel": MessageLookupByLibrary.simpleMessage(
      "Уровень logcat",
    ),
    "loggingLogcatLevelDesc": MessageLookupByLibrary.simpleMessage(
      "Фильтр для всегда-включённого logcat sink\'а. Смотреть: adb logcat -s libclash:V libclash-stderr:V proxy:V Flint:V flutter:V",
    ),
    "loggingLogcatSection": MessageLookupByLibrary.simpleMessage(
      "Android logcat (adb)",
    ),
    "loggingOpenViewer": MessageLookupByLibrary.simpleMessage(
      "Открыть просмотр логов",
    ),
    "loggingSourceLevel": MessageLookupByLibrary.simpleMessage(
      "Уровень источника",
    ),
    "loggingSourceLevelDesc": MessageLookupByLibrary.simpleMessage(
      "Максимальная детализация, которую отдаёт mihomo. Фильтры sink\'ов ниже не могут поднять её выше.",
    ),
    "loggingSourceSection": MessageLookupByLibrary.simpleMessage("Источник"),
    "loggingTitle": MessageLookupByLibrary.simpleMessage("Логирование"),
    "logs": MessageLookupByLibrary.simpleMessage("Логи"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("Записи захвата логов"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест журналов"),
    "loose": MessageLookupByLibrary.simpleMessage("Свободный"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Информация о памяти"),
    "messageTest": MessageLookupByLibrary.simpleMessage(
      "Тестирование сообщения",
    ),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("Это сообщение."),
    "min": MessageLookupByLibrary.simpleMessage("Мин"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Сворачивать вместо выхода",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "По кнопке «Назад» приложение уходит в фон, а не закрывается",
    ),
    "minutesAgo": m73,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "monthsAgo": m74,
    "more": MessageLookupByLibrary.simpleMessage("Еще"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("Имя"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Сервер имен"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Для разрешения домена",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика сервера имен",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "DNS-серверы для доменов; несколько разделяйте запятыми",
    ),
    "networkDesc": MessageLookupByLibrary.simpleMessage(
      "Изменение настроек, связанных с сетью",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage(
      "Обнаружение сети",
    ),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети, проверьте соединение и попробуйте еще раз",
    ),
    "networkRulesActionNoProfile": MessageLookupByLibrary.simpleMessage(
      "Не переключать",
    ),
    "networkRulesActionProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль",
    ),
    "networkRulesActionShortLeave": MessageLookupByLibrary.simpleMessage(
      "ОСТАВИТЬ",
    ),
    "networkRulesActionShortOff": MessageLookupByLibrary.simpleMessage("ВЫКЛ"),
    "networkRulesActionShortOn": MessageLookupByLibrary.simpleMessage("ВКЛ"),
    "networkRulesAdd": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "networkRulesAddCondition": MessageLookupByLibrary.simpleMessage(
      "Добавить условие",
    ),
    "networkRulesConditionAnyCellular": MessageLookupByLibrary.simpleMessage(
      "Мобильная сеть",
    ),
    "networkRulesConditionAnyEthernet": MessageLookupByLibrary.simpleMessage(
      "Ethernet",
    ),
    "networkRulesConditionAnyWifi": MessageLookupByLibrary.simpleMessage(
      "Любая Wi-Fi",
    ),
    "networkRulesConditionEdit": MessageLookupByLibrary.simpleMessage(
      "Изменить условие",
    ),
    "networkRulesConditionNegate": MessageLookupByLibrary.simpleMessage(
      "НЕ (инверсия)",
    ),
    "networkRulesConditionProfileIs": MessageLookupByLibrary.simpleMessage(
      "Профиль: ",
    ),
    "networkRulesConditionWifiNamed": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi с именем",
    ),
    "networkRulesConditionsLabel": MessageLookupByLibrary.simpleMessage(
      "Условия",
    ),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "Удалить правило?",
    ),
    "networkRulesDefaultActionTitle": MessageLookupByLibrary.simpleMessage(
      "Когда ни одно правило не совпало",
    ),
    "networkRulesDefaultLeave": MessageLookupByLibrary.simpleMessage(
      "Не трогать",
    ),
    "networkRulesDefaultTurnOff": MessageLookupByLibrary.simpleMessage(
      "Выключить VPN",
    ),
    "networkRulesDefaultTurnOn": MessageLookupByLibrary.simpleMessage(
      "Включить VPN",
    ),
    "networkRulesDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "networkRulesDisable": MessageLookupByLibrary.simpleMessage("Выключить"),
    "networkRulesEdit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "networkRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "Добавьте первое правило",
    ),
    "networkRulesEnable": MessageLookupByLibrary.simpleMessage(
      "Включить правила по сети",
    ),
    "networkRulesEnableShort": MessageLookupByLibrary.simpleMessage("Включить"),
    "networkRulesInvalidRule": MessageLookupByLibrary.simpleMessage(
      "Условие не поддерживается, обновите приложение",
    ),
    "networkRulesJoinAnd": MessageLookupByLibrary.simpleMessage("И"),
    "networkRulesJoinOr": MessageLookupByLibrary.simpleMessage("ИЛИ"),
    "networkRulesMatchAll": MessageLookupByLibrary.simpleMessage("Все условия"),
    "networkRulesMatchAny": MessageLookupByLibrary.simpleMessage("Любое из"),
    "networkRulesNetNone": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "networkRulesNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "networkRulesNetWifiNamed": m75,
    "networkRulesOverrideActive": MessageLookupByLibrary.simpleMessage(
      "Ручной выбор сохраняется до смены сети",
    ),
    "networkRulesPermissionBanner": MessageLookupByLibrary.simpleMessage(
      "Сетевым правилам нужно разрешение для определения Wi-Fi-сетей",
    ),
    "networkRulesStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Текущее решение",
    ),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage(
      "Правила по сети",
    ),
    "networkRulesVpnKeep": MessageLookupByLibrary.simpleMessage("Оставить"),
    "networkRulesVpnOff": MessageLookupByLibrary.simpleMessage("Выключить"),
    "networkRulesVpnOn": MessageLookupByLibrary.simpleMessage("Включить"),
    "networkRulesWifiMatchContains": MessageLookupByLibrary.simpleMessage(
      "содержит",
    ),
    "networkRulesWifiMatchExact": MessageLookupByLibrary.simpleMessage("точно"),
    "networkRulesWifiMatchPrefix": MessageLookupByLibrary.simpleMessage(
      "начинается с",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Скорость сети"),
    "networkType": MessageLookupByLibrary.simpleMessage("Тип сети"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Нейтральные"),
    "noData": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "noInfo": MessageLookupByLibrary.simpleMessage("Нет информации"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "noProxy": MessageLookupByLibrary.simpleMessage("Нет доступных прокси"),
    "noResolve": MessageLookupByLibrary.simpleMessage("Не разрешать IP"),
    "none": MessageLookupByLibrary.simpleMessage("Нет"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Текущая группа прокси не может быть выбрана.",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Нет профиля, пожалуйста, добавьте профиль",
    ),
    "nullTip": m76,
    "numberTip": m77,
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Только иконка"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "otherBuild": MessageLookupByLibrary.simpleMessage("Другая сборка"),
    "outboundMode": MessageLookupByLibrary.simpleMessage(
      "Режим исходящего трафика",
    ),
    "override": MessageLookupByLibrary.simpleMessage("Переопределить"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Переопределить DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Определяет, чей DNS использует ядро: профиля или приложения",
    ),
    "overrideScript": MessageLookupByLibrary.simpleMessage(
      "Скрипт переопределения",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Палитра"),
    "password": MessageLookupByLibrary.simpleMessage("Пароль"),
    "paste": MessageLookupByLibrary.simpleMessage("Вставить"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("Есть изменения"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("Не сейчас"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage(
      "Требуется разрешение",
    ),
    "pinAction": MessageLookupByLibrary.simpleMessage("Закрепить"),
    "pinNowVia": m78,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Вернуть авто"),
    "pinned": MessageLookupByLibrary.simpleMessage("Закреплён"),
    "pinnedNode": m79,
    "pirateIcon": MessageLookupByLibrary.simpleMessage(
      "Иконка капитана Флинта",
    ),
    "pirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать пиратскую иконку в лаунчере, на заставке, в плитке и уведомлениях (где позволяет система)",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, привяжите WebDAV",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите название скрипта",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Введите другой порт",
    ),
    "portTip": m80,
    "powerConnect": MessageLookupByLibrary.simpleMessage("Подключить"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Отключить"),
    "preferH3": MessageLookupByLibrary.simpleMessage("Предпочитать H3"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Приоритетное использование HTTP/3 для DOH",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Предпросмотр"),
    "privacyAndSecurity": MessageLookupByLibrary.simpleMessage(
      "Приватность и безопасность",
    ),
    "process": MessageLookupByLibrary.simpleMessage("процесс"),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Пожалуйста, введите действительный формат интервала времени",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Пожалуйста, введите интервал времени для автообновления",
        ),
    "profileGroupCount": m81,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Профиль был изменен. Хотите отключить автообновление?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите имя профиля",
    ),
    "profileNodeCount": m82,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите действительный URL профиля",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите URL профиля",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "project": MessageLookupByLibrary.simpleMessage("Проект"),
    "providers": MessageLookupByLibrary.simpleMessage("Провайдеры"),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Цепочки прокси"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Группа прокси"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage(
      "Прокси-сервер имен",
    ),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Домен для разрешения прокси-узлов",
    ),
    "proxyNameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика прокси-сервера имен",
    ),
    "proxyNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "DNS-серверы для доменов прокси-серверов; несколько разделяйте запятыми",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Провайдеры прокси"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Чисто черный режим"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "QR-код прочитан, но это не подписка, ссылка или конфиг",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage(
      "На картинке не найден QR-код",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR-код"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканируйте QR-код для получения профиля",
    ),
    "quickStartFailedBody": MessageLookupByLibrary.simpleMessage(
      "Ключ подключился, но страницы не открываются.",
    ),
    "quickStartFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Не удалось выйти в интернет через этот ключ",
    ),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("Импортировано"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage(
      "В том, что вы вставили, серверы не найдены",
    ),
    "quickStartPasteHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку, QR или код от провайдера",
    ),
    "quickStartPasteKey": MessageLookupByLibrary.simpleMessage("Вставьте ключ"),
    "quickStartTryAgain": MessageLookupByLibrary.simpleMessage(
      "Попробовать снова",
    ),
    "quickStartUseDifferent": MessageLookupByLibrary.simpleMessage(
      "Другой ключ",
    ),
    "quickStartVerified": MessageLookupByLibrary.simpleMessage("проверено"),
    "quickStartVerifying": MessageLookupByLibrary.simpleMessage(
      "Проверяем подключение...",
    ),
    "quickTileAdded": MessageLookupByLibrary.simpleMessage("Кнопка на месте"),
    "quickTileCollapsePanel": MessageLookupByLibrary.simpleMessage(
      "Сворачивать шторку после нажатия",
    ),
    "quickTileCollapsePanelDesc": MessageLookupByLibrary.simpleMessage(
      "Выключите, чтобы переключать плитку без закрытия шторки",
    ),
    "quickTileDesc": MessageLookupByLibrary.simpleMessage(
      "Добавить переключатель Flint рядом с фонариком",
    ),
    "quickTileManual": MessageLookupByLibrary.simpleMessage(
      "Добавьте через редактор шторки: потяните её вниз до конца, нажмите карандаш, перетащите Flint",
    ),
    "quickTileNotAdded": MessageLookupByLibrary.simpleMessage(
      "Кнопка не добавлена",
    ),
    "quickTileTitle": MessageLookupByLibrary.simpleMessage("Кнопка в шторке"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Радужные"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir-порт"),
    "redo": MessageLookupByLibrary.simpleMessage("Повторить"),
    "refresh": MessageLookupByLibrary.simpleMessage("Обновить"),
    "releases": MessageLookupByLibrary.simpleMessage("Релизы"),
    "remote": MessageLookupByLibrary.simpleMessage("Удаленный"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование локальных данных на WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Удалённое назначение",
    ),
    "request": MessageLookupByLibrary.simpleMessage("Запрос"),
    "requests": MessageLookupByLibrary.simpleMessage("Запросы"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр последних записей запросов",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Сбросить к значениям по умолчанию?",
    ),
    "resetSection": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Убедитесь, что хотите сбросить",
    ),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage("Время CPU"),
    "resourceUsageDesc": MessageLookupByLibrary.simpleMessage(
      "Сколько CPU, wakelock и трафика приложение реально потратило",
    ),
    "resourceUsageExplainer": MessageLookupByLibrary.simpleMessage(
      "В системном экране батареи VPN почти не виден: туннелированный трафик засчитывается приложению-источнику, а не туннелю, и это приложение отпускает wakelock, как только гаснет экран. Цифры здесь взяты из собственных счётчиков системы.",
    ),
    "resourceUsageSinceBoot": MessageLookupByLibrary.simpleMessage(
      "С загрузки устройства",
    ),
    "resourceUsageSinceConnect": MessageLookupByLibrary.simpleMessage(
      "С момента подключения",
    ),
    "resourceUsageTitle": MessageLookupByLibrary.simpleMessage(
      "Расход ресурсов",
    ),
    "resourceUsageTraffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "resourceUsageTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi и мобильный, как их засчитала система",
    ),
    "resourceUsageUnavailable": MessageLookupByLibrary.simpleMessage(
      "Система не вернула данные о расходе для этого приложения.",
    ),
    "resourceUsageWakeLock": MessageLookupByLibrary.simpleMessage("Wakelock"),
    "resourceUsageWakeLockDesc": MessageLookupByLibrary.simpleMessage(
      "Держится только при включённом экране, отпускается в Doze",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage("Окно замера"),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "Время работы от батареи, которое покрывает отчёт",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Ресурсы"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Информация, связанная с внешними ресурсами",
    ),
    "resourcesUpToDate": MessageLookupByLibrary.simpleMessage(
      "Ресурсы актуальны",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Соблюдение правил"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS-соединение следует правилам, необходимо настроить proxy-server-nameserver",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите перезапустить ядро?",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage(
      "Восстановить все данные",
    ),
    "restoreException": MessageLookupByLibrary.simpleMessage(
      "Ошибка восстановления",
    ),
    "restoreFromFileDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановить данные из файла",
    ),
    "restoreFromWebDAVDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановить данные через WebDAV",
    ),
    "restoreOnlyProfiles": MessageLookupByLibrary.simpleMessage(
      "Восстановить только профили",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage(
      "Стратегия восстановления",
    ),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Совместимый",
    ),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Перезаписать",
    ),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Восстановление успешно",
    ),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Адрес маршрутизации"),
    "routeAddressBypassPrivateHint": MessageLookupByLibrary.simpleMessage(
      "Не используется в режиме Bypass private",
    ),
    "routeAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка адреса прослушивания маршрутизации",
    ),
    "routeBlock": MessageLookupByLibrary.simpleMessage("Блок"),
    "routeDirect": MessageLookupByLibrary.simpleMessage("Мимо VPN"),
    "routeMode": MessageLookupByLibrary.simpleMessage("Режим маршрутизации"),
    "routeMode_bypassPrivate": MessageLookupByLibrary.simpleMessage(
      "Обход частных адресов маршрутизации",
    ),
    "routeMode_config": MessageLookupByLibrary.simpleMessage(
      "Использовать конфигурацию",
    ),
    "routeViaVpn": MessageLookupByLibrary.simpleMessage("Через VPN"),
    "routingAddCondition": MessageLookupByLibrary.simpleMessage(
      "Добавить условие",
    ),
    "routingAddList": MessageLookupByLibrary.simpleMessage("Добавить список"),
    "routingAddPreset": MessageLookupByLibrary.simpleMessage("Добавить пресет"),
    "routingAddRule": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "routingAppBypass": MessageLookupByLibrary.simpleMessage("Мимо VPN"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось применить изменение",
    ),
    "routingApps": MessageLookupByLibrary.simpleMessage("Приложения"),
    "routingAppsSectionChanged": MessageLookupByLibrary.simpleMessage(
      "Изменённые",
    ),
    "routingAppsSectionRest": MessageLookupByLibrary.simpleMessage(
      "Остальные · по умолчанию",
    ),
    "routingAppsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Какие приложения идут через VPN и как",
    ),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage(
      "Смешанные правила",
    ),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("Домены"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage(
      "Диапазоны IP",
    ),
    "routingBlock": MessageLookupByLibrary.simpleMessage("Блокировать"),
    "routingBothBannerBody": MessageLookupByLibrary.simpleMessage(
      "Профиль задаёт оба списка (include и exclude). Работает как whitelist: include минус exclude. Нормализуйте, чтобы редактировать.",
    ),
    "routingBothNormalize": MessageLookupByLibrary.simpleMessage(
      "Нормализовать",
    ),
    "routingCheckedTopToBottom": MessageLookupByLibrary.simpleMessage(
      "Проверяется сверху вниз",
    ),
    "routingConditions": MessageLookupByLibrary.simpleMessage("Условия"),
    "routingConnection": MessageLookupByLibrary.simpleMessage("Подключение"),
    "routingCountryOther": MessageLookupByLibrary.simpleMessage("Другой код"),
    "routingCountryOtherHint": MessageLookupByLibrary.simpleMessage(
      "ISO-код или гео-тег (напр. private)",
    ),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: ещё используется. Сначала уберите ссылку.",
    ),
    "routingEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Всё остальное",
    ),
    "routingGlobalRules": MessageLookupByLibrary.simpleMessage("Общие правила"),
    "routingGlobalRulesCount": m83,
    "routingGroupFilter": MessageLookupByLibrary.simpleMessage(
      "Фильтр (regex)",
    ),
    "routingGroupFilterHint": MessageLookupByLibrary.simpleMessage(
      "напр. main|premium",
    ),
    "routingGroupHidden": MessageLookupByLibrary.simpleMessage("Скрытая"),
    "routingGroupInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал проверки (сек)",
    ),
    "routingGroupLazy": MessageLookupByLibrary.simpleMessage(
      "Ленивая проверка",
    ),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage("URL проверки"),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage(
      "Допуск (мс)",
    ),
    "routingGroups": MessageLookupByLibrary.simpleMessage("Группы"),
    "routingGroupsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Как выбираются серверы",
    ),
    "routingHideSystemApps": MessageLookupByLibrary.simpleMessage(
      "Скрыть системные приложения",
    ),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать ссылку",
    ),
    "routingListByCountry": MessageLookupByLibrary.simpleMessage("По стране"),
    "routingListCount": m84,
    "routingListFromLink": MessageLookupByLibrary.simpleMessage("Своя ссылка"),
    "routingListName": MessageLookupByLibrary.simpleMessage("Название списка"),
    "routingListPasted": MessageLookupByLibrary.simpleMessage(
      "Вставленные домены",
    ),
    "routingLists": MessageLookupByLibrary.simpleMessage("Списки"),
    "routingLogicAll": MessageLookupByLibrary.simpleMessage("Все из"),
    "routingLogicAny": MessageLookupByLibrary.simpleMessage("Любое из"),
    "routingLogicNone": MessageLookupByLibrary.simpleMessage("Ни одно из"),
    "routingLogicOperator": MessageLookupByLibrary.simpleMessage(
      "Совпадение, когда",
    ),
    "routingMatchValueHint": MessageLookupByLibrary.simpleMessage(
      "домен, IP-диапазон, страна или приложение",
    ),
    "routingMatcherApp": MessageLookupByLibrary.simpleMessage("Приложение"),
    "routingMatcherAppPath": MessageLookupByLibrary.simpleMessage(
      "Путь приложения",
    ),
    "routingMatcherAppPathRegex": MessageLookupByLibrary.simpleMessage(
      "Путь приложения (regex)",
    ),
    "routingMatcherAppPathWildcard": MessageLookupByLibrary.simpleMessage(
      "Путь приложения (маска)",
    ),
    "routingMatcherAppRegex": MessageLookupByLibrary.simpleMessage(
      "Имя приложения (regex)",
    ),
    "routingMatcherAppWildcard": MessageLookupByLibrary.simpleMessage(
      "Имя приложения (маска)",
    ),
    "routingMatcherAsn": MessageLookupByLibrary.simpleMessage(
      "Оператор сети (ASN)",
    ),
    "routingMatcherCatApp": MessageLookupByLibrary.simpleMessage(
      "Приложение / процесс",
    ),
    "routingMatcherCatConnection": MessageLookupByLibrary.simpleMessage(
      "Соединение",
    ),
    "routingMatcherCatDestIp": MessageLookupByLibrary.simpleMessage(
      "IP назначения",
    ),
    "routingMatcherCatDomain": MessageLookupByLibrary.simpleMessage(
      "Домен / сайт",
    ),
    "routingMatcherCatSource": MessageLookupByLibrary.simpleMessage("Источник"),
    "routingMatcherDomain": MessageLookupByLibrary.simpleMessage("Домен"),
    "routingMatcherDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Ключевое слово домена",
    ),
    "routingMatcherDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Домен (regex)",
    ),
    "routingMatcherDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "Суффикс домена",
    ),
    "routingMatcherDomainWildcard": MessageLookupByLibrary.simpleMessage(
      "Домен (маска)",
    ),
    "routingMatcherDstPort": MessageLookupByLibrary.simpleMessage(
      "Порт назначения",
    ),
    "routingMatcherGeoip": MessageLookupByLibrary.simpleMessage(
      "Страна (GeoIP)",
    ),
    "routingMatcherGeosite": MessageLookupByLibrary.simpleMessage(
      "Гео-категория",
    ),
    "routingMatcherIp": MessageLookupByLibrary.simpleMessage("Диапазон IP"),
    "routingMatcherIpSuffix": MessageLookupByLibrary.simpleMessage(
      "IP-суффикс",
    ),
    "routingMatcherIpV6": MessageLookupByLibrary.simpleMessage(
      "IP-диапазон (IPv6)",
    ),
    "routingMatcherNetwork": MessageLookupByLibrary.simpleMessage(
      "Сеть (tcp/udp)",
    ),
    "routingMatcherSrcAsn": MessageLookupByLibrary.simpleMessage(
      "ASN источника",
    ),
    "routingMatcherSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "Страна источника",
    ),
    "routingMatcherSrcIp": MessageLookupByLibrary.simpleMessage("IP источника"),
    "routingMatcherSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "IP-суффикс источника",
    ),
    "routingMatcherSrcPort": MessageLookupByLibrary.simpleMessage(
      "Порт источника",
    ),
    "routingMatcherType": MessageLookupByLibrary.simpleMessage("Совпадать по"),
    "routingMatcherUid": MessageLookupByLibrary.simpleMessage(
      "ID пользователя (UID)",
    ),
    "routingModeAll": MessageLookupByLibrary.simpleMessage("Все"),
    "routingModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "Через VPN идут все приложения. Без исключений по приложениям.",
    ),
    "routingModeAllExcept": MessageLookupByLibrary.simpleMessage("Кроме"),
    "routingModeAllExceptDesc": MessageLookupByLibrary.simpleMessage(
      "Через VPN идут все приложения, кроме выбранных.",
    ),
    "routingModeOnlySelected": MessageLookupByLibrary.simpleMessage(
      "Выбранные",
    ),
    "routingModeOnlySelectedDesc": MessageLookupByLibrary.simpleMessage(
      "Через VPN идут только выбранные приложения. Остальные идут мимо.",
    ),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Сменить режим?",
    ),
    "routingNewScenario": MessageLookupByLibrary.simpleMessage(
      "Новый сценарий",
    ),
    "routingNoLists": MessageLookupByLibrary.simpleMessage("Пока нет списков"),
    "routingNoResolveOff": MessageLookupByLibrary.simpleMessage(
      "Сначала резолвить домены",
    ),
    "routingNoResolveOffDesc": MessageLookupByLibrary.simpleMessage(
      "Определить IP перед сопоставлением",
    ),
    "routingNoResolveOn": MessageLookupByLibrary.simpleMessage("Только по IP"),
    "routingNoResolveOnDesc": MessageLookupByLibrary.simpleMessage(
      "Не резолвить домены (no-resolve)",
    ),
    "routingNoResolveTitle": MessageLookupByLibrary.simpleMessage(
      "DNS-резолвинг",
    ),
    "routingNoScenarios": MessageLookupByLibrary.simpleMessage(
      "Пока нет сценариев",
    ),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage(
      "По одному домену в строке",
    ),
    "routingPickList": MessageLookupByLibrary.simpleMessage("Выберите список"),
    "routingPresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent напрямую",
    ),
    "routingPresetBlockQuicStunDot": MessageLookupByLibrary.simpleMessage(
      "Блокировать QUIC / STUN / DoT",
    ),
    "routingPresetLanDirect": MessageLookupByLibrary.simpleMessage(
      "Локальная сеть напрямую",
    ),
    "routingPresetPickerTitle": MessageLookupByLibrary.simpleMessage(
      "Пресеты правил",
    ),
    "routingPresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Системные сервисы напрямую",
    ),
    "routingProxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "routingProxiesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Серверы и подписки",
    ),
    "routingRename": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "routingRuleByList": MessageLookupByLibrary.simpleMessage("По списку"),
    "routingRuleByMatcher": MessageLookupByLibrary.simpleMessage("По условию"),
    "routingRuleCombined": MessageLookupByLibrary.simpleMessage(
      "Составное условие",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage(
      "Правила маршрутизации",
    ),
    "routingScenarioCount": m85,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage(
      "Название сценария",
    ),
    "routingScenarioRuleCount": m86,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("Сценарии"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("Поиск"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("Отправить в"),
    "routingServerCount": m87,
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "Некоторые узлы неподдерживаемого типа пропущены",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("По стране"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("По ссылке"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage(
      "Вставить домены",
    ),
    "routingSubscriptionAdded": MessageLookupByLibrary.simpleMessage(
      "Подписка добавлена",
    ),
    "routingSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "URL подписки",
    ),
    "routingSwitchBodyAll": MessageLookupByLibrary.simpleMessage(
      "Все приложения пойдут через VPN, без исключений. Соединение на секунду прервётся.",
    ),
    "routingSwitchBodyAllExcept": MessageLookupByLibrary.simpleMessage(
      "Через VPN пойдут все приложения, кроме выбранных. Соединение на секунду прервётся.",
    ),
    "routingSwitchBodyOnlySelected": MessageLookupByLibrary.simpleMessage(
      "Через VPN пойдут только выбранные приложения, остальные напрямую. Соединение на секунду прервётся.",
    ),
    "routingViaVpn": MessageLookupByLibrary.simpleMessage("Через VPN"),
    "ru": MessageLookupByLibrary.simpleMessage("Русский"),
    "rule": MessageLookupByLibrary.simpleMessage("Правило"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Название правила"),
    "ruleNameOptional": MessageLookupByLibrary.simpleMessage(
      "Название (необязательно)",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Провайдеры правил"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Сохранить изменения?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("Скрипт обновлён"),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectedCountTitle": m88,
    "serverHttpError": m89,
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "shrink": MessageLookupByLibrary.simpleMessage("Сжать"),
    "size": MessageLookupByLibrary.simpleMessage("Размер"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks-порт"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Исходный IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Специальный прокси"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Специальные правила"),
    "speed": MessageLookupByLibrary.simpleMessage("Скорость"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Режим стека"),
    "standard": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Системный DNS будет использоваться при выключении",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Стоп"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "subDaysLeft": m90,
    "subExpired": MessageLookupByLibrary.simpleMessage("Истекла"),
    "subHoursLeft": m91,
    "subRemaining": m92,
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизация"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Прикрепить HTTP-прокси к VpnService",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Вкладка"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("Анимация вкладок"),
    "tabAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Плавный переход при переключении вкладок (только в мобильной раскладке)",
    ),
    "tabHome": MessageLookupByLibrary.simpleMessage("Главная"),
    "tabServers": MessageLookupByLibrary.simpleMessage("Серверы"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP параллелизм"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Включение позволит использовать параллелизм TCP",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("Тест URL"),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштабирование текста"),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Цвет темы"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Установить темный режим, настроить цвет",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Режим темы"),
    "tight": MessageLookupByLibrary.simpleMessage("Плотный"),
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Тональный акцент"),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy-порт"),
    "traffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage(
      "Использование трафика",
    ),
    "transferConfirm": m93,
    "transferFrom": m94,
    "transferFromDesc": MessageLookupByLibrary.simpleMessage(
      "Все профили и настройки здесь заменятся данными оттуда",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage(
      "Данные перенесены",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Неизвестная сетевая ошибка",
    ),
    "unnamed": MessageLookupByLibrary.simpleMessage("Без имени"),
    "upToDate": MessageLookupByLibrary.simpleMessage(
      "Установлена последняя версия",
    ),
    "updateAvailable": m95,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось проверить обновления",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Загрузка обновления…",
    ),
    "updateInstall": MessageLookupByLibrary.simpleMessage("Установить"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось установить обновление",
    ),
    "updateInstalling": MessageLookupByLibrary.simpleMessage(
      "Установка обновления…",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage("Позже"),
    "updateOpenSettings": MessageLookupByLibrary.simpleMessage(
      "Открыть настройки",
    ),
    "updatePermissionBody": MessageLookupByLibrary.simpleMessage(
      "Android требует разрешение на установку обновлений из Flint. Включите его в настройках и вернитесь сюда.",
    ),
    "updatePermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Разрешить установку приложений",
    ),
    "updateReleaseBuildsOnly": MessageLookupByLibrary.simpleMessage(
      "Обновления приходят в релизные сборки",
    ),
    "updateTapToInstall": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы посмотреть и установить",
    ),
    "updateToVersion": m96,
    "updates": MessageLookupByLibrary.simpleMessage("Обновления"),
    "upload": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Получить профиль через URL",
    ),
    "urlTip": m97,
    "useHosts": MessageLookupByLibrary.simpleMessage("Использовать hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Использовать системные hosts",
    ),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("Свой"),
    "userAgentDesc": MessageLookupByLibrary.simpleMessage(
      "Отправляется при обновлении подписок и провайдеров",
    ),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Только печатные символы ASCII, одной строкой",
    ),
    "userInterface": MessageLookupByLibrary.simpleMessage("Интерфейс"),
    "value": MessageLookupByLibrary.simpleMessage("Значение"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Яркие"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически направляет весь системный трафик через VpnService",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "Переподключение для применения изменения. Активные соединения ненадолго прервутся.",
    ),
    "vpnSettings": MessageLookupByLibrary.simpleMessage("Настройки VPN"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Конфигурация WebDAV",
    ),
    "yearsAgo": m98,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Упрощенный китайский"),
  };
}
