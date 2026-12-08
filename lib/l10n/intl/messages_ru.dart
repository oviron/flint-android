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

  static String m6(label) => "${label} не может быть пустым";

  static String m7(upstream) =>
      "На основе ${upstream} (GPL-3.0), развивается независимо с 2026 · Без гарантий";

  static String m8(name) => "Открыть группу ${name}";

  static String m9(count) =>
      "${Intl.plural(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часа назад')}";

  static String m10(ip) =>
      "При проверке ${ip} будет отправлен по HTTPS в каждый из сервисов ниже, чтобы узнать его владельца, риск и тип сети.";

  static String m11(version) => "Ядро ${version}";

  static String m12(version) => "Выбранное ${version} не загрузилось";

  static String m13(version) => "Выбранное ${version} не подключилось";

  static String m14(count) =>
      "${Intl.plural(count, one: '${count} минута назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минуты назад')}";

  static String m15(count) =>
      "${Intl.plural(count, one: '${count} месяц назад', few: '${count} месяца назад', many: '${count} месяцев назад', other: '${count} месяца назад')}";

  static String m16(label) => "${label} пока отсутствуют";

  static String m17(name) => "сейчас идёт через ${name}";

  static String m18(name) => "Закреплён ${name}";

  static String m19(count) => "${count} групп";

  static String m20(count) => "${count} узлов";

  static String m21(count) => "${count} правил";

  static String m22(source) => "через ${source}";

  static String m23(count) => "${count} списков";

  static String m24(count) => "${count} сценариев";

  static String m25(count) => "${count} правил";

  static String m26(count) => "Серверов: ${count}";

  static String m27(count) => "Выбрано ${count} элементов";

  static String m28(code) => "Сервер ответил HTTP ${code}";

  static String m29(hex) => "Цвет ${hex}";

  static String m30(version) => "Версия ${version}";

  static String m31(mode, count) => "${mode} · ${count} изменено";

  static String m32(host) => "WebDAV: ${host}";

  static String m33(version) => "${version} · работает";

  static String m34(count) =>
      "${Intl.plural(count, one: 'Все ${count} ключ', few: 'Все ${count} ключа', many: 'Все ${count} ключей', other: 'Все ${count} ключа')}";

  static String m35(count, total) => "DNS · отмечено ${count} из ${total}";

  static String m36(count, total) => "${count} из ${total}";

  static String m37(mode) =>
      "Режим «${mode}» ядро не поддерживает — работает fakeIp. Выберите режим.";

  static String m38(mode) => "Свой · ${mode}";

  static String m39(source) =>
      "Источник: ${source}. Нажмите на базу, чтобы сменить адрес.";

  static String m40(name) => "Обновить ${name}";

  static String m41(count) =>
      "${Intl.plural(count, one: '${count} адрес', few: '${count} адреса', many: '${count} адресов', other: '${count} адреса')}";

  static String m42(address) =>
      "Другие устройства смогут подключаться к ${address}";

  static String m43(level) => "${level}, но не больше, чем выбрано сверху";

  static String m44(level) => "Ядро: ${level}";

  static String m45(mtu) => "Своё · ${mtu}";

  static String m46(min, max) => "От ${min} до ${max}";

  static String m47(condition) => "не ${condition}";

  static String m48(network) => "Сейчас: ${network}";

  static String m49(action) => "Ничего не совпало: ${action}";

  static String m50(number, action) => "Правило ${number}: ${action}";

  static String m51(name) => "Профиль ${name}";

  static String m52(number) => "Изменить правило ${number}";

  static String m53(number) => "Правило ${number}";

  static String m54(state) => "Вкл · сейчас: ${state}";

  static String m55(network) => "Эта сеть: ${network}";

  static String m56(number) =>
      "Та же точность, что у правила ${number}: оно выше и проверяется раньше";

  static String m57(number) =>
      "Та же точность, что у правила ${number}: это правило выше и проверяется раньше";

  static String m58(ssid) => "Wi-Fi ${ssid}";

  static String m59(port) =>
      "Flint сам задаёт пароль, чтобы другие приложения не пользовались портом без спроса. Введите эти данные в приложении, которое настраиваете на 127.0.0.1:${port}.";

  static String m60(count) => "Выбрано: ${count}";

  static String m61(time) => "Обновлён ${time}";

  static String m62(count) =>
      "${Intl.plural(count, one: '${count} правило', few: '${count} правила', many: '${count} правил', other: '${count} правила')}";

  static String m63(count) =>
      "${Intl.plural(count, one: 'Удалить ${count} правило?', few: 'Удалить ${count} правила?', many: 'Удалить ${count} правил?', other: 'Удалить ${count} правила?')}";

  static String m64(count) =>
      "${Intl.plural(count, one: 'Удалено ${count} правило', few: 'Удалено ${count} правила', many: 'Удалено ${count} правил', other: 'Удалено ${count} правила')}";

  static String m65(name) => "Удалить скрипт «${name}»?";

  static String m66(names) =>
      "В конфиге нет групп или узлов, на которые ссылаются правила: ${names}";

  static String m67(error) =>
      "Новая версия скрипта не прошла проверку — оставили прежнюю: ${error}";

  static String m68(count) =>
      "${Intl.plural(count, one: '${count} скрипт', few: '${count} скрипта', many: '${count} скриптов', other: '${count} скрипта')}";

  static String m69(profile) =>
      "В YAML ${profile} распознавание не задано — работает настройка Flint";

  static String m70(profile) =>
      "В YAML ${profile} задано своё распознавание — работает оно";

  static String m71(count) => "исключений: ${count}";

  static String m72(profile) =>
      "Распознавание выключено: в YAML ${profile} его тоже нет";

  static String m73(profile) =>
      "В YAML ${profile} задано своё распознавание — Flint заменяет его";

  static String m74(ports) => "Порты ${ports}";

  static String m75(protocol) => "${protocol}: изменить порты";

  static String m76(protocol) => "Порты ${protocol}";

  static String m77(profile) =>
      "В YAML ${profile} распознавание выключено — Flint его не включает";

  static String m78(percent) => "Сейчас ${percent} %";

  static String m79(app) => "Из ${app} на этом телефоне";

  static String m80(stack, mtu) => "Стек ${stack} · MTU ${mtu}";

  static String m81(value) => "Свой: ${value}";

  static String m82(verge, cfw) =>
      "При обновлении подписок и провайдеров. Verge — ${verge}, CFW — ${cfw}.";

  static String m83(time) => "Последняя копия: ${time}";

  static String m84(port) =>
      "Через Flint идут лишь приложения, настроенные на 127.0.0.1:${port}. Остальной трафик идёт напрямую.";

  static String m85(port) =>
      "Весь трафик телефона идёт через Flint. В режиме «Только порт» через Flint идут лишь приложения, настроенные на 127.0.0.1:${port}.";

  static String m86(count) =>
      "${Intl.plural(count, one: 'остался ${count} день', few: 'осталось ${count} дня', many: 'осталось ${count} дней', other: 'осталось ${count} дня')}";

  static String m87(count) =>
      "${Intl.plural(count, one: 'остался ${count} час', few: 'осталось ${count} часа', many: 'осталось ${count} часов', other: 'осталось ${count} часа')}";

  static String m88(value) => "осталось ${value}";

  static String m89(app) =>
      "Заменить все данные здесь данными из ${app}? Разрешения Android выдаются каждому приложению отдельно, их спросят заново.";

  static String m90(app) => "Перенести из ${app}";

  static String m91(version) => "Доступен Flint ${version}";

  static String m92(version) => "Обновить до ${version}";

  static String m93(label) => "${label} должен быть URL";

  static String m94(count) =>
      "${Intl.plural(count, one: '${count} год назад', few: '${count} года назад', many: '${count} лет назад', other: '${count} года назад')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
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
    "advanced": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "agree": MessageLookupByLibrary.simpleMessage("Согласен"),
    "allApplications": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Разрешить приложениям обходить VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Разрешить LAN"),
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
    "application": MessageLookupByLibrary.simpleMessage("Приложение"),
    "auto": MessageLookupByLibrary.simpleMessage("Авто"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Проверять автоматически",
    ),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "Проверять релизы на GitHub раз в день",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage(
      "Подключаться при открытии",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления (минуты)",
    ),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "Чтобы переключение работало в фоне, разрешите доступ к местоположению всегда.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Резервное копирование"),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "Копия сделана более новой версией приложения: сначала обновите это",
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
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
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
    "coreStatus": MessageLookupByLibrary.simpleMessage("Основной статус"),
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
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("таймаут"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Опирается на сторонний API, только для справки",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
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
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS-перехват"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage(
      "Какие ключи перекрывать",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS-запросы"),
    "dnsQueriesDesc": MessageLookupByLibrary.simpleMessage(
      "Последние DNS-запросы, обработанные ядром",
    ),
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
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Редактировать глобальные правила",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Редактировать правило"),
    "emptyTip": m6,
    "en": MessageLookupByLibrary.simpleMessage("Английский"),
    "engine": MessageLookupByLibrary.simpleMessage("Движок"),
    "entries": MessageLookupByLibrary.simpleMessage(" записей"),
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "expand": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Экспорт логов"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивные"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("Внешнее получение"),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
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
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("Выключен"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage(
      "Только когда нужно правилам",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите принудительно перезапустить ядро?",
    ),
    "forkOf": m7,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Фруктовый микс"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Режим низкого потребления памяти для геоданных",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Глобальный"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Перейти к настройке скрипта",
    ),
    "groupNow": MessageLookupByLibrary.simpleMessage("сейчас"),
    "groupOpen": m8,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Хотите сохранить изменения в кэше?",
    ),
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hosts": MessageLookupByLibrary.simpleMessage("Хосты"),
    "hoursAgo": m9,
    "iconStyle": MessageLookupByLibrary.simpleMessage("Стиль иконки"),
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Импорт из URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("Сейчас"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "Включить учётные данные WebDAV в резервную копию",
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
    "ipQualityIntro": m10,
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
    "layout": MessageLookupByLibrary.simpleMessage("Макет"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Правовая информация",
    ),
    "libBundled": MessageLookupByLibrary.simpleMessage(
      "Встроенное (по умолчанию)",
    ),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("Встроенное"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("Встроенное"),
    "libCore": m11,
    "libDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "libInUse": MessageLookupByLibrary.simpleMessage("Используется"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage(
      "Несовместимо (устаревшее ядро)",
    ),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("Установлено"),
    "libLoadError": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить релизы",
    ),
    "libLoadFailed": m12,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Требуется обновление приложения",
    ),
    "libNotAttached": m13,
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
    "license": MessageLookupByLibrary.simpleMessage("Лицензия"),
    "light": MessageLookupByLibrary.simpleMessage("Светлый"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "listen": MessageLookupByLibrary.simpleMessage("Слушать"),
    "local": MessageLookupByLibrary.simpleMessage("Локальный"),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "Чтобы определять имя Wi-Fi сети, Android требует разрешение на местоположение. Мы используем его только для чтения имени точки и не сохраняем координаты.",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Разрешение на геолокацию",
    ),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "Разрешение выдано, но геолокация на устройстве выключена. Включите её в системных настройках, чтобы можно было читать имя Wi-Fi-сети.",
    ),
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
    "minutesAgo": m14,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "monthsAgo": m15,
    "more": MessageLookupByLibrary.simpleMessage("Еще"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("Имя"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Сервер имен"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика сервера имен",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage(
      "Обнаружение сети",
    ),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети, проверьте соединение и попробуйте еще раз",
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
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "Удалить правило?",
    ),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage(
      "Правила по сети",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Скорость сети"),
    "networkType": MessageLookupByLibrary.simpleMessage("Тип сети"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Нейтральные"),
    "noData": MessageLookupByLibrary.simpleMessage("Нет данных"),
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
    "nullTip": m16,
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Только иконка"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "outboundMode": MessageLookupByLibrary.simpleMessage(
      "Режим исходящего трафика",
    ),
    "override": MessageLookupByLibrary.simpleMessage("Переопределить"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Переопределить DNS"),
    "overrideMode": MessageLookupByLibrary.simpleMessage(
      "Режим переопределения",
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
    "pinNowVia": m17,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Вернуть авто"),
    "pinned": MessageLookupByLibrary.simpleMessage("Закреплён"),
    "pinnedNode": m18,
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("Подключить"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Отключить"),
    "preferH3": MessageLookupByLibrary.simpleMessage("Предпочитать H3"),
    "preview": MessageLookupByLibrary.simpleMessage("Предпросмотр"),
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
    "profileGroupCount": m19,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Профиль был изменен. Хотите отключить автообновление?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите имя профиля",
    ),
    "profileNodeCount": m20,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите действительный URL профиля",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите URL профиля",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "providers": MessageLookupByLibrary.simpleMessage("Провайдеры"),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Цепочки прокси"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Группа прокси"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Провайдеры прокси"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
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
    "respectRules": MessageLookupByLibrary.simpleMessage("Соблюдение правил"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите перезапустить ядро?",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "restoreException": MessageLookupByLibrary.simpleMessage(
      "Ошибка восстановления",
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
    "routeAddress": MessageLookupByLibrary.simpleMessage("Адрес маршрутизации"),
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
    "routingAddServer": MessageLookupByLibrary.simpleMessage("Добавить сервер"),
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
    "routingCreateGroup": MessageLookupByLibrary.simpleMessage(
      "Создать группу",
    ),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: ещё используется. Сначала уберите ссылку.",
    ),
    "routingEditGroup": MessageLookupByLibrary.simpleMessage(
      "Редактировать группу",
    ),
    "routingEditProxy": MessageLookupByLibrary.simpleMessage(
      "Редактировать сервер",
    ),
    "routingEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Всё остальное",
    ),
    "routingGlobalRules": MessageLookupByLibrary.simpleMessage("Общие правила"),
    "routingGlobalRulesCount": m21,
    "routingGroupAuto": MessageLookupByLibrary.simpleMessage(
      "Авто (быстрейший)",
    ),
    "routingGroupBehavior": MessageLookupByLibrary.simpleMessage("Режим"),
    "routingGroupFailover": MessageLookupByLibrary.simpleMessage("Резерв"),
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
    "routingGroupManual": MessageLookupByLibrary.simpleMessage("Вручную"),
    "routingGroupNameHint": MessageLookupByLibrary.simpleMessage(
      "Название группы",
    ),
    "routingGroupSource": MessageLookupByLibrary.simpleMessage("Источник"),
    "routingGroupSourceServers": MessageLookupByLibrary.simpleMessage(
      "Выбрать серверы",
    ),
    "routingGroupSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "Из подписки",
    ),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage("URL проверки"),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage(
      "Допуск (мс)",
    ),
    "routingGroupVia": m22,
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
    "routingListBehavior": MessageLookupByLibrary.simpleMessage(
      "Тип совпадения",
    ),
    "routingListByCountry": MessageLookupByLibrary.simpleMessage("По стране"),
    "routingListCount": m23,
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
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("Пока нет групп"),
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
    "routingNoServers": MessageLookupByLibrary.simpleMessage(
      "Пока нет серверов",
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
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "Это продвинутая группа, правьте её в YAML",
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
    "routingScenarioCount": m24,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage(
      "Название сценария",
    ),
    "routingScenarioRuleCount": m25,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("Сценарии"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("Поиск"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("Отправить в"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage(
      "Сервер добавлен",
    ),
    "routingServerCount": m26,
    "routingServerHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку или URL подписки",
    ),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "Некоторые узлы неподдерживаемого типа пропущены",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("По стране"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("По ссылке"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage(
      "Вставить домены",
    ),
    "routingSubscription": MessageLookupByLibrary.simpleMessage("Подписка"),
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
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Провайдеры правил"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Сохранить изменения?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Режим скрипта, использование внешних расширяющих скриптов, предоставление возможности переопределения конфигурации одним кликом",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectedCountTitle": m27,
    "serverHttpError": m28,
    "setAbout": MessageLookupByLibrary.simpleMessage("О программе"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "Автопроверка обновлений и режим разработчика вернутся к значениям по умолчанию.",
    ),
    "setAccentColor": m29,
    "setAccentCustom": MessageLookupByLibrary.simpleMessage("Свой цвет"),
    "setAccentRemove": MessageLookupByLibrary.simpleMessage("Убрать этот цвет"),
    "setAccentWallpaper": MessageLookupByLibrary.simpleMessage("Из обоев"),
    "setAccentWallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "Material You: цвет берётся из обоев",
    ),
    "setAccentWallpaperShort": MessageLookupByLibrary.simpleMessage("из обоев"),
    "setAdd": MessageLookupByLibrary.simpleMessage("Добавить"),
    "setAdvanced": MessageLookupByLibrary.simpleMessage("Расширенные"),
    "setAdvancedDesc": MessageLookupByLibrary.simpleMessage(
      "Туннель, DNS, ядро, гео-базы, логи",
    ),
    "setAdvancedResetText": MessageLookupByLibrary.simpleMessage(
      "Туннель, DNS, распознавание сайтов, ядро, гео-базы, поведение и логирование вернутся к значениям по умолчанию. Правила, скрипты и профили останутся.",
    ),
    "setAllowBypass": MessageLookupByLibrary.simpleMessage(
      "Обход VPN приложениями",
    ),
    "setAllowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Приложения смогут сами выходить мимо VPN",
    ),
    "setAppVersion": m30,
    "setAppearance": MessageLookupByLibrary.simpleMessage("Оформление"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "Тема, акцент, фон, размер текста и язык вернутся к значениям по умолчанию.",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("Приложения"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("Кроме"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("Выбранные"),
    "setAppsSummary": m31,
    "setAsnDesc": MessageLookupByLibrary.simpleMessage("Сети провайдеров"),
    "setAutoRun": MessageLookupByLibrary.simpleMessage(
      "Подключаться при открытии",
    ),
    "setAutoStart": MessageLookupByLibrary.simpleMessage(
      "Подключаться при включении телефона",
    ),
    "setAutoStartDesc": MessageLookupByLibrary.simpleMessage(
      "И после обновления Flint",
    ),
    "setBackup": MessageLookupByLibrary.simpleMessage("Резервные копии"),
    "setBackupBound": m32,
    "setBackupDone": MessageLookupByLibrary.simpleMessage("Копия сохранена"),
    "setBackupMake": MessageLookupByLibrary.simpleMessage("Сделать копию"),
    "setBackupNotBound": MessageLookupByLibrary.simpleMessage(
      "WebDAV не привязан",
    ),
    "setBackupResetText": MessageLookupByLibrary.simpleMessage(
      "Стратегия восстановления и данные WebDAV в копии вернутся к значениям по умолчанию. Привязка WebDAV останется.",
    ),
    "setBackupRestoreFile": MessageLookupByLibrary.simpleMessage(
      "Восстановить из файла",
    ),
    "setBatteryText": MessageLookupByLibrary.simpleMessage(
      "Иначе Android может остановить VPN",
    ),
    "setBatteryTitle": MessageLookupByLibrary.simpleMessage(
      "Разрешить работу в фоне",
    ),
    "setBehavior": MessageLookupByLibrary.simpleMessage("Поведение"),
    "setBehaviorDesc": MessageLookupByLibrary.simpleMessage(
      "Смена узла, «Назад»",
    ),
    "setBehaviorResetText": MessageLookupByLibrary.simpleMessage(
      "Закрытие соединений, «Назад» и скрытие из недавних вернутся к значениям по умолчанию.",
    ),
    "setBypass": MessageLookupByLibrary.simpleMessage("Исключения прокси"),
    "setBypassAdd": MessageLookupByLibrary.simpleMessage("Добавить адрес"),
    "setBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Адреса, которые идут мимо прокси",
    ),
    "setBypassField": MessageLookupByLibrary.simpleMessage("Адрес или маска"),
    "setBypassHint": MessageLookupByLibrary.simpleMessage(
      "Работает, пока включён системный прокси.",
    ),
    "setChangeRefused": MessageLookupByLibrary.simpleMessage(
      "Ядро не приняло изменение настроек — вернули прежнее значение",
    ),
    "setClearData": MessageLookupByLibrary.simpleMessage("Сбросить все данные"),
    "setClearDataConfirm": MessageLookupByLibrary.simpleMessage(
      "Сбросить все данные?",
    ),
    "setClearDataText": MessageLookupByLibrary.simpleMessage(
      "Профили, правила и настройки удалятся без возврата. Flint начнёт с чистого листа.",
    ),
    "setCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Закрывать соединения при смене узла",
    ),
    "setCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Открытые соединения обрываются, чтобы новые сразу пошли через новый узел",
    ),
    "setCopied": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "setCopy": MessageLookupByLibrary.simpleMessage("Скопировать"),
    "setCore": MessageLookupByLibrary.simpleMessage("Ядро"),
    "setCoreAlreadyBundled": MessageLookupByLibrary.simpleMessage(
      "Сейчас и так выбрано встроенное ядро",
    ),
    "setCoreCheckVersions": MessageLookupByLibrary.simpleMessage(
      "Проверить доступные версии",
    ),
    "setCoreDownload": MessageLookupByLibrary.simpleMessage("Скачать"),
    "setCoreMatch": MessageLookupByLibrary.simpleMessage(
      "Выбранное и запущенное ядро совпадают.",
    ),
    "setCoreNoReleases": MessageLookupByLibrary.simpleMessage(
      "Других версий для этого телефона пока нет.",
    ),
    "setCoreProblem": MessageLookupByLibrary.simpleMessage("Не то ядро"),
    "setCoreResetText": MessageLookupByLibrary.simpleMessage(
      "Адрес проверки, User-Agent, поиск приложения, TCP-параллелизм, загрузка гео-баз и hosts вернутся к значениям по умолчанию.",
    ),
    "setCoreRestoreBundled": MessageLookupByLibrary.simpleMessage(
      "Вернуть встроенное ядро",
    ),
    "setCoreRestoreBundledDesc": MessageLookupByLibrary.simpleMessage(
      "Flint запустит ядро, которое пришло с приложением, и переподключится",
    ),
    "setCoreRunningSummary": m33,
    "setCoreSearching": MessageLookupByLibrary.simpleMessage("Ищем версии…"),
    "setCoreStopped": MessageLookupByLibrary.simpleMessage("Не запущено"),
    "setCoreStoppedHint": MessageLookupByLibrary.simpleMessage(
      "Ядро запустится вместе с подключением.",
    ),
    "setCoreVersion": MessageLookupByLibrary.simpleMessage("Версия ядра"),
    "setDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "setDeletePicked": MessageLookupByLibrary.simpleMessage(
      "Удалить выбранные",
    ),
    "setDeveloper": MessageLookupByLibrary.simpleMessage("Разработчик"),
    "setDeveloperResetText": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика выключится, а эта строка пропадёт из «Расширенных».",
    ),
    "setDiagnostics": MessageLookupByLibrary.simpleMessage("Диагностика"),
    "setDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "setDnsAddServer": MessageLookupByLibrary.simpleMessage("Добавить сервер"),
    "setDnsAppendSystem": MessageLookupByLibrary.simpleMessage(
      "Добавлять системный DNS",
    ),
    "setDnsAppendSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Системный сервер — в конец списка серверов имён",
    ),
    "setDnsBootstrapInvalid": MessageLookupByLibrary.simpleMessage(
      "Первичный сервер — только IP-адрес",
    ),
    "setDnsDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Первичные серверы",
    ),
    "setDnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешают адреса других серверов имён; только IP",
    ),
    "setDnsDomainField": MessageLookupByLibrary.simpleMessage("Домен"),
    "setDnsEnable": MessageLookupByLibrary.simpleMessage("DNS ядра"),
    "setDnsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Встроенный сервер имён mihomo",
    ),
    "setDnsFakeIpFilter": MessageLookupByLibrary.simpleMessage(
      "Исключения fake-ip",
    ),
    "setDnsFakeIpFilterAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить домен",
    ),
    "setDnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Эти домены получают настоящие адреса",
    ),
    "setDnsFakeIpRange": MessageLookupByLibrary.simpleMessage(
      "Диапазон fake-ip",
    ),
    "setDnsHijack": MessageLookupByLibrary.simpleMessage("Перехват DNS"),
    "setDnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Отвечать на DNS-запросы приложений самому",
    ),
    "setDnsKeyDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Первичный DNS",
    ),
    "setDnsKeyEnable": MessageLookupByLibrary.simpleMessage("DNS ядра включён"),
    "setDnsKeyEnhancedMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "setDnsKeyFakeIpFilter": MessageLookupByLibrary.simpleMessage(
      "Исключения fake-ip",
    ),
    "setDnsKeyFakeIpRange": MessageLookupByLibrary.simpleMessage(
      "Диапазон fake-ip",
    ),
    "setDnsKeyIpv6": MessageLookupByLibrary.simpleMessage("Ответы IPv6"),
    "setDnsKeyListen": MessageLookupByLibrary.simpleMessage(
      "Адрес DNS-сервера",
    ),
    "setDnsKeyNameserver": MessageLookupByLibrary.simpleMessage("Серверы имён"),
    "setDnsKeyNameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика серверов",
    ),
    "setDnsKeyPreferH3": MessageLookupByLibrary.simpleMessage("HTTP/3 для DoH"),
    "setDnsKeyProxyNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS для узлов",
    ),
    "setDnsKeyProxyPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика для узлов",
    ),
    "setDnsKeyRespectRules": MessageLookupByLibrary.simpleMessage(
      "DNS по правилам",
    ),
    "setDnsKeyUseHosts": MessageLookupByLibrary.simpleMessage("Свои hosts"),
    "setDnsKeyUseSystemHosts": MessageLookupByLibrary.simpleMessage(
      "hosts системы",
    ),
    "setDnsKeys": MessageLookupByLibrary.simpleMessage("Что перекрывать"),
    "setDnsKeysAll": m34,
    "setDnsKeysCounter": m35,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint заменяет в DNS профиля только отмеченные ключи, остальное берёт из профиля. Изменённая настройка отмечается сама.",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("Ничего"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint перестанет перекрывать ключи DNS профиля.",
    ),
    "setDnsKeysSome": m36,
    "setDnsListen": MessageLookupByLibrary.simpleMessage("Адрес DNS-сервера"),
    "setDnsListenInvalid": MessageLookupByLibrary.simpleMessage(
      "Нужен адрес вида 0.0.0.0:1053",
    ),
    "setDnsModeFakeIp": MessageLookupByLibrary.simpleMessage(
      "fakeIp — быстрее всего: приложение сразу получает условный адрес, имя разрешает сервер.",
    ),
    "setDnsModeNormal": MessageLookupByLibrary.simpleMessage(
      "normal — обычные ответы DNS, без подмены адресов.",
    ),
    "setDnsModeRedirHost": MessageLookupByLibrary.simpleMessage(
      "redirHost — настоящие адреса, а имя сверяется по правилам.",
    ),
    "setDnsModeUnsupported": m37,
    "setDnsMore": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "setDnsMoreDesc": MessageLookupByLibrary.simpleMessage(
      "Серверы по умолчанию и для прокси, политики, фильтр fake-ip, правила, системный DNS",
    ),
    "setDnsOverride": MessageLookupByLibrary.simpleMessage(
      "Свой DNS поверх профиля",
    ),
    "setDnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Выключите — будет использоваться DNS профиля",
    ),
    "setDnsOwn": m38,
    "setDnsPlain": MessageLookupByLibrary.simpleMessage("Обычный DNS"),
    "setDnsPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика серверов имён",
    ),
    "setDnsPolicyAdd": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "setDnsPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Свой сервер для доменов",
    ),
    "setDnsPolicyKey": MessageLookupByLibrary.simpleMessage(
      "Домен или набор (geosite:…)",
    ),
    "setDnsPolicyValue": MessageLookupByLibrary.simpleMessage(
      "Серверы через запятую",
    ),
    "setDnsPreferH3": MessageLookupByLibrary.simpleMessage("HTTP/3 для DoH"),
    "setDnsProfile": MessageLookupByLibrary.simpleMessage("Из профиля"),
    "setDnsProxyNameserver": MessageLookupByLibrary.simpleMessage(
      "Серверы для адресов узлов",
    ),
    "setDnsProxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешают домены серверов прокси",
    ),
    "setDnsProxyPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика для адресов узлов",
    ),
    "setDnsProxyPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Свой сервер для доменов узлов",
    ),
    "setDnsResetText": MessageLookupByLibrary.simpleMessage(
      "Все настройки DNS вернутся к значениям по умолчанию, и Flint не будет ничего перекрывать в DNS профиля.",
    ),
    "setDnsRespectRules": MessageLookupByLibrary.simpleMessage(
      "DNS по правилам",
    ),
    "setDnsRespectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Запросы к серверам имён идут по правилам профиля",
    ),
    "setDnsServerField": MessageLookupByLibrary.simpleMessage("Адрес сервера"),
    "setDnsServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Нужен адрес сервера: IP, имя или https://, tls://, quic://…",
    ),
    "setDnsServersEmpty": MessageLookupByLibrary.simpleMessage(
      "Нужен хотя бы один сервер: пока список пуст, работают серверы профиля или стандартные.",
    ),
    "setDnsServersEmptyWarning": MessageLookupByLibrary.simpleMessage(
      "Список серверов пуст — вместо него работают серверы профиля или стандартные. Добавьте сервер в «Дополнительно» или здесь.",
    ),
    "setDnsSystem": MessageLookupByLibrary.simpleMessage("Системный"),
    "setDnsUseHosts": MessageLookupByLibrary.simpleMessage("Свои hosts"),
    "setDnsUseHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Отвечать по адресам из «Ядро › Свои адреса»",
    ),
    "setDnsUseSystemHosts": MessageLookupByLibrary.simpleMessage(
      "hosts системы",
    ),
    "setDnsUsingFlint": MessageLookupByLibrary.simpleMessage(
      "Профиль не задаёт DNS — работает DNS Flint.",
    ),
    "setDnsUsingProfile": MessageLookupByLibrary.simpleMessage(
      "Используется DNS профиля.",
    ),
    "setDnsUsingProfileWithSystem": MessageLookupByLibrary.simpleMessage(
      "Используется DNS профиля, в конец добавлен системный DNS.",
    ),
    "setEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "setErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "Такое значение уже есть",
    ),
    "setErrorEmpty": MessageLookupByLibrary.simpleMessage("Введите значение"),
    "setErrorNumber": MessageLookupByLibrary.simpleMessage("Нужно число"),
    "setErrorPassphraseMismatch": MessageLookupByLibrary.simpleMessage(
      "Пароли не совпадают",
    ),
    "setErrorPortConflict": MessageLookupByLibrary.simpleMessage(
      "Этот порт уже занят другим входом",
    ),
    "setErrorPortRange": MessageLookupByLibrary.simpleMessage(
      "Порт от 1024 до 49151",
    ),
    "setErrorUrl": MessageLookupByLibrary.simpleMessage(
      "Нужен адрес вида https://…",
    ),
    "setFindAlways": MessageLookupByLibrary.simpleMessage("Всегда"),
    "setFindHint": MessageLookupByLibrary.simpleMessage(
      "«Всегда» тратит батарею. Если режим задан в профиле, действует он.",
    ),
    "setFindStrict": MessageLookupByLibrary.simpleMessage("Для правил"),
    "setGeoDaily": MessageLookupByLibrary.simpleMessage("Каждый день"),
    "setGeoEvery3Days": MessageLookupByLibrary.simpleMessage("Раз в 3 дня"),
    "setGeoLoader": MessageLookupByLibrary.simpleMessage(
      "Лёгкая загрузка гео-баз",
    ),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Меньше памяти, загрузка медленнее",
    ),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage("Ещё не загружена"),
    "setGeoSource": m39,
    "setGeoSourceMixed": MessageLookupByLibrary.simpleMessage(
      "У каждой базы свой источник. Нажмите на базу, чтобы сменить адрес.",
    ),
    "setGeoSummaryDaily": MessageLookupByLibrary.simpleMessage(
      "Обновляются ежедневно",
    ),
    "setGeoSummaryEvery3Days": MessageLookupByLibrary.simpleMessage(
      "Обновляются раз в 3 дня",
    ),
    "setGeoSummaryOff": MessageLookupByLibrary.simpleMessage(
      "Не обновляются сами",
    ),
    "setGeoSummaryWeekly": MessageLookupByLibrary.simpleMessage(
      "Обновляются раз в неделю",
    ),
    "setGeoUpdate": m40,
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage("Обновить все"),
    "setGeoUpdated": MessageLookupByLibrary.simpleMessage("Базы обновлены"),
    "setGeoUrl": MessageLookupByLibrary.simpleMessage("Адрес базы"),
    "setGeoWeekly": MessageLookupByLibrary.simpleMessage("Неделя"),
    "setGeodata": MessageLookupByLibrary.simpleMessage("Гео-базы"),
    "setGeodataHint": MessageLookupByLibrary.simpleMessage(
      "По этим базам правила узнают страну, сайт или сеть провайдера.",
    ),
    "setGeodataResetText": MessageLookupByLibrary.simpleMessage(
      "Адреса баз и автообновление вернутся к значениям по умолчанию.",
    ),
    "setGeoipDesc": MessageLookupByLibrary.simpleMessage("Страна по IP-адресу"),
    "setGeositeDesc": MessageLookupByLibrary.simpleMessage("Категории сайтов"),
    "setGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Правила для всех профилей",
    ),
    "setGlobalRulesAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить правило",
    ),
    "setGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "Своих правил нет",
    ),
    "setGlobalRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "Эти правила действуют поверх любого профиля и не пропадают при обновлении подписки. Например: сайт банка — мимо VPN.",
    ),
    "setGlobalRulesHint": MessageLookupByLibrary.simpleMessage(
      "Действуют поверх любого профиля и проверяются раньше его правил, сверху вниз.",
    ),
    "setGlobalRulesResetText": MessageLookupByLibrary.simpleMessage(
      "Все правила для всех профилей удалятся.",
    ),
    "setHide": MessageLookupByLibrary.simpleMessage("Скрыть"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Прятать из недавних",
    ),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Flint не виден в списке недавних приложений, пока работает в фоне",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("Свои адреса (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("Добавить адрес"),
    "setHostsCount": m41,
    "setHostsHint": MessageLookupByLibrary.simpleMessage(
      "Домен → адрес. Работает, когда в DNS включены «Свои hosts».",
    ),
    "setHostsNone": MessageLookupByLibrary.simpleMessage("Не заданы"),
    "setHostsValue": MessageLookupByLibrary.simpleMessage(
      "IP-адреса через запятую",
    ),
    "setHttpPort": MessageLookupByLibrary.simpleMessage("HTTP-порт"),
    "setIncludeDav": MessageLookupByLibrary.simpleMessage(
      "Включать данные WebDAV в копию",
    ),
    "setIncludeDavWarn": MessageLookupByLibrary.simpleMessage(
      "Пароль WebDAV окажется в файле копии",
    ),
    "setIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "setIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Пропускать IPv6-трафик через туннель",
    ),
    "setLan": MessageLookupByLibrary.simpleMessage("Доступ из локальной сети"),
    "setLanDesc": m42,
    "setLanguage": MessageLookupByLibrary.simpleMessage("Язык"),
    "setLanguageSystem": MessageLookupByLibrary.simpleMessage("Как в системе"),
    "setLogCap": MessageLookupByLibrary.simpleMessage(
      "Ядро не пишет больше, чем выбрано в «Сколько записывать».",
    ),
    "setLogDebug": MessageLookupByLibrary.simpleMessage("Всё"),
    "setLogDebugDesc": MessageLookupByLibrary.simpleMessage(
      "подробно, для поиска проблем; тратит батарею",
    ),
    "setLogError": MessageLookupByLibrary.simpleMessage("Ошибки"),
    "setLogErrorDesc": MessageLookupByLibrary.simpleMessage("только сбои"),
    "setLogFile": MessageLookupByLibrary.simpleMessage("Файл debug.log"),
    "setLogFileDesc": MessageLookupByLibrary.simpleMessage(
      "Старые записи удаляются сами. Файл выгружается из Диагностики",
    ),
    "setLogInApp": MessageLookupByLibrary.simpleMessage("Журнал в приложении"),
    "setLogInAppDesc": MessageLookupByLibrary.simpleMessage(
      "Последние события видны в Диагностике, вкладка «Логи»",
    ),
    "setLogInfo": MessageLookupByLibrary.simpleMessage("Обычно"),
    "setLogInfoDesc": MessageLookupByLibrary.simpleMessage(
      "ещё каждое соединение",
    ),
    "setLogOpen": MessageLookupByLibrary.simpleMessage("Открыть логи"),
    "setLogOpenDesc": MessageLookupByLibrary.simpleMessage(
      "Диагностика › Логи",
    ),
    "setLogRotation": MessageLookupByLibrary.simpleMessage(
      "Файл ограничен по размеру: старые записи удаляются.",
    ),
    "setLogSilent": MessageLookupByLibrary.simpleMessage("Ничего"),
    "setLogSilentDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро молчит, даже об ошибках",
    ),
    "setLogSilentSwitch": MessageLookupByLibrary.simpleMessage(
      "Не записывать ничего",
    ),
    "setLogSinks": MessageLookupByLibrary.simpleMessage(
      "Уровень файла и logcat",
    ),
    "setLogSinksDesc": m43,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("Важное"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage(
      "ещё и предупреждения",
    ),
    "setLogging": MessageLookupByLibrary.simpleMessage("Логирование"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "Уровни логов и места записи вернутся к значениям по умолчанию.",
    ),
    "setLoggingSummary": m44,
    "setLogin": MessageLookupByLibrary.simpleMessage("Логин"),
    "setMinimizeOnBack": MessageLookupByLibrary.simpleMessage(
      "«Назад» сворачивает Flint",
    ),
    "setMinimizeOnBackDesc": MessageLookupByLibrary.simpleMessage(
      "Приложение уходит в фон, а не закрывается",
    ),
    "setMixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "setMixedPortDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP и SOCKS на одном порту",
    ),
    "setMmdbDesc": MessageLookupByLibrary.simpleMessage(
      "Страна по IP, формат MaxMind",
    ),
    "setMtuCustom": MessageLookupByLibrary.simpleMessage("Своё"),
    "setMtuCustomValue": m45,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("Изменить своё MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "Меньше — надёжнее в мобильных сетях и туннелях, больше — быстрее дома.",
    ),
    "setMtuRange": m46,
    "setMtuTitle": MessageLookupByLibrary.simpleMessage("Своё MTU"),
    "setNetActionLeave": MessageLookupByLibrary.simpleMessage("не трогать VPN"),
    "setNetActionOff": MessageLookupByLibrary.simpleMessage("выключить VPN"),
    "setNetActionOn": MessageLookupByLibrary.simpleMessage("включить VPN"),
    "setNetAddCondition": MessageLookupByLibrary.simpleMessage("Условие"),
    "setNetAnd": MessageLookupByLibrary.simpleMessage("И"),
    "setNetConditionTitle": MessageLookupByLibrary.simpleMessage("Условие"),
    "setNetDefaultSection": MessageLookupByLibrary.simpleMessage(
      "Если ничего не совпало",
    ),
    "setNetIf": MessageLookupByLibrary.simpleMessage("Если"),
    "setNetJoinAnd": MessageLookupByLibrary.simpleMessage("и"),
    "setNetJoinOr": MessageLookupByLibrary.simpleMessage("или"),
    "setNetKindProfile": MessageLookupByLibrary.simpleMessage(
      "Активный профиль",
    ),
    "setNetKindWifiNamed": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi по имени",
    ),
    "setNetLeave": MessageLookupByLibrary.simpleMessage("Не трогать"),
    "setNetLocationNeeded": MessageLookupByLibrary.simpleMessage(
      "Нужен доступ к геолокации, чтобы видеть имя Wi-Fi",
    ),
    "setNetLocationOff": MessageLookupByLibrary.simpleMessage(
      "Включите геолокацию, чтобы видеть имя Wi-Fi",
    ),
    "setNetManualProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль выбран вручную",
    ),
    "setNetManualTitle": MessageLookupByLibrary.simpleMessage(
      "Вручную до смены сети",
    ),
    "setNetManualVpnOff": MessageLookupByLibrary.simpleMessage(
      "VPN выключен вручную",
    ),
    "setNetManualVpnOn": MessageLookupByLibrary.simpleMessage(
      "VPN включён вручную",
    ),
    "setNetMatchContains": MessageLookupByLibrary.simpleMessage("Содержит"),
    "setNetMatchExact": MessageLookupByLibrary.simpleMessage("Точно"),
    "setNetMatchHint": MessageLookupByLibrary.simpleMessage(
      "ИЛИ — хватит любого условия, И — нужны все.",
    ),
    "setNetMatchPrefix": MessageLookupByLibrary.simpleMessage("Начало"),
    "setNetMoveEarlier": MessageLookupByLibrary.simpleMessage(
      "Проверять раньше",
    ),
    "setNetMoveLater": MessageLookupByLibrary.simpleMessage("Проверять позже"),
    "setNetNegate": MessageLookupByLibrary.simpleMessage("Наоборот"),
    "setNetNegateDesc": MessageLookupByLibrary.simpleMessage(
      "Срабатывает, когда условие не выполнено",
    ),
    "setNetNone": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "setNetNot": m47,
    "setNetNow": m48,
    "setNetNowDefault": m49,
    "setNetNowRule": m50,
    "setNetOr": MessageLookupByLibrary.simpleMessage("ИЛИ"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "Точная сеть важнее; при равной — порядок сверху вниз.",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одно условие.",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "Правило ничего не меняет: выберите действие VPN или профиль.",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "setNetProfileIs": m51,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("Не переключать"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("Вернуть автоматику"),
    "setNetRuleEdit": m52,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Правило не распознано",
    ),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("сработало"),
    "setNetRuleN": m53,
    "setNetRuleName": MessageLookupByLibrary.simpleMessage("Название"),
    "setNetRuleNameHint": MessageLookupByLibrary.simpleMessage("Необязательно"),
    "setNetRuleNew": MessageLookupByLibrary.simpleMessage("Новое правило"),
    "setNetRulesEmpty": MessageLookupByLibrary.simpleMessage("Правил пока нет"),
    "setNetRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "Например: дома по Wi-Fi выключать VPN, в мобильной сети — включать.",
    ),
    "setNetRulesManualSummary": MessageLookupByLibrary.simpleMessage(
      "Вкл · вручную до смены сети",
    ),
    "setNetRulesOnSummary": m54,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "Правила останутся. Общий выключатель и «Если ничего не совпало» вернутся к значениям по умолчанию.",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage(
      "VPN не трогают",
    ),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN выключен"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN включён"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("Имя сети (SSID)"),
    "setNetThisNetwork": m55,
    "setNetTieAfter": m56,
    "setNetTieBefore": m57,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("Выключить"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("Включить"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN не трогать"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN выкл"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN вкл"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m58,
    "setOff": MessageLookupByLibrary.simpleMessage("Выкл"),
    "setOn": MessageLookupByLibrary.simpleMessage("Вкл"),
    "setPassphrase": MessageLookupByLibrary.simpleMessage("Пароль"),
    "setPassphraseBackupText": MessageLookupByLibrary.simpleMessage(
      "Копия на WebDAV шифруется. Без этого пароля её не восстановить.",
    ),
    "setPassphraseBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Пароль для копии",
    ),
    "setPassphraseRepeat": MessageLookupByLibrary.simpleMessage(
      "Повторите пароль",
    ),
    "setPassphraseRestoreTitle": MessageLookupByLibrary.simpleMessage(
      "Пароль копии",
    ),
    "setPassword": MessageLookupByLibrary.simpleMessage("Пароль"),
    "setPasswordAuto": MessageLookupByLibrary.simpleMessage("Задан"),
    "setPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "Спрашивать логин и пароль у подключений",
    ),
    "setPasswordNone": MessageLookupByLibrary.simpleMessage("Не нужен"),
    "setPasswordOffText": MessageLookupByLibrary.simpleMessage(
      "Ядро сейчас пускает на порт без пароля.",
    ),
    "setPasswordPending": MessageLookupByLibrary.simpleMessage(
      "Появится после первого подключения",
    ),
    "setPasswordProfile": MessageLookupByLibrary.simpleMessage("Из профиля"),
    "setPasswordProfileText": MessageLookupByLibrary.simpleMessage(
      "Профиль или его скрипт задаёт свои логины для порта, и ядро берёт их, а не пароль Flint.",
    ),
    "setPasswordText": m59,
    "setPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Логин и пароль порта",
    ),
    "setPasswordUnknown": MessageLookupByLibrary.simpleMessage(
      "После подключения",
    ),
    "setPasswordUnknownText": MessageLookupByLibrary.simpleMessage(
      "Логин и пароль порта станут известны после первого подключения: их задаёт профиль, его скрипт или сам Flint.",
    ),
    "setPick": MessageLookupByLibrary.simpleMessage("Выбрать"),
    "setPicked": m60,
    "setPirateIcon": MessageLookupByLibrary.simpleMessage("Пиратская иконка"),
    "setPirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "Капитан Флинт на рабочем столе",
    ),
    "setPortZeroHint": MessageLookupByLibrary.simpleMessage(
      "0 — порт выключен.",
    ),
    "setProfileAdd": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "setProfileNone": MessageLookupByLibrary.simpleMessage("Профиль не выбран"),
    "setProfileUpdated": m61,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("Чёрный фон"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "Для OLED-экранов",
    ),
    "setRedirPort": MessageLookupByLibrary.simpleMessage("Redir-порт"),
    "setRemove": MessageLookupByLibrary.simpleMessage("Убрать"),
    "setReorder": MessageLookupByLibrary.simpleMessage("Перетащить"),
    "setRestoreAll": MessageLookupByLibrary.simpleMessage("Всё"),
    "setRestoreAllDesc": MessageLookupByLibrary.simpleMessage(
      "Профили и правила, а настройки заменятся настройками из копии",
    ),
    "setRestoreDone": MessageLookupByLibrary.simpleMessage(
      "Данные восстановлены",
    ),
    "setRestoreHint": MessageLookupByLibrary.simpleMessage(
      "Объединить — профили, скрипты и правила из копии добавятся к текущим. Заменить — текущие удалятся. Настройки при восстановлении «Всего» в обоих случаях берутся из копии.",
    ),
    "setRestoreMerge": MessageLookupByLibrary.simpleMessage("Объединить"),
    "setRestoreProfiles": MessageLookupByLibrary.simpleMessage(
      "Только профили",
    ),
    "setRestoreProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "Настройки останутся как сейчас",
    ),
    "setRestoreReplace": MessageLookupByLibrary.simpleMessage("Заменить"),
    "setRestoreWhatTitle": MessageLookupByLibrary.simpleMessage(
      "Что восстановить",
    ),
    "setRouteAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес маршрутизации",
    ),
    "setRouteAddressAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить подсеть",
    ),
    "setRouteAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Какие адреса направлять в туннель",
    ),
    "setRouteAddressField": MessageLookupByLibrary.simpleMessage(
      "Подсеть (CIDR)",
    ),
    "setRouteAddressHint": MessageLookupByLibrary.simpleMessage(
      "Пустой список — в туннель идёт весь трафик.",
    ),
    "setRouteAddressOff": MessageLookupByLibrary.simpleMessage(
      "Не действует, пока выбрано «Мимо частных сетей»",
    ),
    "setRouteBypassHint": MessageLookupByLibrary.simpleMessage(
      "Локальные сети (192.168.*, 10.* и другие) идут мимо туннеля.",
    ),
    "setRouteBypassPrivate": MessageLookupByLibrary.simpleMessage(
      "Мимо частных сетей",
    ),
    "setRouteConfig": MessageLookupByLibrary.simpleMessage("Из профиля"),
    "setRouteConfigHint": MessageLookupByLibrary.simpleMessage(
      "В туннель идут адреса из списка ниже; пустой список — весь трафик.",
    ),
    "setRuleContentInvalid": MessageLookupByLibrary.simpleMessage(
      "Это значение не подходит для такого правила",
    ),
    "setRuleDeleted": MessageLookupByLibrary.simpleMessage("Правило удалено"),
    "setRules": MessageLookupByLibrary.simpleMessage("Правила"),
    "setRulesCount": m62,
    "setRulesDeleteConfirm": m63,
    "setRulesDeleted": m64,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("Нет правил"),
    "setScriptDeleteConfirm": m65,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage(
      "По ссылке ничего не пришло",
    ),
    "setScriptMissingTargets": m66,
    "setScriptName": MessageLookupByLibrary.simpleMessage("Название скрипта"),
    "setScriptNameTaken": MessageLookupByLibrary.simpleMessage(
      "Скрипт с таким названием уже есть",
    ),
    "setScriptNoProxies": MessageLookupByLibrary.simpleMessage(
      "После скрипта в конфиге не остаётся ни одного сервера",
    ),
    "setScriptNoUrl": MessageLookupByLibrary.simpleMessage(
      "У скрипта нет ссылки",
    ),
    "setScriptRefused": m67,
    "setScriptSync": MessageLookupByLibrary.simpleMessage("Обновить по ссылке"),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage(
      "Скрипт не изменился",
    ),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("Скрипт обновлён"),
    "setScripts": MessageLookupByLibrary.simpleMessage("Скрипты"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("Добавить скрипт"),
    "setScriptsCount": m68,
    "setScriptsEmpty": MessageLookupByLibrary.simpleMessage("Скриптов нет"),
    "setScriptsEmptyText": MessageLookupByLibrary.simpleMessage(
      "Скрипт меняет профиль при каждой загрузке: добавляет правила, группы или узлы. Берётся из файла или по ссылке, а включается в редакторе профиля, раздел «Переопределение».",
    ),
    "setScriptsHint": MessageLookupByLibrary.simpleMessage(
      "Включаются в редакторе профиля, раздел «Переопределение».",
    ),
    "setScriptsNone": MessageLookupByLibrary.simpleMessage("Нет скриптов"),
    "setScriptsResetText": MessageLookupByLibrary.simpleMessage(
      "Все скрипты удалятся.",
    ),
    "setSectionAccent": MessageLookupByLibrary.simpleMessage("Акцент"),
    "setSectionApp": MessageLookupByLibrary.simpleMessage("Приложение"),
    "setSectionAvailable": MessageLookupByLibrary.simpleMessage(
      "Доступно для загрузки",
    ),
    "setSectionBehavior": MessageLookupByLibrary.simpleMessage("Поведение"),
    "setSectionConnection": MessageLookupByLibrary.simpleMessage("Подключение"),
    "setSectionConnections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "setSectionCoreTrouble": MessageLookupByLibrary.simpleMessage(
      "Если ядро не запускается",
    ),
    "setSectionData": MessageLookupByLibrary.simpleMessage("Данные"),
    "setSectionDevTools": MessageLookupByLibrary.simpleMessage("Проверки"),
    "setSectionDnsMode": MessageLookupByLibrary.simpleMessage("Режим"),
    "setSectionFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "setSectionFindProcess": MessageLookupByLibrary.simpleMessage(
      "Поиск приложения у соединения",
    ),
    "setSectionGeoAuto": MessageLookupByLibrary.simpleMessage(
      "Обновлять автоматически",
    ),
    "setSectionGeoBases": MessageLookupByLibrary.simpleMessage("Базы"),
    "setSectionHelp": MessageLookupByLibrary.simpleMessage("Помощь"),
    "setSectionInstalled": MessageLookupByLibrary.simpleMessage(
      "Установлено на телефоне",
    ),
    "setSectionLinks": MessageLookupByLibrary.simpleMessage("Ссылки"),
    "setSectionLogLevel": MessageLookupByLibrary.simpleMessage(
      "Сколько записывать",
    ),
    "setSectionLogSinks": MessageLookupByLibrary.simpleMessage(
      "Куда записывать",
    ),
    "setSectionMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "setSectionNameservers": MessageLookupByLibrary.simpleMessage(
      "Серверы имён",
    ),
    "setSectionNetCore": MessageLookupByLibrary.simpleMessage("Сеть и ядро"),
    "setSectionPhone": MessageLookupByLibrary.simpleMessage("На телефоне"),
    "setSectionPorts": MessageLookupByLibrary.simpleMessage("Порты"),
    "setSectionProtocols": MessageLookupByLibrary.simpleMessage("Протоколы"),
    "setSectionRestore": MessageLookupByLibrary.simpleMessage(
      "При восстановлении",
    ),
    "setSectionRouting": MessageLookupByLibrary.simpleMessage("Маршрутизация"),
    "setSectionScreen": MessageLookupByLibrary.simpleMessage("Экран"),
    "setSectionServers": MessageLookupByLibrary.simpleMessage("Серверы"),
    "setSectionSnifferPolicy": MessageLookupByLibrary.simpleMessage(
      "Если профиль задаёт своё",
    ),
    "setSectionSnifferSkips": MessageLookupByLibrary.simpleMessage(
      "Исключения",
    ),
    "setSectionStack": MessageLookupByLibrary.simpleMessage("Стек"),
    "setSectionSystemProxy": MessageLookupByLibrary.simpleMessage(
      "Системный прокси",
    ),
    "setSectionTheme": MessageLookupByLibrary.simpleMessage("Тема"),
    "setSectionUpdates": MessageLookupByLibrary.simpleMessage("Обновления"),
    "setSectionUserAgent": MessageLookupByLibrary.simpleMessage(
      "User-Agent подписок",
    ),
    "setSectionView": MessageLookupByLibrary.simpleMessage("Вид"),
    "setSectionWebdav": MessageLookupByLibrary.simpleMessage("WebDAV"),
    "setSelectAll": MessageLookupByLibrary.simpleMessage("Отметить все"),
    "setShow": MessageLookupByLibrary.simpleMessage("Показать"),
    "setSniffer": MessageLookupByLibrary.simpleMessage("Распознавание сайтов"),
    "setSnifferDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Сверка с DNS",
    ),
    "setSnifferDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Подставлять домены из ответов DNS",
    ),
    "setSnifferEnable": MessageLookupByLibrary.simpleMessage(
      "Распознавать сайт по трафику",
    ),
    "setSnifferEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Правила по доменам срабатывают, даже когда приложение подключается по IP: свой DNS в Chrome, QUIC, HTTP/3",
    ),
    "setSnifferFromFlint": m69,
    "setSnifferFromProfile": m70,
    "setSnifferKeep": MessageLookupByLibrary.simpleMessage(
      "Оставить из профиля",
    ),
    "setSnifferMore": MessageLookupByLibrary.simpleMessage("Точнее"),
    "setSnifferMoreDnsMapping": MessageLookupByLibrary.simpleMessage(
      "сверка с DNS",
    ),
    "setSnifferMoreNoSkips": MessageLookupByLibrary.simpleMessage(
      "исключений нет",
    ),
    "setSnifferMoreOverride": MessageLookupByLibrary.simpleMessage(
      "подставлять адрес",
    ),
    "setSnifferMorePureIp": MessageLookupByLibrary.simpleMessage("чистый IP"),
    "setSnifferMoreSkips": m71,
    "setSnifferNone": m72,
    "setSnifferOverProfile": m73,
    "setSnifferOverrideDest": MessageLookupByLibrary.simpleMessage(
      "переписывать адрес",
    ),
    "setSnifferOverrideDestDesc": MessageLookupByLibrary.simpleMessage(
      "Соединение идёт на распознанный домен, а не на IP",
    ),
    "setSnifferOverrideDestTitle": MessageLookupByLibrary.simpleMessage(
      "Подставлять адрес",
    ),
    "setSnifferPolicyHint": MessageLookupByLibrary.simpleMessage(
      "Flint не трогает настройки из YAML, пока вы не выберете замену.",
    ),
    "setSnifferPorts": m74,
    "setSnifferPortsEdit": m75,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "Нужны порты от 1 до 65535 или диапазоны вида 8080-8880",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage(
      "Порты и диапазоны",
    ),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "Через запятую, например 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m76,
    "setSnifferProfileOff": m77,
    "setSnifferPureIp": MessageLookupByLibrary.simpleMessage(
      "Распознавать при чистом IP",
    ),
    "setSnifferPureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Даже когда приложение не спрашивало DNS",
    ),
    "setSnifferReplace": MessageLookupByLibrary.simpleMessage(
      "Заменить на это",
    ),
    "setSnifferResetText": MessageLookupByLibrary.simpleMessage(
      "Распознавание вернётся к значениям по умолчанию: включено, а профиль сохраняет своё.",
    ),
    "setSnifferScriptNote": MessageLookupByLibrary.simpleMessage(
      "Скрипт переопределения профиля может это изменить.",
    ),
    "setSnifferSkipDomain": MessageLookupByLibrary.simpleMessage(
      "Не распознавать домены",
    ),
    "setSnifferSkipDomainAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить домен",
    ),
    "setSnifferSkipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Для этих доменов адрес не подменяется",
    ),
    "setSnifferSkipDst": MessageLookupByLibrary.simpleMessage(
      "Не распознавать адреса",
    ),
    "setSnifferSkipDstAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить подсеть",
    ),
    "setSnifferSkipDstDesc": MessageLookupByLibrary.simpleMessage(
      "IP и подсети, к которым распознавание не применяется",
    ),
    "setSocksPort": MessageLookupByLibrary.simpleMessage("SOCKS-порт"),
    "setSourceCode": MessageLookupByLibrary.simpleMessage("Исходный код"),
    "setStackGvisor": MessageLookupByLibrary.simpleMessage(
      "gvisor — свой сетевой стек: совместимее, но медленнее.",
    ),
    "setStackMixed": MessageLookupByLibrary.simpleMessage(
      "mixed — TCP через system, UDP через gvisor.",
    ),
    "setStackSystem": MessageLookupByLibrary.simpleMessage(
      "system — стек системы: быстрее, но на некоторых прошивках сбоит.",
    ),
    "setSystemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "setSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Сообщать приложениям адрес порта, работает вместе с VPN",
    ),
    "setTcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP-параллелизм"),
    "setTcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Брать самый быстрый адрес сервера",
    ),
    "setTestUrl": MessageLookupByLibrary.simpleMessage(
      "Адрес проверки задержки",
    ),
    "setTextScale": MessageLookupByLibrary.simpleMessage("Свой размер текста"),
    "setTextScaleSystem": MessageLookupByLibrary.simpleMessage(
      "Сейчас как в системе",
    ),
    "setTextScaleValue": m78,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("Светлая"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("Как в системе"),
    "setTile": MessageLookupByLibrary.simpleMessage("Плитка в шторке"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage(
      "Шторка снова будет сворачиваться после нажатия на плитку.",
    ),
    "setTitle": MessageLookupByLibrary.simpleMessage("Настройки"),
    "setTproxyPort": MessageLookupByLibrary.simpleMessage("TProxy-порт"),
    "setTransfer": MessageLookupByLibrary.simpleMessage(
      "Перенести из другой сборки Flint",
    ),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("Перенести"),
    "setTransferDesc": m79,
    "setTunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6, перехват DNS, обход VPN, стек, MTU и маршрутизация вернутся к значениям по умолчанию.",
    ),
    "setTunnelSummary": m80,
    "setUaCustomHint": m81,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage("Свой User-Agent"),
    "setUaEdit": MessageLookupByLibrary.simpleMessage(
      "Изменить свой User-Agent",
    ),
    "setUaHint": m82,
    "setUaStandard": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "setUpdatesNeverChecked": MessageLookupByLibrary.simpleMessage(
      "Ещё не проверялось",
    ),
    "setWebdavAddress": MessageLookupByLibrary.simpleMessage("Адрес"),
    "setWebdavAddressHelp": MessageLookupByLibrary.simpleMessage(
      "Например, https://dav.example.com/remote.php/dav",
    ),
    "setWebdavBackup": MessageLookupByLibrary.simpleMessage("Копия на WebDAV"),
    "setWebdavBind": MessageLookupByLibrary.simpleMessage("Привязать"),
    "setWebdavChecking": MessageLookupByLibrary.simpleMessage(
      "Проверяем связь…",
    ),
    "setWebdavEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "setWebdavFile": MessageLookupByLibrary.simpleMessage("Имя файла"),
    "setWebdavHint": MessageLookupByLibrary.simpleMessage(
      "Копия хранится на вашем сервере WebDAV: адрес, логин, пароль",
    ),
    "setWebdavLastBackup": m83,
    "setWebdavNotBound": MessageLookupByLibrary.simpleMessage("Не привязан"),
    "setWebdavOffline": MessageLookupByLibrary.simpleMessage("Нет связи"),
    "setWebdavOnline": MessageLookupByLibrary.simpleMessage("Связь есть"),
    "setWebdavPassword": MessageLookupByLibrary.simpleMessage("Пароль"),
    "setWebdavRestore": MessageLookupByLibrary.simpleMessage(
      "Восстановить с WebDAV",
    ),
    "setWebdavTitle": MessageLookupByLibrary.simpleMessage("Сервер WebDAV"),
    "setWebdavUnbind": MessageLookupByLibrary.simpleMessage("Отвязать"),
    "setWebdavUnbindConfirm": MessageLookupByLibrary.simpleMessage(
      "Отвязать WebDAV?",
    ),
    "setWebdavUnbindText": MessageLookupByLibrary.simpleMessage(
      "Копии на сервере останутся.",
    ),
    "setWebdavUser": MessageLookupByLibrary.simpleMessage("Логин"),
    "setWorkMode": MessageLookupByLibrary.simpleMessage("Режим работы"),
    "setWorkModePort": MessageLookupByLibrary.simpleMessage("Только порт"),
    "setWorkModePortHint": m84,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("Только порт"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "Режим, порты, доступ из LAN и системный прокси вернутся к значениям по умолчанию.",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage(
      "VPN — весь телефон",
    ),
    "setWorkModeVpnHint": m85,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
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
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Стандартный режим, переопределение базовой конфигурации, предоставление возможности простого добавления правил",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "stop": MessageLookupByLibrary.simpleMessage("Стоп"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "subDaysLeft": m86,
    "subExpired": MessageLookupByLibrary.simpleMessage("Истекла"),
    "subHoursLeft": m87,
    "subRemaining": m88,
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизация"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Прикрепить HTTP-прокси к VpnService",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Вкладка"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Главная"),
    "tabServers": MessageLookupByLibrary.simpleMessage("Серверы"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP параллелизм"),
    "testUrl": MessageLookupByLibrary.simpleMessage("Тест URL"),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштабирование текста"),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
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
    "transferConfirm": m89,
    "transferFrom": m90,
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
    "updateAvailable": m91,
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
    "updateToVersion": m92,
    "updates": MessageLookupByLibrary.simpleMessage("Обновления"),
    "upload": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Получить профиль через URL",
    ),
    "urlTip": m93,
    "useHosts": MessageLookupByLibrary.simpleMessage("Использовать hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Использовать системные hosts",
    ),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("Свой"),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Только печатные символы ASCII, одной строкой",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Значение"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Яркие"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически направляет весь системный трафик через VpnService",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "Переподключение для применения изменения. Активные соединения ненадолго прервутся.",
    ),
    "yearsAgo": m94,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Упрощенный китайский"),
  };
}
