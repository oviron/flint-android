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

  static String m5(count) =>
      "${Intl.plural(count, one: '${count} активное', few: '${count} активных', many: '${count} активных', other: '${count} активных')}";

  static String m6(rule, profile) =>
      "Добавит правило «${rule}» в ${profile} и применит сразу. Можно отменить.";

  static String m7(rule, profile) =>
      "Добавит правило «${rule}» в Переопределение профиля ${profile}: оно переживёт обновление подписки. Применится сразу, можно отменить.";

  static String m8(rule, profile) =>
      "Добавит правило «${rule}» в файл профиля ${profile} и применит сразу. Профиль собирается скриптом, поэтому правило продержится до следующего обновления подписки. Можно отменить.";

  static String m9(rcode) => "адреса нет (${rcode})";

  static String m10(hours, minutes) => "${hours} ч ${minutes} мин";

  static String m11(minutes, seconds) => "${minutes} мин ${seconds} с";

  static String m12(seconds) => "${seconds} с";

  static String m13(count) => "${count} в истории";

  static String m14(level) => "Уровень: ${level}";

  static String m15(memory, ip) => "Память ${memory} · Локальный IP ${ip}";

  static String m16(rule) => "Правило добавлено: ${rule}";

  static String m17(rule) =>
      "Правило добавлено до следующего обновления подписки: ${rule}";

  static String m18(error) => "Ядро не приняло правило: ${error}";

  static String m19(address) => "Правило для ${address}";

  static String m20(rule) =>
      "Правило сохранено, но раньше стоит «${rule}»: оно может перехватить этот адрес.";

  static String m21(rule) =>
      "Не сработает: раньше стоит правило «${rule}». Измените или уберите его в профиле или в Переопределении.";

  static String m22(order) => "Сортировка: ${order}";

  static String m23(date) => "начато ${date}";

  static String m24(time) => "начато сегодня в ${time}";

  static String m25(error) => "Не удалось отменить: ${error}";

  static String m26(app, route) => "${app} → ${route}";

  static String m27(count, group) =>
      "${Intl.plural(count, one: '${count} приложение теперь идёт', few: '${count} приложения теперь идут', many: '${count} приложений теперь идут', other: '${count} приложения теперь идут')} через «${group}»: сценария или группы в подписке больше нет";

  static String m28(mode, count) => "${mode} · изменено ${count}";

  static String m29(name) => "Сценарий «${name}» и его правила будут удалены.";

  static String m30(count) => "Раз в ${count} мин";

  static String m31(time) => "Изменён ${time}";

  static String m32(count) =>
      "${Intl.plural(count, one: '${count} группа', few: '${count} группы', many: '${count} групп', other: '${count} группы')}";

  static String m33(word) => "Любой адрес со словом «${word}»";

  static String m34(names) => "С поддоменами: ${names}";

  static String m35(names) => "используется в ${names}";

  static String m36(count) =>
      "${Intl.plural(count, one: '${count} список', few: '${count} списка', many: '${count} списков', other: '${count} списка')}";

  static String m37(error) => "Не удалось прочитать профиль: ${error}";

  static String m38(mode) => "Режим: ${mode}";

  static String m39(names, count) => "${names} и ещё ${count}";

  static String m40(first, second) => "${first} и ${second}";

  static String m41(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m42(name) => "Добавлено: ${name}";

  static String m43(mode) =>
      "Мимо сервера, но внутри VPN-туннеля. Вывести из туннеля можно в режиме «${mode}».";

  static String m44(rule, route) => "${rule} → ${route}";

  static String m45(count) =>
      "${Intl.plural(count, one: '${count} правило', few: '${count} правила', many: '${count} правил', other: '${count} правила')}";

  static String m46(error) => "Ядро не приняло: ${error}";

  static String m47(names) => "им идут ${names}";

  static String m48(names) => "Нельзя удалить: им пользуются ${names}";

  static String m49(count) =>
      "${Intl.plural(count, one: 'Сценарий: ${count} правило', few: 'Сценарий: ${count} правила', many: 'Сценарий: ${count} правил', other: 'Сценарий: ${count} правила')}";

  static String m50(count) =>
      "${Intl.plural(count, one: 'Сценарий · ${count} правило', few: 'Сценарий · ${count} правила', many: 'Сценарий · ${count} правил', other: 'Сценарий · ${count} правила')}";

  static String m51(count) =>
      "${Intl.plural(count, one: '${count} сценарий', few: '${count} сценария', many: '${count} сценариев', other: '${count} сценария')}";

  static String m52(target) => "есть запасной MATCH: ${target}";

  static String m53(target) =>
      "Запасной MATCH: ${target}. Он берёт UDP, который не может передать основной; меняется в YAML.";

  static String m54(count) =>
      "${Intl.plural(count, one: '${count} подписка', few: '${count} подписки', many: '${count} подписок', other: '${count} подписки')}";

  static String m55(error) => "Не обновилась: ${error}";

  static String m56(time) => "Обновлена ${time}";

  static String m57(names) => "используют ${names}";

  static String m58(names) => "Используют: ${names}";

  static String m59(type) => "Не подходит для «${type}»";

  static String m60(label) => "${label} не может быть пустым";

  static String m61(label) => "Текущий ${label} уже существует";

  static String m62(upstream) =>
      "На основе ${upstream} (GPL-3.0), развивается независимо с 2026 · Без гарантий";

  static String m63(name) => "Открыть группу ${name}";

  static String m64(count) => "${count} дн. назад";

  static String m65(count) => "${count} ч назад";

  static String m66(count) => "${count} мин назад";

  static String m67(name) => "Сервер ${name} не ответил.";

  static String m68(version) => "Сейчас ядро ${version} (скачанное).";

  static String m69(next) => "Это активный профиль. Активным станет ${next}.";

  static String m70(name) => "Удалить ${name}?";

  static String m71(name) =>
      "Туннель поднялся, но ${name} не ответил. Профиль сохранён, повторить можно и позже.";

  static String m72(name) =>
      "Прокси-порт работает, но ${name} не ответил. Профиль сохранён, повторить можно и позже.";

  static String m73(name) => "Первое подключение к ${name}";

  static String m74(name) => "Группа ${name}";

  static String m75(count) =>
      "${Intl.plural(count, one: '${count} группа', few: '${count} группы', many: '${count} групп', other: '${count} группы')}";

  static String m76(name) => "Wi‑Fi ${name}";

  static String m77(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m78(port) => "Порт ${port} работает";

  static String m79(name) => "Действия с ${name}";

  static String m80(reason, kept) =>
      "Ядро не приняло профиль: ${reason} · остался ${kept}";

  static String m81(used, total) => "${used} из ${total}";

  static String m82(date) => "до ${date}";

  static String m83(time) => "Туннель включён · ${time}";

  static String m84(reason) => "Не обновился: ${reason}";

  static String m85(when) => "обновлён ${when}";

  static String m86(when) => "Обновлён ${when}";

  static String m87(count) =>
      "${Intl.plural(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часа назад')}";

  static String m88(ip) =>
      "При проверке ${ip} будет отправлен по HTTPS в каждый из сервисов ниже, чтобы узнать его владельца, риск и тип сети.";

  static String m89(version) => "Выбранное ${version} не загрузилось";

  static String m90(version) => "Выбранное ${version} не подключилось";

  static String m91(count) =>
      "${Intl.plural(count, one: '${count} минута назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минуты назад')}";

  static String m92(count) =>
      "${Intl.plural(count, one: '${count} месяц назад', few: '${count} месяца назад', many: '${count} месяцев назад', other: '${count} месяца назад')}";

  static String m93(ssid) => "Wi-Fi «${ssid}»";

  static String m94(label) => "${label} пока отсутствуют";

  static String m95(label) => "${label} должно быть числом";

  static String m96(name) => "сейчас идёт через ${name}";

  static String m97(name) => "Закреплён ${name}";

  static String m98(label) => "${label} должен быть числом от 1024 до 49151";

  static String m99(count) => "${count} групп";

  static String m100(count) => "${count} узлов";

  static String m101(source) => "через ${source}";

  static String m102(count) => "Серверов: ${count}";

  static String m103(count) => "Выбрано ${count} элементов";

  static String m104(code) => "Сервер ответил HTTP ${code}";

  static String m105(mode) => "Режим маршрута: ${mode}";

  static String m106(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m107(name) => "Закрепить ${name}";

  static String m108(pin) => "закреплён ${pin}";

  static String m109(pin, now) => "закреплён ${pin} · идёт через ${now}";

  static String m110(name) => "${name} обновлён";

  static String m111(name) => "${name} загружен из файла";

  static String m112(count, n) =>
      "${Intl.plural(count, one: '${n} узел', few: '${n} узла', many: '${n} узлов', other: '${n} узла')}";

  static String m113(used, total, left) =>
      "${used} из ${total} · осталось ${left}";

  static String m114(count, n) =>
      "${Intl.plural(count, one: '${n} правило', few: '${n} правила', many: '${n} правил', other: '${n} правила')}";

  static String m115(ago) => "обновлён ${ago}";

  static String m116(held, total) =>
      "Ядро приняло ${held} из ${total} правил, поэтому файл не загружен и вернули прежний";

  static String m117(count) =>
      "${Intl.plural(count, one: 'в ${count} группе', few: 'в ${count} группах', many: 'в ${count} группах', other: 'в ${count} группах')}";

  static String m118(order) => "Сортировка: ${order}";

  static String m119(name) => "Открепить ${name}";

  static String m120(count) =>
      "${Intl.plural(count, one: 'остался ${count} день', few: 'осталось ${count} дня', many: 'осталось ${count} дней', other: 'осталось ${count} дня')}";

  static String m121(count) =>
      "${Intl.plural(count, one: 'остался ${count} час', few: 'осталось ${count} часа', many: 'осталось ${count} часов', other: 'осталось ${count} часа')}";

  static String m122(value) => "осталось ${value}";

  static String m123(app) =>
      "Заменить все данные здесь данными из ${app}? Разрешения Android выдаются каждому приложению отдельно, их спросят заново.";

  static String m124(app) => "Перенести из ${app}";

  static String m125(version) => "Доступен Flint ${version}";

  static String m126(version) => "Обновить до ${version}";

  static String m127(label) => "${label} должен быть URL";

  static String m128(count) =>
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
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android-клиент на основе mihomo. Открытый исходный код, без рекламы и телеметрии.",
    ),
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
    "diagActiveCount": m5,
    "diagAddRuleHint": m6,
    "diagAddRuleHintOverride": m7,
    "diagAddRuleHintUntilUpdate": m8,
    "diagAllLevels": MessageLookupByLibrary.simpleMessage("все уровни"),
    "diagApp": MessageLookupByLibrary.simpleMessage("Приложение"),
    "diagAppRoute": MessageLookupByLibrary.simpleMessage("Маршрут приложения"),
    "diagAppUnknown": MessageLookupByLibrary.simpleMessage("не определено"),
    "diagAppUnknownAlways": MessageLookupByLibrary.simpleMessage(
      "Приложение не определено: ядро не нашло процесс",
    ),
    "diagAppUnknownOff": MessageLookupByLibrary.simpleMessage(
      "Приложение не определено: поиск процесса выключен",
    ),
    "diagAppUnknownStrict": MessageLookupByLibrary.simpleMessage(
      "Приложение не определено: поиск процесса включён, только когда его требуют правила",
    ),
    "diagApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Ядро не применило профиль с этим правилом, профиль возвращён как был. Открытые соединения могли оборваться.",
    ),
    "diagAutoScroll": MessageLookupByLibrary.simpleMessage("Автопрокрутка"),
    "diagBatteryText": MessageLookupByLibrary.simpleMessage(
      "Система засчитывает туннелированный трафик приложению-источнику, а Flint отпускает wakelock, как только гаснет экран. Цифры здесь — из счётчиков самой системы.",
    ),
    "diagBatteryTitle": MessageLookupByLibrary.simpleMessage(
      "Почему VPN почти не виден в батарее",
    ),
    "diagBlocked": MessageLookupByLibrary.simpleMessage("блок (REJECT)"),
    "diagChain": MessageLookupByLibrary.simpleMessage("Цепочка"),
    "diagCheckRun": MessageLookupByLibrary.simpleMessage("Проверить"),
    "diagCheckTitle": MessageLookupByLibrary.simpleMessage("Проверка"),
    "diagChecking": MessageLookupByLibrary.simpleMessage("проверяем…"),
    "diagCloseAll": MessageLookupByLibrary.simpleMessage("Закрыть все"),
    "diagCloseConnection": MessageLookupByLibrary.simpleMessage(
      "Закрыть соединение",
    ),
    "diagConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "Соединение закрыто",
    ),
    "diagDnsClear": MessageLookupByLibrary.simpleMessage("Очистить журнал DNS"),
    "diagDnsEmptyText": MessageLookupByLibrary.simpleMessage(
      "Запросы появятся, когда ядро начнёт разрешать имена.",
    ),
    "diagDnsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "DNS-запросов нет",
    ),
    "diagDnsFail": MessageLookupByLibrary.simpleMessage("не отвечает"),
    "diagDnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "diagDnsNoAddress": m9,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("отвечает"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m10,
    "diagDurationMinutes": m11,
    "diagDurationSeconds": m12,
    "diagExportDebugLog": MessageLookupByLibrary.simpleMessage(
      "Экспорт debug.log",
    ),
    "diagExportMissing": MessageLookupByLibrary.simpleMessage(
      "Файла debug.log нет: запись в файл выключена в Логировании.",
    ),
    "diagExportShown": MessageLookupByLibrary.simpleMessage(
      "Экспорт показанных строк",
    ),
    "diagExternalIp": MessageLookupByLibrary.simpleMessage("Внешний IP"),
    "diagFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "diagFakeIpHint": MessageLookupByLibrary.simpleMessage(
      "198.18.x.x — подставные адреса режима fake-ip, настоящий адрес узнаёт сервер.",
    ),
    "diagFilterApp": MessageLookupByLibrary.simpleMessage("Фильтр: приложение"),
    "diagHistory": MessageLookupByLibrary.simpleMessage("История"),
    "diagHistoryCount": m13,
    "diagHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "Здесь появятся соединения, которые прошли через ядро, пока оно работает.",
    ),
    "diagHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "История пуста",
    ),
    "diagInternet": MessageLookupByLibrary.simpleMessage("Интернет через VPN"),
    "diagInternetDirect": MessageLookupByLibrary.simpleMessage(
      "Интернет без прокси",
    ),
    "diagInternetUnknown": MessageLookupByLibrary.simpleMessage(
      "Интернет, маршрут не определён",
    ),
    "diagIpQuality": MessageLookupByLibrary.simpleMessage("Качество IP"),
    "diagIpQualityOpen": MessageLookupByLibrary.simpleMessage("открыть"),
    "diagJustNow": MessageLookupByLibrary.simpleMessage("только что"),
    "diagLogLevel": m14,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("Записей пока нет"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("Включить"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "Включите, чтобы видеть, что делает ядро. Уровень подробности и запись в файл — в Логировании.",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage(
      "Запись логов выключена",
    ),
    "diagMemoryAndIp": m15,
    "diagModeDirect": MessageLookupByLibrary.simpleMessage(
      "В режиме «Без прокси» правила профиля не действуют. Правило для адреса можно добавить в режиме «По правилам».",
    ),
    "diagModeGlobal": MessageLookupByLibrary.simpleMessage(
      "В режиме «Всё через прокси» правила профиля не действуют. Правило для адреса можно добавить в режиме «По правилам».",
    ),
    "diagNoActiveOffText": MessageLookupByLibrary.simpleMessage(
      "VPN выключен. Закрытые соединения хранятся в Истории.",
    ),
    "diagNoActiveOnText": MessageLookupByLibrary.simpleMessage(
      "Закрытые соединения хранятся в Истории.",
    ),
    "diagNoActiveTitle": MessageLookupByLibrary.simpleMessage(
      "Активных соединений нет",
    ),
    "diagNoAnswer": MessageLookupByLibrary.simpleMessage("нет ответа"),
    "diagNoProfile": MessageLookupByLibrary.simpleMessage(
      "Нет активного профиля: правило некуда добавить.",
    ),
    "diagNotChecked": MessageLookupByLibrary.simpleMessage("ещё не проверяли"),
    "diagNothingFound": MessageLookupByLibrary.simpleMessage(
      "Ничего не найдено",
    ),
    "diagOpenHistory": MessageLookupByLibrary.simpleMessage("Открыть историю"),
    "diagProfileChanged": MessageLookupByLibrary.simpleMessage(
      "Профиль изменился, пока правило проверялось; ничего не сохранено. Попробуйте ещё раз.",
    ),
    "diagResourcesSub": MessageLookupByLibrary.simpleMessage(
      "Процессор, wakelock, трафик",
    ),
    "diagRestartConfirm": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "diagRestartCore": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро",
    ),
    "diagRestartCoreSub": MessageLookupByLibrary.simpleMessage(
      "Соединения оборвутся, Flint подключится снова",
    ),
    "diagRestartText": MessageLookupByLibrary.simpleMessage(
      "Соединения оборвутся, Flint подключится снова.",
    ),
    "diagRestartTitle": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро?",
    ),
    "diagRoute": MessageLookupByLibrary.simpleMessage("Куда идёт"),
    "diagRule": MessageLookupByLibrary.simpleMessage("Правило"),
    "diagRuleAdded": m16,
    "diagRuleAddedUntilUpdate": m17,
    "diagRuleFailed": m18,
    "diagRuleFor": m19,
    "diagRuleMaybe": m20,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "Правило не попало в конфиг ядра: скрипт переопределения профиля его убирает.",
    ),
    "diagRuleShadowed": m21,
    "diagSearchConnections": MessageLookupByLibrary.simpleMessage(
      "Адрес или приложение",
    ),
    "diagSearchDns": MessageLookupByLibrary.simpleMessage("Домен"),
    "diagSearchLogs": MessageLookupByLibrary.simpleMessage("Текст в логах"),
    "diagServerAddress": MessageLookupByLibrary.simpleMessage(
      "Это адрес сервера VPN: такое правило оборвёт подключение.",
    ),
    "diagSortSpeed": MessageLookupByLibrary.simpleMessage("По скорости"),
    "diagSortTime": MessageLookupByLibrary.simpleMessage("По времени"),
    "diagSortTooltip": m22,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("По трафику"),
    "diagStartedOn": m23,
    "diagStartedToday": m24,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("Этот адрес"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("К новым записям"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "diagUndoFailed": m25,
    "diagVpnOff": MessageLookupByLibrary.simpleMessage("VPN выключен"),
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
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("выше приложений"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("Добавить условие"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("Что сравнивать"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage(
      "Название или пакет приложения",
    ),
    "edAAppRouted": m26,
    "edAAppliesAtOnce": MessageLookupByLibrary.simpleMessage(
      "Применяется сразу, отменить можно в подсказке внизу.",
    ),
    "edAApps": MessageLookupByLibrary.simpleMessage("Приложения"),
    "edAAppsHiddenText": MessageLookupByLibrary.simpleMessage(
      "Телефон скрывает от Flint часть приложений. Разрешите список установленных приложений, чтобы видеть все.",
    ),
    "edAAppsHiddenTitle": MessageLookupByLibrary.simpleMessage(
      "Часть приложений скрыта",
    ),
    "edAAppsMenu": MessageLookupByLibrary.simpleMessage(
      "Ещё: системные, сбросить",
    ),
    "edAAppsRerouted": m27,
    "edAAppsSummary": m28,
    "edAAutoUpdate": MessageLookupByLibrary.simpleMessage("Обновлять сама"),
    "edAAutoUpdateOff": MessageLookupByLibrary.simpleMessage("Выключено"),
    "edABothText": MessageLookupByLibrary.simpleMessage(
      "В профиле заданы и «только эти», и «кроме этих». Работает как «только эти» без исключённых. Исправьте, чтобы редактировать.",
    ),
    "edABothTitle": MessageLookupByLibrary.simpleMessage(
      "Заданы оба списка приложений",
    ),
    "edAChangeInApps": MessageLookupByLibrary.simpleMessage(
      "Изменить в «Приложениях»",
    ),
    "edAChanged": MessageLookupByLibrary.simpleMessage("Изменённые"),
    "edACmpDomain": MessageLookupByLibrary.simpleMessage("Только этот домен"),
    "edACmpKeyword": MessageLookupByLibrary.simpleMessage("Содержит слово"),
    "edACmpRegex": MessageLookupByLibrary.simpleMessage("Regex"),
    "edACmpSuffix": MessageLookupByLibrary.simpleMessage("С поддоменами"),
    "edACompareAs": MessageLookupByLibrary.simpleMessage(
      "Как сравнивать адрес",
    ),
    "edACreate": MessageLookupByLibrary.simpleMessage("Создать"),
    "edACustomInterval": MessageLookupByLibrary.simpleMessage(
      "Другой интервал…",
    ),
    "edADeleteRule": MessageLookupByLibrary.simpleMessage("Удалить правило"),
    "edADeleteScenario": MessageLookupByLibrary.simpleMessage(
      "Удалить сценарий",
    ),
    "edADeleteScenarioText": m29,
    "edADiscardText": MessageLookupByLibrary.simpleMessage(
      "Правило заполнено не до конца, сохранить его нельзя.",
    ),
    "edADiscardTitle": MessageLookupByLibrary.simpleMessage(
      "Выйти без сохранения?",
    ),
    "edADropConditions": MessageLookupByLibrary.simpleMessage(
      "Убрать порт и сеть",
    ),
    "edAEditorSubtitleFile": MessageLookupByLibrary.simpleMessage(
      "Профиль · локальный файл",
    ),
    "edAEditorSubtitleUrl": MessageLookupByLibrary.simpleMessage(
      "Профиль · подписка по ссылке",
    ),
    "edAEvery6Hours": MessageLookupByLibrary.simpleMessage("Раз в 6 часов"),
    "edAEveryDay": MessageLookupByLibrary.simpleMessage("Раз в сутки"),
    "edAEveryHour": MessageLookupByLibrary.simpleMessage("Каждый час"),
    "edAEveryMinutes": m30,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("Раз в неделю"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage("Всё остальное"),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage(
      "Дальше по общим правилам",
    ),
    "edAFile": MessageLookupByLibrary.simpleMessage("Файл"),
    "edAFileChanged": m31,
    "edAFix": MessageLookupByLibrary.simpleMessage("Исправить"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage(
      "гео-база не знает категорию или страну из правил",
    ),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("Понятно"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("Группы"),
    "edAGroupsCount": m32,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("Только этот домен"),
    "edAHelpKeyword": m33,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("С поддоменами"),
    "edAHelpSuffixKnown": m34,
    "edAIfNothingMatched": MessageLookupByLibrary.simpleMessage(
      "Если ничего не подошло",
    ),
    "edAKeepFileText": MessageLookupByLibrary.simpleMessage(
      "Иначе следующее обновление подписки заменит этот файл.",
    ),
    "edAKeepFileTitle": MessageLookupByLibrary.simpleMessage(
      "Отключить автообновление?",
    ),
    "edAListDomains": MessageLookupByLibrary.simpleMessage("Домены"),
    "edAListInRules": MessageLookupByLibrary.simpleMessage("правилах"),
    "edAListIps": MessageLookupByLibrary.simpleMessage("IP"),
    "edAListMixed": MessageLookupByLibrary.simpleMessage("Смешанный"),
    "edAListOwnLink": MessageLookupByLibrary.simpleMessage("Своя ссылка"),
    "edAListPasted": MessageLookupByLibrary.simpleMessage("Вставленный"),
    "edAListUsedIn": m35,
    "edAListsCount": m36,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "Список — набор доменов или IP по ссылке. В правило его добавляют через «По списку».",
    ),
    "edALoadFailed": m37,
    "edAMatchWhen": MessageLookupByLibrary.simpleMessage("Совпадает, когда"),
    "edAMinutes": MessageLookupByLibrary.simpleMessage("Минуты"),
    "edAModeAll": MessageLookupByLibrary.simpleMessage("Все"),
    "edAModeAllHint": MessageLookupByLibrary.simpleMessage(
      "Через VPN идут все приложения.",
    ),
    "edAModeExcept": MessageLookupByLibrary.simpleMessage("Кроме"),
    "edAModeExceptHint": MessageLookupByLibrary.simpleMessage(
      "Через VPN идут все приложения, кроме выбранных.",
    ),
    "edAModeSelected": MessageLookupByLibrary.simpleMessage("Выбранные"),
    "edAModeSelectedHint": MessageLookupByLibrary.simpleMessage(
      "Через VPN идут только выбранные приложения, остальные — мимо.",
    ),
    "edAModeSwitched": m38,
    "edAMore": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("Точнее"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage(
      "Порт, сеть, способ сравнения",
    ),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Переопределение, YAML, экспорт",
    ),
    "edANamesMore": m39,
    "edANamesTwo": m40,
    "edANetAny": MessageLookupByLibrary.simpleMessage("Любая"),
    "edANeverUpdated": MessageLookupByLibrary.simpleMessage(
      "Ещё не обновлялась",
    ),
    "edANewList": MessageLookupByLibrary.simpleMessage("Новый список"),
    "edANewRule": MessageLookupByLibrary.simpleMessage("Новое правило"),
    "edANewScenario": MessageLookupByLibrary.simpleMessage("Новый сценарий"),
    "edANoApps": MessageLookupByLibrary.simpleMessage("Приложения не найдены"),
    "edANoLists": MessageLookupByLibrary.simpleMessage(
      "В профиле нет списков. Добавьте их на вкладке «Списки».",
    ),
    "edANoLists2": MessageLookupByLibrary.simpleMessage("Списков пока нет"),
    "edANoResolve": MessageLookupByLibrary.simpleMessage("Только по IP"),
    "edANoResolveHint": MessageLookupByLibrary.simpleMessage(
      "Не узнавать IP домена",
    ),
    "edANoRules": MessageLookupByLibrary.simpleMessage("Правил пока нет"),
    "edANoRulesText": MessageLookupByLibrary.simpleMessage(
      "Всё идёт туда, куда указывает «Всё остальное».",
    ),
    "edANoScenarioForCombined": MessageLookupByLibrary.simpleMessage(
      "Составное правило нельзя отправить в сценарий",
    ),
    "edANoScenarios": MessageLookupByLibrary.simpleMessage(
      "Сценариев пока нет",
    ),
    "edANobodyUses": MessageLookupByLibrary.simpleMessage(
      "Ни одно приложение не использует",
    ),
    "edANodes": MessageLookupByLibrary.simpleMessage("Узлы"),
    "edANodesCount": m41,
    "edANotFound": MessageLookupByLibrary.simpleMessage(
      "Этого профиля больше нет",
    ),
    "edANotUsed": MessageLookupByLibrary.simpleMessage("не используется"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage(
      "Ничего не найдено",
    ),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("Все условия"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("Ни одно"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("Любое условие"),
    "edAOtherType": MessageLookupByLibrary.simpleMessage("Другой тип…"),
    "edAOverride": MessageLookupByLibrary.simpleMessage("Переопределение"),
    "edAPickApp": MessageLookupByLibrary.simpleMessage("Выбрать приложение"),
    "edAPickCategory": MessageLookupByLibrary.simpleMessage(
      "Выбрать категорию",
    ),
    "edAPickCountry": MessageLookupByLibrary.simpleMessage("Выбрать страну"),
    "edAPortAny": MessageLookupByLibrary.simpleMessage("Любой"),
    "edAPortInvalid": MessageLookupByLibrary.simpleMessage("От 1 до 65535"),
    "edAPresetAdded": m42,
    "edAPresetLan": MessageLookupByLibrary.simpleMessage("Локальная сеть"),
    "edAPresetQuic": MessageLookupByLibrary.simpleMessage("QUIC, STUN, DoT"),
    "edAPresetSystem": MessageLookupByLibrary.simpleMessage(
      "Системные сервисы",
    ),
    "edAPresetTorrent": MessageLookupByLibrary.simpleMessage("BitTorrent"),
    "edAPresets": MessageLookupByLibrary.simpleMessage("Готовые"),
    "edAProfileName": MessageLookupByLibrary.simpleMessage("Имя профиля"),
    "edARename": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "edAReplaceFile": MessageLookupByLibrary.simpleMessage("Заменить файл"),
    "edAResetApps": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "edAResetAppsConfirm": MessageLookupByLibrary.simpleMessage(
      "Все приложения вернутся к тому, что задаёт режим.",
    ),
    "edARouteBlock": MessageLookupByLibrary.simpleMessage("Блокировать"),
    "edARouteBlockHint": MessageLookupByLibrary.simpleMessage(
      "Приложение не выйдет в сеть",
    ),
    "edARouteByRules": MessageLookupByLibrary.simpleMessage("По правилам"),
    "edARouteByRulesHint": MessageLookupByLibrary.simpleMessage(
      "Как решат правила и «Всё остальное»",
    ),
    "edARouteDirectHint": MessageLookupByLibrary.simpleMessage(
      "Напрямую, без туннеля",
    ),
    "edARouteDirectly": MessageLookupByLibrary.simpleMessage("Напрямую"),
    "edARouteDirectlyHint": m43,
    "edARouteGroupHint": MessageLookupByLibrary.simpleMessage(
      "Через эту группу профиля",
    ),
    "edARouteSheetCrumb": MessageLookupByLibrary.simpleMessage(
      "Куда идёт трафик приложения",
    ),
    "edARouteVpnHint": MessageLookupByLibrary.simpleMessage(
      "Весь трафик приложения через сервер",
    ),
    "edARuleAdded": MessageLookupByLibrary.simpleMessage("Правило добавлено"),
    "edARuleDeleted": MessageLookupByLibrary.simpleMessage("Правило удалено"),
    "edARuleMoved": MessageLookupByLibrary.simpleMessage("Правило перемещено"),
    "edARuleRouted": m44,
    "edARules": MessageLookupByLibrary.simpleMessage("Правила"),
    "edARulesCount": m45,
    "edARulesHint": MessageLookupByLibrary.simpleMessage(
      "Проверяются сверху вниз до первого совпадения.",
    ),
    "edASaveFailed": m46,
    "edAScenarioGoes": m47,
    "edAScenarioInUse": m48,
    "edAScenarioMenu": MessageLookupByLibrary.simpleMessage(
      "Ещё: переименовать, удалить",
    ),
    "edAScenarioName": MessageLookupByLibrary.simpleMessage(
      "Название сценария",
    ),
    "edAScenarioRulesHint": m49,
    "edAScenarioSubtitle": m50,
    "edAScenariosCount": m51,
    "edAScenariosHint": MessageLookupByLibrary.simpleMessage(
      "Сценарий — свой набор правил. Его назначают приложению или правилу как «Куда».",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("Поиск"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("Поиск приложений"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("Поиск правил"),
    "edASegLists": MessageLookupByLibrary.simpleMessage("Списки"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("Сценарии"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage(
      "Показывать системные",
    ),
    "edASpareMatch": m52,
    "edASpareMatchHint": m53,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("Адрес"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("По списку"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("Подписка"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Ссылка подписки",
    ),
    "edASubscriptionsCount": m54,
    "edASwitch": MessageLookupByLibrary.simpleMessage("Сменить"),
    "edATurnOff": MessageLookupByLibrary.simpleMessage("Отключить"),
    "edATypeApp": MessageLookupByLibrary.simpleMessage("Приложение"),
    "edATypeAppPath": MessageLookupByLibrary.simpleMessage("Путь приложения"),
    "edATypeAppPathRegex": MessageLookupByLibrary.simpleMessage(
      "Путь приложения по regex",
    ),
    "edATypeAppPathWildcard": MessageLookupByLibrary.simpleMessage(
      "Путь приложения по маске",
    ),
    "edATypeAppRegex": MessageLookupByLibrary.simpleMessage(
      "Приложение по regex",
    ),
    "edATypeAppWildcard": MessageLookupByLibrary.simpleMessage(
      "Приложение по маске",
    ),
    "edATypeAsn": MessageLookupByLibrary.simpleMessage("Оператор сети (ASN)"),
    "edATypeChip": MessageLookupByLibrary.simpleMessage("Тип"),
    "edATypeComposite": MessageLookupByLibrary.simpleMessage("Составное"),
    "edATypeCountry": MessageLookupByLibrary.simpleMessage("Страна"),
    "edATypeDomain": MessageLookupByLibrary.simpleMessage("Домен"),
    "edATypeGeosite": MessageLookupByLibrary.simpleMessage("Гео-категория"),
    "edATypeIp": MessageLookupByLibrary.simpleMessage("Диапазон IP"),
    "edATypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP-суффикс"),
    "edATypeKeyword": MessageLookupByLibrary.simpleMessage("Слово в адресе"),
    "edATypeList": MessageLookupByLibrary.simpleMessage("Список"),
    "edATypeNetwork": MessageLookupByLibrary.simpleMessage("Сеть"),
    "edATypeOther": MessageLookupByLibrary.simpleMessage("Правило"),
    "edATypePort": MessageLookupByLibrary.simpleMessage("Порт"),
    "edATypeRegex": MessageLookupByLibrary.simpleMessage("Адрес по regex"),
    "edATypeSrcAsn": MessageLookupByLibrary.simpleMessage(
      "Оператор источника (ASN)",
    ),
    "edATypeSrcCountry": MessageLookupByLibrary.simpleMessage(
      "Страна источника",
    ),
    "edATypeSrcIp": MessageLookupByLibrary.simpleMessage("IP источника"),
    "edATypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "IP-суффикс источника",
    ),
    "edATypeSrcPort": MessageLookupByLibrary.simpleMessage("Порт источника"),
    "edATypeSuffix": MessageLookupByLibrary.simpleMessage("Домен и поддомены"),
    "edATypeUid": MessageLookupByLibrary.simpleMessage("ID пользователя (UID)"),
    "edATypeWildcard": MessageLookupByLibrary.simpleMessage("Домен по маске"),
    "edAUpdateFailed": m55,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("Обновить сейчас"),
    "edAUpdatedAgo": m56,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("Это не ссылка"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "При обновлении её сценарии, списки и группы заменятся, маршруты приложений останутся. Правила, которые должны это пережить, добавляйте в Дополнительно → Переопределение.",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage(
      "Подписка заменит часть правок",
    ),
    "edAUsedBy": m57,
    "edAUsedByTitle": m58,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage(
      "Не похоже на адрес, IP, страну или приложение",
    ),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage(
      "Адрес, IP, страна или приложение",
    ),
    "edAValueNotType": m59,
    "edAWhat": MessageLookupByLibrary.simpleMessage("Что"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(
      " · понято по вводу, можно сменить",
    ),
    "edAWhere": MessageLookupByLibrary.simpleMessage("Куда"),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Редактировать глобальные правила",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Редактировать правило"),
    "emptyTip": m60,
    "en": MessageLookupByLibrary.simpleMessage("Английский"),
    "engine": MessageLookupByLibrary.simpleMessage("Движок"),
    "existsTip": m61,
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивные"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("Внешнее получение"),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Фильтр Fakeip"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Диапазон Fakeip"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Точная передача"),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Прямая загрузка профиля"),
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
    "forkOf": m62,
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
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Перейти к настройке скрипта",
    ),
    "groupNow": MessageLookupByLibrary.simpleMessage("сейчас"),
    "groupOpen": m63,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Хотите сохранить изменения в кэше?",
    ),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Прятать из недавних задач",
    ),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Иконка не показывается в списке недавних приложений, когда оно уходит в фон",
    ),
    "homeActive": MessageLookupByLibrary.simpleMessage("Активный"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("Добавить"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("Добавить по ссылке"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("добавляем профиль…"),
    "homeAgoDays": m64,
    "homeAgoHours": m65,
    "homeAgoJustNow": MessageLookupByLibrary.simpleMessage("только что"),
    "homeAgoMinutes": m66,
    "homeAllServers": MessageLookupByLibrary.simpleMessage("Все серверы"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage(
      "Профиль не применился вовремя",
    ),
    "homeApplying": MessageLookupByLibrary.simpleMessage("применяем…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("Применяем…"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage(
      "Отменить подключение",
    ),
    "homeCheckFailedText": m67,
    "homeCheckFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Интернет через VPN не работает",
    ),
    "homeCheckingFirst": MessageLookupByLibrary.simpleMessage("Проверяем…"),
    "homeCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "Проверяем интернет…",
    ),
    "homeClipboardHasLink": MessageLookupByLibrary.simpleMessage(
      "В буфере есть ссылка",
    ),
    "homeClipboardNote": MessageLookupByLibrary.simpleMessage(
      "Буфер обмена читается, только когда открыто это окно.",
    ),
    "homeClipboardText": MessageLookupByLibrary.simpleMessage("Текст профиля"),
    "homeConnectManual": MessageLookupByLibrary.simpleMessage(
      "Включить вручную до смены сети",
    ),
    "homeConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "homeConnecting": MessageLookupByLibrary.simpleMessage("Подключаемся…"),
    "homeCopyLink": MessageLookupByLibrary.simpleMessage("Скопировать ссылку"),
    "homeCoreDownloaded": m68,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Ядро не запустилось",
    ),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("Ядро"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage(
      "Вернуть встроенное",
    ),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "homeDeleteActiveText": m69,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "Это последний профиль: VPN выключится.",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "Профиль и его файл удалятся без возможности вернуть.",
    ),
    "homeDeleteTitle": m70,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("Диагностика"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("Перетащить"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("Пустой профиль"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage(
      "Собрать узлы и правила самому",
    ),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage(
      "Новый профиль",
    ),
    "homeErrCheckText": m71,
    "homeErrCheckTextPort": m72,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage(
      "Сервер не отвечает",
    ),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage(
      "Ссылка не распознана",
    ),
    "homeErrNoReplyText": MessageLookupByLibrary.simpleMessage(
      "Повторите, когда ядро снова ответит.",
    ),
    "homeErrNoReplyTitle": MessageLookupByLibrary.simpleMessage(
      "Ядро не ответило — профиль сохранён",
    ),
    "homeErrPermText": MessageLookupByLibrary.simpleMessage(
      "Профиль сохранён. Разрешите Flint создать VPN-подключение.",
    ),
    "homeErrPermTitle": MessageLookupByLibrary.simpleMessage(
      "Android не дал включить VPN",
    ),
    "homeExport": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "homeExported": MessageLookupByLibrary.simpleMessage("Профиль сохранён"),
    "homeFile": MessageLookupByLibrary.simpleMessage("Файл"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage(
      "YAML-профиль с телефона",
    ),
    "homeFirstConnect": m73,
    "homeGroupAuto": MessageLookupByLibrary.simpleMessage("Авто"),
    "homeGroupBalance": MessageLookupByLibrary.simpleMessage("Балансировка"),
    "homeGroupFallback": MessageLookupByLibrary.simpleMessage("Резерв"),
    "homeGroupManual": MessageLookupByLibrary.simpleMessage("Вручную"),
    "homeGroupRelay": MessageLookupByLibrary.simpleMessage("Цепочка"),
    "homeGroupSection": m74,
    "homeGroups": m75,
    "homeLater": MessageLookupByLibrary.simpleMessage("Позже"),
    "homeLink": MessageLookupByLibrary.simpleMessage("Ссылка"),
    "homeLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Ссылка скопирована",
    ),
    "homeLinkField": MessageLookupByLibrary.simpleMessage(
      "Ссылка или адрес подписки",
    ),
    "homeLinkFieldHint": MessageLookupByLibrary.simpleMessage(
      "vless://, https://…",
    ),
    "homeLinkHint": MessageLookupByLibrary.simpleMessage(
      "Ввести адрес подписки вручную",
    ),
    "homeLinkInvalid": MessageLookupByLibrary.simpleMessage(
      "Flint не нашёл здесь ссылку или профиль",
    ),
    "homeManualProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль выбран вручную для ",
    ),
    "homeManualTitle": MessageLookupByLibrary.simpleMessage(
      "Вручную до смены сети",
    ),
    "homeManualVpnOff": MessageLookupByLibrary.simpleMessage(
      "VPN выключен вопреки правилу для ",
    ),
    "homeManualVpnOn": MessageLookupByLibrary.simpleMessage(
      "VPN включён вопреки правилу для ",
    ),
    "homeModeDirect": MessageLookupByLibrary.simpleMessage("Без прокси"),
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage(
      "Напрямую, туннель остаётся",
    ),
    "homeModeGlobal": MessageLookupByLibrary.simpleMessage("Всё через прокси"),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage(
      "Через выбранный узел",
    ),
    "homeModeRule": MessageLookupByLibrary.simpleMessage("По правилам"),
    "homeModeRuleHint": MessageLookupByLibrary.simpleMessage(
      "Как задано в профиле",
    ),
    "homeMoveDown": MessageLookupByLibrary.simpleMessage("Переместить ниже"),
    "homeMoveUp": MessageLookupByLibrary.simpleMessage("Переместить выше"),
    "homeNetworkCellular": MessageLookupByLibrary.simpleMessage(
      "мобильная сеть",
    ),
    "homeNetworkEthernet": MessageLookupByLibrary.simpleMessage("Ethernet"),
    "homeNetworkNone": MessageLookupByLibrary.simpleMessage("нет сети"),
    "homeNetworkWifi": m76,
    "homeNetworkWifiUnnamed": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "homeNoGroups": MessageLookupByLibrary.simpleMessage(
      "Группы появятся, когда профиль загрузится",
    ),
    "homeNoGroupsToPick": MessageLookupByLibrary.simpleMessage(
      "нет групп для выбора",
    ),
    "homeNoInternet": MessageLookupByLibrary.simpleMessage("Нет интернета"),
    "homeNoServersNotice": MessageLookupByLibrary.simpleMessage(
      "В профиле нет серверов — трафик пойдёт по правилам напрямую",
    ),
    "homeNodes": m77,
    "homeOff": MessageLookupByLibrary.simpleMessage("Отключено"),
    "homeOnboardText": MessageLookupByLibrary.simpleMessage(
      "Ссылка на подписку или на сервер. Формат Flint определит сам.",
    ),
    "homeOnboardTitle": MessageLookupByLibrary.simpleMessage(
      "Добавьте профиль",
    ),
    "homeOpenDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Открыть диагностику",
    ),
    "homeOtherLink": MessageLookupByLibrary.simpleMessage("Другая ссылка"),
    "homeOtherWays": MessageLookupByLibrary.simpleMessage(
      "Или другим способом",
    ),
    "homePasteAndConnect": MessageLookupByLibrary.simpleMessage(
      "Вставить и подключить",
    ),
    "homePasteClipboard": MessageLookupByLibrary.simpleMessage(
      "Вставить из буфера",
    ),
    "homePortOnlyLink": MessageLookupByLibrary.simpleMessage(
      "VPN выключен · режим «Только порт»",
    ),
    "homePortWorks": m78,
    "homeProfileActions": m79,
    "homeProfileRefused": m80,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QR-код"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("Сканировать камерой"),
    "homeQuota": m81,
    "homeQuotaUntil": m82,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("Восстанавливаем…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage(
      "Туннель упал, поднимаем его снова",
    ),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage(
      "Вернуть автоматику",
    ),
    "homeRetry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("Маршрут"),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage(
      "Выключен правилом по сети: ",
    ),
    "homeServer": MessageLookupByLibrary.simpleMessage("Сервер"),
    "homeStepDone": MessageLookupByLibrary.simpleMessage("готово"),
    "homeStepFailed": MessageLookupByLibrary.simpleMessage("ошибка"),
    "homeStepGranted": MessageLookupByLibrary.simpleMessage("выдано"),
    "homeStepInternet": MessageLookupByLibrary.simpleMessage(
      "Интернет через VPN",
    ),
    "homeStepInternetProxy": MessageLookupByLibrary.simpleMessage(
      "Интернет через прокси",
    ),
    "homeStepLink": MessageLookupByLibrary.simpleMessage("Ссылка распознана"),
    "homeStepLinkFailed": MessageLookupByLibrary.simpleMessage("не распознана"),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("нет ответа"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("нет серверов"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("не применён"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("не выдано"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("не нужно"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage(
      "Разрешение Android",
    ),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("только порт"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("выполняется"),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "homeStepTunnelUp": MessageLookupByLibrary.simpleMessage("поднят"),
    "homeStepWaiting": MessageLookupByLibrary.simpleMessage("ожидает"),
    "homeStopPort": MessageLookupByLibrary.simpleMessage(
      "Остановить прокси-порт",
    ),
    "homeTapManual": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы включить до смены сети",
    ),
    "homeTapToConnect": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы подключиться",
    ),
    "homeTunnelOnFor": m83,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("Обновить"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("Обновить все"),
    "homeUpdateFailed": m84,
    "homeUpdatedAgo": m85,
    "homeUpdatedAgoTitle": m86,
    "homeVerified": MessageLookupByLibrary.simpleMessage("Проверено через VPN"),
    "homeWaitingConsent": MessageLookupByLibrary.simpleMessage(
      "Ждём разрешения Android",
    ),
    "homeWaitingConsentHint": MessageLookupByLibrary.simpleMessage(
      "Подтвердите VPN-подключение в окне Android",
    ),
    "homeYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hosts": MessageLookupByLibrary.simpleMessage("Хосты"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("Добавить Hosts"),
    "hoursAgo": m87,
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Импорт из URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("Внутренний журнал"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "Хранить последние события на экране Логи (внутренний буфер, не Android logcat)",
    ),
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
    "ipQualityIntro": m88,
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
    "libLoadFailed": m89,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Требуется обновление приложения",
    ),
    "libNotAttached": m90,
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
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест журналов"),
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
    "minutesAgo": m91,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "monthsAgo": m92,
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
    "networkRulesNetWifiNamed": m93,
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
    "nullTip": m94,
    "numberTip": m95,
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
    "pinNowVia": m96,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Вернуть авто"),
    "pinnedNode": m97,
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
    "portTip": m98,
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
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileGroupCount": m99,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Профиль был изменен. Хотите отключить автообновление?",
    ),
    "profileNodeCount": m100,
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "project": MessageLookupByLibrary.simpleMessage("Проект"),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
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
    "quickStartImported": MessageLookupByLibrary.simpleMessage("Импортировано"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage(
      "В том, что вы вставили, серверы не найдены",
    ),
    "quickStartPasteHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку, QR или код от провайдера",
    ),
    "quickStartPasteKey": MessageLookupByLibrary.simpleMessage("Вставьте ключ"),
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
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Сбросить к значениям по умолчанию?",
    ),
    "resetSection": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Убедитесь, что хотите сбросить",
    ),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage(
      "Время процессора",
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
      "Время от батареи, которое покрывает отчёт",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Ресурсы"),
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
    "routingAddList": MessageLookupByLibrary.simpleMessage("Добавить список"),
    "routingAddServer": MessageLookupByLibrary.simpleMessage("Добавить сервер"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось применить изменение",
    ),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage(
      "Смешанные правила",
    ),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("Домены"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage(
      "Диапазоны IP",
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
    "routingGroupVia": m101,
    "routingGroups": MessageLookupByLibrary.simpleMessage("Группы"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать ссылку",
    ),
    "routingListName": MessageLookupByLibrary.simpleMessage("Название списка"),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Сменить режим?",
    ),
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("Пока нет групп"),
    "routingNoServers": MessageLookupByLibrary.simpleMessage(
      "Пока нет серверов",
    ),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage(
      "По одному домену в строке",
    ),
    "routingProxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "Это продвинутая группа, правьте её в YAML",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage(
      "Правила маршрутизации",
    ),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage(
      "Сервер добавлен",
    ),
    "routingServerCount": m102,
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
    "ru": MessageLookupByLibrary.simpleMessage("Русский"),
    "rule": MessageLookupByLibrary.simpleMessage("Правило"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Название правила"),
    "ruleNameOptional": MessageLookupByLibrary.simpleMessage(
      "Название (необязательно)",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Сохранить изменения?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Режим скрипта, использование внешних расширяющих скриптов, предоставление возможности переопределения конфигурации одним кликом",
    ),
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("Скрипт обновлён"),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectedCountTitle": m103,
    "serverHttpError": m104,
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "size": MessageLookupByLibrary.simpleMessage("Размер"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks-порт"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Исходный IP"),
    "srvAllServers": MessageLookupByLibrary.simpleMessage("Все серверы"),
    "srvCollapseAll": MessageLookupByLibrary.simpleMessage(
      "Свернуть все группы",
    ),
    "srvDirectText": MessageLookupByLibrary.simpleMessage(
      "Трафик идёт напрямую, без серверов. Группы не используются, пока режим не сменится.",
    ),
    "srvEmptyText": MessageLookupByLibrary.simpleMessage(
      "Добавьте профиль на главной — его группы и узлы появятся здесь.",
    ),
    "srvEmptyTitle": MessageLookupByLibrary.simpleMessage("Серверов пока нет"),
    "srvGroupsJump": MessageLookupByLibrary.simpleMessage("Группы"),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage(
      "Нажмите на задержку, чтобы проверить один узел.",
    ),
    "srvModeChip": m105,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("Без прокси"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage("Всё через прокси"),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("По правилам"),
    "srvNodeCount": m106,
    "srvPinNode": m107,
    "srvPinnedLine": m108,
    "srvPinnedVia": m109,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage(
      "Провайдер уже обновляется",
    ),
    "srvProviderDone": m110,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("Из файла"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "встроенный, обновлять нечего",
    ),
    "srvProviderLoaded": m111,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "локальный файл, обновлять нечего",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило загрузку, файл не загружен",
    ),
    "srvProviderNodeCount": m112,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "Профиль сменился, файл не загружен",
    ),
    "srvProviderQuota": m113,
    "srvProviderRuleCount": m114,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("Обновить"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило обновление",
    ),
    "srvProviderUpdated": m115,
    "srvProviders": MessageLookupByLibrary.simpleMessage("Провайдеры"),
    "srvProvidersDone": MessageLookupByLibrary.simpleMessage(
      "Провайдеры обновлены",
    ),
    "srvProvidersEmpty": MessageLookupByLibrary.simpleMessage(
      "В профиле нет провайдеров",
    ),
    "srvProvidersEmptyText": MessageLookupByLibrary.simpleMessage(
      "Подписки с узлами и списки правил появятся здесь, если профиль их задаёт.",
    ),
    "srvProvidersFailed": MessageLookupByLibrary.simpleMessage(
      "Не все провайдеры обновились",
    ),
    "srvProvidersHint": MessageLookupByLibrary.simpleMessage(
      "Провайдеры приходят из профиля. Остаток трафика показывается, если провайдер его сообщает.",
    ),
    "srvProvidersNodes": MessageLookupByLibrary.simpleMessage("Узлы"),
    "srvProvidersRules": MessageLookupByLibrary.simpleMessage("Правила"),
    "srvProvidersUpdateAll": MessageLookupByLibrary.simpleMessage(
      "Обновить все",
    ),
    "srvRoute": MessageLookupByLibrary.simpleMessage("Текущий маршрут"),
    "srvRuleFileEmpty": MessageLookupByLibrary.simpleMessage(
      "В файле нет правил для этого списка",
    ),
    "srvRuleFileNotList": MessageLookupByLibrary.simpleMessage(
      "Это не список правил в формате провайдера",
    ),
    "srvRuleFilePartial": m116,
    "srvRuleFileRefused": MessageLookupByLibrary.simpleMessage(
      "Ядро не приняло файл, вернули прежний",
    ),
    "srvRuleFileUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило, что взяло новый список, поэтому вернули прежний",
    ),
    "srvRuleFileUnverifiable": MessageLookupByLibrary.simpleMessage(
      "Не удалось проверить, что ядро возьмёт этот список, поэтому файл не загружен",
    ),
    "srvSearch": MessageLookupByLibrary.simpleMessage("Поиск"),
    "srvSearchClose": MessageLookupByLibrary.simpleMessage("Закрыть поиск"),
    "srvSearchEmpty": MessageLookupByLibrary.simpleMessage("Ничего не нашлось"),
    "srvSearchEmptyText": MessageLookupByLibrary.simpleMessage(
      "Поиск идёт по именам узлов во всех группах.",
    ),
    "srvSearchHint": MessageLookupByLibrary.simpleMessage("Имя узла"),
    "srvSearchInGroups": m117,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage(
      "Показать выбранный узел",
    ),
    "srvSort": m118,
    "srvSortDelay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "srvSortName": MessageLookupByLibrary.simpleMessage("Имя"),
    "srvSortProfile": MessageLookupByLibrary.simpleMessage("Как в профиле"),
    "srvTestAll": MessageLookupByLibrary.simpleMessage("Все группы"),
    "srvTestAllTooltip": MessageLookupByLibrary.simpleMessage(
      "Проверить все группы",
    ),
    "srvTypeFallback": MessageLookupByLibrary.simpleMessage("Резерв"),
    "srvTypeLoadBalance": MessageLookupByLibrary.simpleMessage("Балансировка"),
    "srvTypeRelay": MessageLookupByLibrary.simpleMessage("Цепочка"),
    "srvTypeSelect": MessageLookupByLibrary.simpleMessage("Вручную"),
    "srvTypeUrlTest": MessageLookupByLibrary.simpleMessage("Авто"),
    "srvUnpinNode": m119,
    "stackMode": MessageLookupByLibrary.simpleMessage("Режим стека"),
    "standard": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Стандартный режим, переопределение базовой конфигурации, предоставление возможности простого добавления правил",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Системный DNS будет использоваться при выключении",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Стоп"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "subDaysLeft": m120,
    "subExpired": MessageLookupByLibrary.simpleMessage("Истекла"),
    "subHoursLeft": m121,
    "subRemaining": m122,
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
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Тональный акцент"),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy-порт"),
    "traffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage(
      "Использование трафика",
    ),
    "transferConfirm": m123,
    "transferFrom": m124,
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
    "updateAvailable": m125,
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
    "updateToVersion": m126,
    "updates": MessageLookupByLibrary.simpleMessage("Обновления"),
    "upload": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Получить профиль через URL",
    ),
    "urlTip": m127,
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
    "yearsAgo": m128,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Упрощенный китайский"),
  };
}
