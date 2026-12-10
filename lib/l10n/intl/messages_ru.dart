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

  static String m3(count) =>
      "${Intl.plural(count, one: '${count} активное', few: '${count} активных', many: '${count} активных', other: '${count} активных')}";

  static String m4(rule, profile) =>
      "Добавит правило «${rule}» в ${profile} и применит сразу. Можно отменить.";

  static String m5(rule, profile) =>
      "Добавит правило «${rule}» в Переопределение профиля ${profile}: оно переживёт обновление подписки. Применится сразу, можно отменить.";

  static String m6(rule, profile) =>
      "Добавит правило «${rule}» в файл профиля ${profile} и применит сразу. Профиль собирается скриптом, поэтому правило продержится до следующего обновления подписки. Можно отменить.";

  static String m7(rcode) => "адреса нет (${rcode})";

  static String m8(hours, minutes) => "${hours} ч ${minutes} мин";

  static String m9(minutes, seconds) => "${minutes} мин ${seconds} с";

  static String m10(seconds) => "${seconds} с";

  static String m11(count) => "${count} в истории";

  static String m12(level) => "Уровень: ${level}";

  static String m13(memory, ip) => "Память ${memory} · Локальный IP ${ip}";

  static String m14(rule) => "Правило добавлено: ${rule}";

  static String m15(rule) =>
      "Правило добавлено до следующего обновления подписки: ${rule}";

  static String m16(error) => "Ядро не приняло правило: ${error}";

  static String m17(address) => "Правило для ${address}";

  static String m18(rule) =>
      "Правило сохранено, но раньше стоит «${rule}»: оно может перехватить этот адрес.";

  static String m19(rule) =>
      "Не сработает: раньше стоит правило «${rule}». Измените или уберите его в профиле или в Переопределении.";

  static String m20(order) => "Сортировка: ${order}";

  static String m21(date) => "начато ${date}";

  static String m22(time) => "начато сегодня в ${time}";

  static String m23(error) => "Не удалось отменить: ${error}";

  static String m24(app, route) => "${app} → ${route}";

  static String m25(count, group) =>
      "${Intl.plural(count, one: '${count} приложение теперь идёт', few: '${count} приложения теперь идут', many: '${count} приложений теперь идут', other: '${count} приложения теперь идут')} через «${group}»: сценария или группы в подписке больше нет";

  static String m26(mode, count) => "${mode} · изменено ${count}";

  static String m27(name) => "Сценарий «${name}» и его правила будут удалены.";

  static String m28(count) => "Раз в ${count} мин";

  static String m29(time) => "Изменён ${time}";

  static String m30(count) =>
      "${Intl.plural(count, one: '${count} группа', few: '${count} группы', many: '${count} групп', other: '${count} группы')}";

  static String m31(word) => "Любой адрес со словом «${word}»";

  static String m32(names) => "С поддоменами: ${names}";

  static String m33(names) => "используется в ${names}";

  static String m34(count) =>
      "${Intl.plural(count, one: '${count} список', few: '${count} списка', many: '${count} списков', other: '${count} списка')}";

  static String m35(error) => "Не удалось прочитать профиль: ${error}";

  static String m36(mode) => "Режим: ${mode}";

  static String m37(names, count) => "${names} и ещё ${count}";

  static String m38(first, second) => "${first} и ${second}";

  static String m39(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m40(reason) => "Не обновилась: ${reason}";

  static String m41(reason, time) =>
      "Не обновилась: ${reason} · последняя удачная ${time}";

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

  static String m52(section) =>
      "Раздел «${section}» этого профиля использует якоря YAML — измените его в редакторе YAML";

  static String m53(section) =>
      "Не удалось записать раздел «${section}» — измените его в редакторе YAML";

  static String m54(target) => "есть запасной MATCH: ${target}";

  static String m55(target) =>
      "Запасной MATCH: ${target}. Он берёт UDP, который не может передать основной; меняется в YAML.";

  static String m56(count) =>
      "${Intl.plural(count, one: '${count} подписка', few: '${count} подписки', many: '${count} подписок', other: '${count} подписки')}";

  static String m57(error) => "Не обновилась: ${error}";

  static String m58(time) => "Обновлена ${time}";

  static String m59(names) => "используют ${names}";

  static String m60(names) => "Используют: ${names}";

  static String m61(type) => "Не подходит для «${type}»";

  static String m62(key, name) =>
      "«${name}», ${key}: ошибка в регулярном выражении";

  static String m63(name, section) =>
      "список «${name}» такого типа не подходит для настроек ${section}";

  static String m64(key, name, reason) => "узел «${name}», ${key}: ${reason}";

  static String m65(line) => "у правила «${line}» нет цели";

  static String m66(group) =>
      "Нельзя удалить: группа ${group} останется пустой, а на неё ссылаются правила";

  static String m67(node) =>
      "Нельзя удалить: через группу подключается узел ${node}";

  static String m68(number) =>
      "Нельзя удалить: на группу ссылается правило ${number}";

  static String m69(scenario) =>
      "Нельзя удалить: на группу ссылается сценарий ${scenario}";

  static String m70(section) =>
      "Нельзя удалить: на него ссылаются настройки ${section} профиля";

  static String m71(name, node) =>
      "Нельзя удалить: через ${name} подключается узел ${node}";

  static String m72(name) =>
      "Нельзя удалить: ${name} используется во «Всём остальном»";

  static String m73(name, number) =>
      "Нельзя удалить: ${name} используется в правиле ${number}";

  static String m74(name, scenario) =>
      "Нельзя удалить: ${name} используется в сценарии ${scenario}";

  static String m75(group) =>
      "Нельзя удалить: правила «Через VPN» в Переопределении идут через группу ${group}";

  static String m76(seconds) => "Проверка раз в ${seconds} с";

  static String m77(profile) => "${profile} · собранный конфиг";

  static String m78(error) => "Ядро не приняло: ${error}";

  static String m79(names) => "ссылаются друг на друга по кругу: ${names}";

  static String m80(next) =>
      "Это активный профиль: активным станет ${next}. Отменить это нельзя.";

  static String m81(name) => "Удалить ${name}?";

  static String m82(profile) => "Удалить ${profile}?";

  static String m83(count) => "Удалить (${count})";

  static String m84(name) => "Удалено: ${name}";

  static String m85(name) => "сценарий ${name}";

  static String m86(name) => "Дублировать ${name}";

  static String m87(name) => "Добавлена копия: ${name}";

  static String m88(count) =>
      "${Intl.plural(count, one: '${count} запись', few: '${count} записи', many: '${count} записей', other: '${count} записи')}";

  static String m89(profile) => "Сохранить ${profile} в файл";

  static String m90(profile) => "${profile} · для этого профиля";

  static String m91(name) => "из подписки ${name}";

  static String m92(count) =>
      "${Intl.plural(count, one: '${count} группа', few: '${count} группы', many: '${count} групп', other: '${count} группы')}";

  static String m93(name, groups) =>
      "«${name}» входит в группы: ${groups}. Удалить её и убрать из них?";

  static String m94(profile) => "Группа · ${profile}";

  static String m95(field) => "Скрыть ${field}";

  static String m96(section) =>
      "Этот тип не подходит: список используется в настройках ${section} профиля";

  static String m97(number) =>
      "Нельзя переименовать: правило ${number} ссылается на список так, что поправить его можно только в YAML";

  static String m98(scenario) =>
      "Нельзя переименовать: сценарий ${scenario} ссылается на список так, что поправить его можно только в YAML";

  static String m99(profile) => "${profile} · Правила";

  static String m100(number) =>
      "Нельзя удалить: список используется в правиле ${number}";

  static String m101(scenario) =>
      "Нельзя удалить: список используется в сценарии ${scenario}";

  static String m102(name) => "в профиле нет ничего с именем «${name}»";

  static String m103(mode) => "режим ${mode}";

  static String m104(name) => "Ещё: ${name}";

  static String m105(profile) => "в ${profile}";

  static String m106(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m107(profile) => "Узел · ${profile}";

  static String m108(count) =>
      "${Intl.plural(count, one: 'Добавлен ${count} узел', few: 'Добавлено ${count} узла', many: 'Добавлено ${count} узлов', other: 'Добавлено ${count} узла')}";

  static String m109(mode) =>
      "Свои правила, которые переживут обновление · ${mode}";

  static String m110(path) => "путь ${path}";

  static String m111(mask) => "Ключ и short-id: ${mask}";

  static String m112(name) => "Убрать ${name} из группы";

  static String m113(count) =>
      "${Intl.plural(count, one: 'Удалено ${count} правило', few: 'Удалено ${count} правила', many: 'Удалено ${count} правил', other: 'Удалено ${count} правила')}";

  static String m114(field) => "Показать ${field}";

  static String m115(ago) => "Обновлён ${ago}";

  static String m116(number) => "Правило ${number}";

  static String m117(dest) => "Правила → ${dest}";

  static String m118(name, dest) => "Сценарий ${name} → ${dest}";

  static String m119(text, count) => "${text} и ещё ${count}";

  static String m120(profile) => "${profile} · правка";

  static String m121(line) =>
      "В строке ${line} после тега нет значения — допишите его в кавычках";

  static String m122(line) =>
      "Значение в строке ${line} начинается с «!» — возьмите его в кавычки";

  static String m123(line, column) =>
      "Ошибка YAML: строка ${line}, столбец ${column}";

  static String m124(size) => "Файл слишком большой (больше ${size})";

  static String m125(upstream) =>
      "На основе ${upstream} (GPL-3.0), развивается независимо с 2026 · Без гарантий";

  static String m126(names) =>
      "Базы ${names} нет на устройстве, и скачать её не удалось. Подключитесь к интернету или импортируйте её из файла: Настройки → Гео-базы";

  static String m127(message) =>
      "Не удалось прочитать гео-базу (${message}). Обновите базы: Настройки → Гео-базы";

  static String m128(name) => "Открыть группу ${name}";

  static String m129(name) => "Сервер ${name} не ответил.";

  static String m130(version) => "Сейчас ядро ${version} (скачанное).";

  static String m131(next) => "Это активный профиль. Активным станет ${next}.";

  static String m132(name) => "Удалить ${name}?";

  static String m133(name) =>
      "Туннель поднялся, но ${name} не ответил. Профиль сохранён, повторить можно и позже.";

  static String m134(name) =>
      "Прокси-порт работает, но ${name} не ответил. Профиль сохранён, повторить можно и позже.";

  static String m135(name) =>
      "Ядро достучалось до ${name}, но трафик телефона не проходит через туннель.";

  static String m136(name) => "Первое подключение к ${name}";

  static String m137(name) => "Группа ${name}";

  static String m138(count) =>
      "${Intl.plural(count, one: '${count} группа', few: '${count} группы', many: '${count} групп', other: '${count} группы')}";

  static String m139(name) => "Wi‑Fi ${name}";

  static String m140(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m141(port) => "Порт ${port} занят другой программой";

  static String m142(port) => "Порт ${port} работает";

  static String m143(name) => "Действия с ${name}";

  static String m144(reason, kept) =>
      "Ядро не приняло профиль: ${reason} · остался ${kept}";

  static String m145(used, total) => "${used} из ${total}";

  static String m146(date) => "до ${date}";

  static String m147(time) => "Туннель включён · ${time}";

  static String m148(reason) => "Не обновился: ${reason}";

  static String m149(when) => "обновлён ${when}";

  static String m150(when) => "Обновлён ${when}";

  static String m151(count) =>
      "${Intl.plural(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часа назад')}";

  static String m152(ip) =>
      "При проверке ${ip} будет отправлен по HTTPS в каждый из сервисов ниже, чтобы узнать его владельца, риск и тип сети.";

  static String m153(version) => "Выбранное ${version} не загрузилось";

  static String m154(version) => "Выбранное ${version} не подключилось";

  static String m155(reason) => "Ссылка не импортирована: ${reason}";

  static String m156(count) =>
      "${Intl.plural(count, one: '${count} минуту назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минуты назад')}";

  static String m157(count) =>
      "${Intl.plural(count, one: '${count} месяц назад', few: '${count} месяца назад', many: '${count} месяцев назад', other: '${count} месяца назад')}";

  static String m158(label) => "${label} пока отсутствуют";

  static String m159(name) => "сейчас идёт через ${name}";

  static String m160(name) => "Закреплён ${name}";

  static String m161(count) => "и ещё ${count}";

  static String m162(list, error) =>
      "Список «${list}» не скачался (${error}): пока его нет, правило работает по встроенной базе";

  static String m163(list) =>
      "В каталоге нет списка «${list}»: правило работает по встроенной базе";

  static String m164(code) => "Сервер ответил HTTP ${code}";

  static String m165(reasons) => "Некоторые серверы пропущены:\n${reasons}";

  static String m166(name) => "Цвет: ${name}";

  static String m167(version) => "Версия ${version}";

  static String m168(mode, count) => "${mode} · ${count} изменено";

  static String m169(host) => "WebDAV: ${host}";

  static String m170(version) => "${version} · работает";

  static String m171(count) =>
      "${Intl.plural(count, one: 'Все ${count} ключ', few: 'Все ${count} ключа', many: 'Все ${count} ключей', other: 'Все ${count} ключа')}";

  static String m172(count, total) => "DNS · отмечено ${count} из ${total}";

  static String m173(count, total) => "${count} из ${total}";

  static String m174(mode) =>
      "Режим «${mode}» ядро не поддерживает — работает fakeIp. Выберите режим.";

  static String m175(mode) => "Свой · ${mode}";

  static String m176(name) => "Импортировать ${name} из файла";

  static String m177(names) =>
      "В этом файле GeoSite нет категорий, которые использует профиль: ${names}";

  static String m178(name, reason) =>
      "Импортированная база ${name} не заработала (${reason}); возвращена прежняя";

  static String m179(name) => "Это не база ${name}";

  static String m180(name) => "${name}: база импортирована";

  static String m181(source) =>
      "Источник: ${source}. Нажмите на базу, чтобы сменить адрес.";

  static String m182(names) =>
      "«Через VPN» некуда вести в профилях без групп: ${names}. Для правила всех профилей выберите «Мимо VPN» или «Блок».";

  static String m183(count) =>
      "${Intl.plural(count, one: '${count} адрес', few: '${count} адреса', many: '${count} адресов', other: '${count} адреса')}";

  static String m184(address) =>
      "Другие устройства смогут подключаться к ${address}";

  static String m185(level) => "${level}, но не больше, чем выбрано сверху";

  static String m186(level) => "Ядро: ${level}";

  static String m187(mtu) => "Своё · ${mtu}";

  static String m188(min, max) => "От ${min} до ${max}";

  static String m189(condition) => "не ${condition}";

  static String m190(network) => "Сейчас: ${network}";

  static String m191(action) => "Ничего не совпало: ${action}";

  static String m192(number, action) => "Правило ${number}: ${action}";

  static String m193(name) => "Профиль ${name}";

  static String m194(number) => "Изменить правило ${number}";

  static String m195(number) => "Правило ${number}";

  static String m196(state) => "Вкл · сейчас: ${state}";

  static String m197(network) => "Эта сеть: ${network}";

  static String m198(number) =>
      "Та же точность, что у правила ${number}: оно выше и проверяется раньше";

  static String m199(number) =>
      "Та же точность, что у правила ${number}: это правило выше и проверяется раньше";

  static String m200(ssid) => "Wi-Fi ${ssid}";

  static String m201(port) =>
      "Flint сам задаёт пароль, чтобы другие приложения не пользовались портом без спроса. Введите эти данные в приложении, которое настраиваете на 127.0.0.1:${port}.";

  static String m202(count) => "Выбрано: ${count}";

  static String m203(time) => "Обновлён ${time}";

  static String m204(count) =>
      "${Intl.plural(count, one: '${count} правило', few: '${count} правила', many: '${count} правил', other: '${count} правила')}";

  static String m205(count) =>
      "${Intl.plural(count, one: 'Удалить ${count} правило?', few: 'Удалить ${count} правила?', many: 'Удалить ${count} правил?', other: 'Удалить ${count} правила?')}";

  static String m206(count) =>
      "${Intl.plural(count, one: 'Удалено ${count} правило', few: 'Удалено ${count} правила', many: 'Удалено ${count} правил', other: 'Удалено ${count} правила')}";

  static String m207(name) => "Удалить скрипт «${name}»?";

  static String m208(names) =>
      "В конфиге нет групп или узлов, на которые ссылаются правила: ${names}";

  static String m209(error) =>
      "Новая версия скрипта не прошла проверку — оставили прежнюю: ${error}";

  static String m210(count) =>
      "${Intl.plural(count, one: '${count} скрипт', few: '${count} скрипта', many: '${count} скриптов', other: '${count} скрипта')}";

  static String m211(profile) =>
      "В YAML ${profile} распознавание не задано — работает настройка Flint";

  static String m212(profile) =>
      "В YAML ${profile} задано своё распознавание — работает оно";

  static String m213(count) => "исключений: ${count}";

  static String m214(profile) =>
      "Распознавание выключено: в YAML ${profile} его тоже нет";

  static String m215(profile) =>
      "В YAML ${profile} задано своё распознавание — Flint заменяет его";

  static String m216(ports) => "Порты ${ports}";

  static String m217(protocol) => "${protocol}: изменить порты";

  static String m218(protocol) => "Порты ${protocol}";

  static String m219(profile) =>
      "В YAML ${profile} распознавание выключено — Flint его не включает";

  static String m220(percent) => "Сейчас ${percent} %";

  static String m221(app) => "Из ${app} на этом телефоне";

  static String m222(stack, mtu) => "Стек ${stack} · MTU ${mtu}";

  static String m223(value) => "Свой: ${value}";

  static String m224(verge, cfw) =>
      "При обновлении подписок и провайдеров. Verge — ${verge}, CFW — ${cfw}.";

  static String m225(time) => "Последняя копия: ${time}";

  static String m226(port) =>
      "Через Flint идут лишь приложения, настроенные на 127.0.0.1:${port}. Остальной трафик идёт напрямую.";

  static String m227(port) =>
      "Весь трафик телефона идёт через Flint. В режиме «Только порт» через Flint идут лишь приложения, настроенные на 127.0.0.1:${port}.";

  static String m228(size) => "${size}/с";

  static String m229(mode) => "Режим маршрута: ${mode}";

  static String m230(count) =>
      "${Intl.plural(count, one: '${count} узел', few: '${count} узла', many: '${count} узлов', other: '${count} узла')}";

  static String m231(name) => "Закрепить ${name}";

  static String m232(pin) => "закреплён ${pin}";

  static String m233(pin, now) => "закреплён ${pin} · идёт через ${now}";

  static String m234(name) => "${name} обновлён";

  static String m235(name) => "${name} загружен из файла";

  static String m236(count, n) =>
      "${Intl.plural(count, one: '${n} узел', few: '${n} узла', many: '${n} узлов', other: '${n} узла')}";

  static String m237(used, total, left) =>
      "${used} из ${total} · осталось ${left}";

  static String m238(count, n) =>
      "${Intl.plural(count, one: '${n} запись', few: '${n} записи', many: '${n} записей', other: '${n} записи')}";

  static String m239(ago) => "обновлён ${ago}";

  static String m240(held, total) =>
      "Ядро приняло ${held} из ${total} правил, поэтому файл не загружен и вернули прежний";

  static String m241(count) =>
      "${Intl.plural(count, one: 'в ${count} группе', few: 'в ${count} группах', many: 'в ${count} группах', other: 'в ${count} группах')}";

  static String m242(order) => "Сортировка: ${order}";

  static String m243(name) => "Открепить ${name}";

  static String m244(count) =>
      "${Intl.plural(count, one: 'остался ${count} день', few: 'осталось ${count} дня', many: 'осталось ${count} дней', other: 'осталось ${count} дня')}";

  static String m245(count) =>
      "${Intl.plural(count, one: 'остался ${count} час', few: 'осталось ${count} часа', many: 'осталось ${count} часов', other: 'осталось ${count} часа')}";

  static String m246(app) =>
      "Заменить все данные здесь данными из ${app}? Разрешения Android выдаются каждому приложению отдельно, их спросят заново.";

  static String m247(app) => "Перенести из ${app}";

  static String m248(error) => "Туннель не запустился: ${error}";

  static String m249(version) => "Доступен Flint ${version}";

  static String m250(need, have) =>
      "Этой версии нужен Android ${need}, а на устройстве Android ${have}. Flint продолжит работать на текущей версии.";

  static String m251(version) => "Обновить до ${version}";

  static String m252(count) =>
      "${Intl.plural(count, one: '${count} год назад', few: '${count} года назад', many: '${count} лет назад', other: '${count} года назад')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
    "actionApply": MessageLookupByLibrary.simpleMessage("Применить"),
    "actionBack": MessageLookupByLibrary.simpleMessage("Назад"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("Отмена"),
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
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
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
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "Чтобы переключение работало в фоне, разрешите доступ к местоположению всегда.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Резервное копирование"),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "Копия сделана более новой версией приложения: сначала обновите это",
    ),
    "backupUnsupported": MessageLookupByLibrary.simpleMessage(
      "Эта копия из FlClash или другого приложения: Flint её не восстанавливает",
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
    "codeFindCase": MessageLookupByLibrary.simpleMessage("Учитывать регистр"),
    "codeFindNext": MessageLookupByLibrary.simpleMessage(
      "Следующее совпадение",
    ),
    "codeFindPrevious": MessageLookupByLibrary.simpleMessage(
      "Предыдущее совпадение",
    ),
    "codeFindRegex": MessageLookupByLibrary.simpleMessage(
      "Регулярное выражение",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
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
    "copy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Копировать ссылку"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Копирование успешно"),
    "core": MessageLookupByLibrary.simpleMessage("Ядро"),
    "coreServiceDisconnected": MessageLookupByLibrary.simpleMessage(
      "Процесс ядра остановился",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Основной статус"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Тест на сбои"),
    "create": MessageLookupByLibrary.simpleMessage("Создать"),
    "cut": MessageLookupByLibrary.simpleMessage("Вырезать"),
    "dark": MessageLookupByLibrary.simpleMessage("Темный"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Панель управления"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Сервер имен по умолчанию",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android-клиент на основе mihomo. Открытый исходный код, без рекламы и телеметрии.",
    ),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("таймаут"),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика активирован.",
    ),
    "diagActiveCount": m3,
    "diagAddRuleHint": m4,
    "diagAddRuleHintOverride": m5,
    "diagAddRuleHintUntilUpdate": m6,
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
      "Система засчитывает туннелированный трафик приложению-источнику, а Flint отпускает wakelock через 20 с после того, как гаснет экран. Цифры здесь — из счётчиков самой системы.",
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
    "diagCoreOwnConnection": MessageLookupByLibrary.simpleMessage(
      "Это соединение самого ядра (DNS, списки, подписки): правило для его адреса только отрежет ядро.",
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
    "diagDnsNoAddress": m7,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("отвечает"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m8,
    "diagDurationMinutes": m9,
    "diagDurationSeconds": m10,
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
    "diagHistoryCount": m11,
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
    "diagLogLevel": m12,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("Записей пока нет"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("Включить"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "Включите, чтобы видеть, что делает ядро. Уровень подробности и запись в файл — в Логировании.",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage(
      "Запись логов выключена",
    ),
    "diagMemoryAndIp": m13,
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
    "diagRuleAdded": m14,
    "diagRuleAddedUntilUpdate": m15,
    "diagRuleFailed": m16,
    "diagRuleFor": m17,
    "diagRuleMaybe": m18,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "Правило не попало в конфиг ядра: скрипт переопределения профиля его убирает.",
    ),
    "diagRuleShadowed": m19,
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
    "diagSortTooltip": m20,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("По трафику"),
    "diagStartedOn": m21,
    "diagStartedToday": m22,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("Этот адрес"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("К новым записям"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "diagUndoFailed": m23,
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
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS-перехват"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage(
      "Какие ключи перекрывать",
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
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("выше приложений"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("Добавить условие"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("Что сравнивать"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage(
      "Название или пакет приложения",
    ),
    "edAAppRouted": m24,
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
    "edAAppsRerouted": m25,
    "edAAppsSummary": m26,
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
    "edADeleteScenarioText": m27,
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
    "edAEveryMinutes": m28,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("Раз в неделю"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage("Всё остальное"),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage(
      "Дальше по общим правилам",
    ),
    "edAFile": MessageLookupByLibrary.simpleMessage("Файл"),
    "edAFileChanged": m29,
    "edAFix": MessageLookupByLibrary.simpleMessage("Исправить"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage(
      "гео-база не знает категорию или страну из правил",
    ),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("Понятно"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("Группы"),
    "edAGroupsCount": m30,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("Только этот домен"),
    "edAHelpKeyword": m31,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("С поддоменами"),
    "edAHelpSuffixKnown": m32,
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
    "edAListUsedIn": m33,
    "edAListsCount": m34,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "Список — набор доменов или IP по ссылке. В правило его добавляют через «По списку».",
    ),
    "edALoadFailed": m35,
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
    "edAModeSwitched": m36,
    "edAMore": MessageLookupByLibrary.simpleMessage("Дополнительно"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("Точнее"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage(
      "Порт, сеть, способ сравнения",
    ),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Переопределение, YAML, экспорт",
    ),
    "edANamesMore": m37,
    "edANamesTwo": m38,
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
    "edANodesCount": m39,
    "edANotFound": MessageLookupByLibrary.simpleMessage(
      "Этого профиля больше нет",
    ),
    "edANotUpdated": m40,
    "edANotUpdatedLast": m41,
    "edANotUsed": MessageLookupByLibrary.simpleMessage("не используется"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage(
      "Ничего не найдено",
    ),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("Все условия"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("Ни одно"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("Любое условие"),
    "edAOpenYaml": MessageLookupByLibrary.simpleMessage("Открыть YAML"),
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
    "edAScenarioAnchors": MessageLookupByLibrary.simpleMessage(
      "Сценарии этого профиля используют якоря YAML — измените их в редакторе YAML",
    ),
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
    "edASectionAnchors": m52,
    "edASectionNotWritten": m53,
    "edASegLists": MessageLookupByLibrary.simpleMessage("Списки"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("Сценарии"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage(
      "Показывать системные",
    ),
    "edASpareMatch": m54,
    "edASpareMatchHint": m55,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("Адрес"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("По списку"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("Подписка"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Ссылка подписки",
    ),
    "edASubscriptionsCount": m56,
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
    "edATypeIp6": MessageLookupByLibrary.simpleMessage("Диапазон IPv6"),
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
    "edAUpdateFailed": m57,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("Обновить сейчас"),
    "edAUpdatedAgo": m58,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("Это не ссылка"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "При обновлении узлы, группы, правила, сценарии и списки из подписки заменятся вместе с вашими правками, маршруты приложений останутся. Правила, которые должны это пережить, добавляйте в Дополнительно → Переопределение.",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage(
      "Подписка заменит часть правок",
    ),
    "edAUsedBy": m59,
    "edAUsedByTitle": m60,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage(
      "Не похоже на адрес, IP, страну или приложение",
    ),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage(
      "Адрес, IP, страна или приложение",
    ),
    "edAValueNotType": m61,
    "edAWhat": MessageLookupByLibrary.simpleMessage("Что"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(
      " · понято по вводу, можно сменить",
    ),
    "edAWhere": MessageLookupByLibrary.simpleMessage("Куда"),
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
    "edBBadFilter": m62,
    "edBBadListKind": m63,
    "edBBadNode": m64,
    "edBBadRule": m65,
    "edBBlockedCascade": m66,
    "edBBlockedGroupChain": m67,
    "edBBlockedGroupFallback": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: на группу ссылается «Всё остальное»",
    ),
    "edBBlockedGroupRule": m68,
    "edBBlockedGroupScenario": m69,
    "edBBlockedLast": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: профиль останется без узлов или групп",
    ),
    "edBBlockedSection": m70,
    "edBBlockedServerChain": m71,
    "edBBlockedServerFallback": m72,
    "edBBlockedServerRule": m73,
    "edBBlockedServerScenario": m74,
    "edBBlockedVpnRules": m75,
    "edBCheckDefault": MessageLookupByLibrary.simpleMessage(
      "Проверка по умолчанию",
    ),
    "edBCheckEvery": m76,
    "edBCommaList": MessageLookupByLibrary.simpleMessage(
      "Значения через запятую",
    ),
    "edBCompiledSubtitle": m77,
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
    "edBCoreRefused": m78,
    "edBCreateGroup": MessageLookupByLibrary.simpleMessage("Создать группу"),
    "edBCycle": m79,
    "edBDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "edBDeleteActiveProfileText": m80,
    "edBDeleteConfirm": m81,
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
    "edBDeleteProfileTitle": m82,
    "edBDeleteSelected": m83,
    "edBDeleted": m84,
    "edBDestScenario": m85,
    "edBDuplicate": MessageLookupByLibrary.simpleMessage("Дублировать"),
    "edBDuplicateNode": m86,
    "edBDuplicated": m87,
    "edBEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "edBEntryCount": m88,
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
    "edBExportSubtitle": m89,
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
    "edBForThisProfile": m90,
    "edBFromSubscription": m91,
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
    "edBGroupCount": m92,
    "edBGroupInGroups": m93,
    "edBGroupMember": MessageLookupByLibrary.simpleMessage("группа"),
    "edBGroupMenu": MessageLookupByLibrary.simpleMessage(
      "Ещё: дублировать, удалить",
    ),
    "edBGroupSubtitle": m94,
    "edBGroupYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "Группа · YAML",
    ),
    "edBGroupsEmpty": MessageLookupByLibrary.simpleMessage("Групп пока нет"),
    "edBGroupsEmptyText": MessageLookupByLibrary.simpleMessage(
      "Группа выбирает узел для правил: сама или по вашему выбору",
    ),
    "edBGroupsTitle": MessageLookupByLibrary.simpleMessage("Группы"),
    "edBHideField": m95,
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
    "edBListKindBlocked": m96,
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
    "edBListRenameBlockedRule": m97,
    "edBListRenameBlockedScenario": m98,
    "edBListSource": MessageLookupByLibrary.simpleMessage("Откуда"),
    "edBListSubtitle": m99,
    "edBListTitle": MessageLookupByLibrary.simpleMessage("Список"),
    "edBListUsedByRule": m100,
    "edBListUsedByScenario": m101,
    "edBMissingReference": m102,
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
    "edBModeValue": m103,
    "edBMoreFor": m104,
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
    "edBNodeAddCrumb": m105,
    "edBNodeChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "Узел изменился, пока был открыт (обновилась подписка?). Откройте его заново",
    ),
    "edBNodeCount": m106,
    "edBNodeSubtitle": m107,
    "edBNodeYamlSubtitle": MessageLookupByLibrary.simpleMessage("Узел · YAML"),
    "edBNodesAdded": m108,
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
    "edBOverrideSubtitle": m109,
    "edBOwnRules": MessageLookupByLibrary.simpleMessage("Свои правила"),
    "edBPathValue": m110,
    "edBProfileChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "Профиль изменился, пока шло сохранение. Откройте его заново и повторите правку",
    ),
    "edBRealitySubtitle": m111,
    "edBRedoStep": MessageLookupByLibrary.simpleMessage("Повторить"),
    "edBRefreshList": MessageLookupByLibrary.simpleMessage("Обновить список"),
    "edBRemoveFromGroup": m112,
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
    "edBRulesDeleted": m113,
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
    "edBShowField": m114,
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
    "edBUpdatedAgo": m115,
    "edBUsed": MessageLookupByLibrary.simpleMessage("Используется"),
    "edBUsedInRule": m116,
    "edBUsedInRules": m117,
    "edBUsedInScenario": m118,
    "edBUsedMore": m119,
    "edBYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "edBYamlEditing": m120,
    "edBYamlEmptyTag": m121,
    "edBYamlLocalTag": m122,
    "edBYamlMenu": MessageLookupByLibrary.simpleMessage(
      "Ещё: копировать, экспорт",
    ),
    "edBYamlNotMap": MessageLookupByLibrary.simpleMessage("Нужен YAML-словарь"),
    "edBYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "Просмотр и правка профиля целиком",
    ),
    "edBYamlSyntax": m123,
    "edBYamlUnreadable": MessageLookupByLibrary.simpleMessage(
      "YAML не читается — возьмите значения, начинающиеся с «!», в кавычки",
    ),
    "edBYamlUpdateWarning": MessageLookupByLibrary.simpleMessage(
      "Обновление по ссылке перезапишет правки. Постоянные — в ",
    ),
    "edBYamlUpdateWarningLink": MessageLookupByLibrary.simpleMessage(
      "Переопределении",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "en": MessageLookupByLibrary.simpleMessage("Английский"),
    "engine": MessageLookupByLibrary.simpleMessage("Движок"),
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивные"),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Точная передача"),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileTooLarge": m124,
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
    "forkOf": m125,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Фруктовый микс"),
    "geoRefusedMissing": m126,
    "geoRefusedUnreadable": m127,
    "geoSeedFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось скопировать гео-базы на устройство. Освободите место и запустите снова",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Режим низкого потребления памяти для геоданных",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Глобальный"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "groupNow": MessageLookupByLibrary.simpleMessage("сейчас"),
    "groupOpen": m128,
    "homeActive": MessageLookupByLibrary.simpleMessage("Активный"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("Добавить"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("Добавить по ссылке"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("добавляем профиль…"),
    "homeAllServers": MessageLookupByLibrary.simpleMessage("Все серверы"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "homeAnsweredAround": MessageLookupByLibrary.simpleMessage(
      "Ответ пришёл мимо VPN",
    ),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage(
      "Профиль не применился вовремя",
    ),
    "homeApplying": MessageLookupByLibrary.simpleMessage("применяем…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("Применяем…"),
    "homeCancelCheck": MessageLookupByLibrary.simpleMessage("Отменить"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage(
      "Отменить подключение",
    ),
    "homeChangePort": MessageLookupByLibrary.simpleMessage("Сменить порт"),
    "homeCheckByRules": MessageLookupByLibrary.simpleMessage(
      "Проверку закрывают правила профиля",
    ),
    "homeCheckFailedText": m129,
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
    "homeCoreDownloaded": m130,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Ядро не запустилось",
    ),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("Ядро"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage(
      "Вернуть встроенное",
    ),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "homeDeleteActiveText": m131,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "Это последний профиль: VPN выключится.",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "Профиль и его файл удалятся без возможности вернуть.",
    ),
    "homeDeleteTitle": m132,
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
    "homeErrAroundText": MessageLookupByLibrary.simpleMessage(
      "Страница загрузилась, но не через VPN: проверьте маршруты туннеля.",
    ),
    "homeErrCheckText": m133,
    "homeErrCheckTextPort": m134,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage(
      "Сервер не отвечает",
    ),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage(
      "Ссылка не распознана",
    ),
    "homeErrNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "Подписка не загрузилась",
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
    "homeErrTunnelText": m135,
    "homeExport": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "homeExported": MessageLookupByLibrary.simpleMessage("Профиль сохранён"),
    "homeFile": MessageLookupByLibrary.simpleMessage("Файл"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage(
      "YAML-профиль с телефона",
    ),
    "homeFirstConnect": m136,
    "homeGroupSection": m137,
    "homeGroups": m138,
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
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage(
      "Напрямую, туннель остаётся",
    ),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage(
      "Через выбранный узел",
    ),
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
    "homeNetworkWifi": m139,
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
    "homeNodes": m140,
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
    "homePortTaken": m141,
    "homePortTakenText": MessageLookupByLibrary.simpleMessage(
      "Выберите другой порт в режиме работы или закройте программу, которая его держит.",
    ),
    "homePortWorks": m142,
    "homeProfileActions": m143,
    "homeProfileRefused": m144,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QR-код"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("Сканировать камерой"),
    "homeQuota": m145,
    "homeQuotaUntil": m146,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("Восстанавливаем…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage(
      "Туннель упал, поднимаем его снова",
    ),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage(
      "Вернуть автоматику",
    ),
    "homeRetry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("Маршрут"),
    "homeRouteUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Маршрут не подтверждён",
    ),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage(
      "Выключен правилом по сети: ",
    ),
    "homeServer": MessageLookupByLibrary.simpleMessage("Сервер"),
    "homeStepAround": MessageLookupByLibrary.simpleMessage("мимо VPN"),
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
    "homeStepLinkNetwork": MessageLookupByLibrary.simpleMessage(
      "не загрузилась",
    ),
    "homeStepLinkTitle": MessageLookupByLibrary.simpleMessage("Ссылка"),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("нет ответа"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("нет серверов"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("не применён"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("не выдано"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("не нужно"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage(
      "Разрешение Android",
    ),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("только порт"),
    "homeStepProfileTitle": MessageLookupByLibrary.simpleMessage("Профиль"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("выполняется"),
    "homeStepSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "Подписка",
    ),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "homeStepTunnelBroken": MessageLookupByLibrary.simpleMessage(
      "не пропускает трафик",
    ),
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
    "homeTunnelBroken": MessageLookupByLibrary.simpleMessage(
      "Туннель не пропускает трафик",
    ),
    "homeTunnelOnFor": m147,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("Обновить"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("Обновить все"),
    "homeUpdateFailed": m148,
    "homeUpdatedAgo": m149,
    "homeUpdatedAgoTitle": m150,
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
    "hoursAgo": m151,
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "Включить учётные данные WebDAV в резервную копию",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage(
      "Долгосрочное действие",
    ),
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
    "ipQualityIntro": m152,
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
    "justNow": MessageLookupByLibrary.simpleMessage("только что"),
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
    "libDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "libInUse": MessageLookupByLibrary.simpleMessage("Используется"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage(
      "Несовместимо (устаревшее ядро)",
    ),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("Установлено"),
    "libLoadError": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить релизы",
    ),
    "libLoadFailed": m153,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Требуется обновление приложения",
    ),
    "libNotAttached": m154,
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
    "linkRefused": m155,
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
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест журналов"),
    "messageTest": MessageLookupByLibrary.simpleMessage(
      "Тестирование сообщения",
    ),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("Это сообщение."),
    "min": MessageLookupByLibrary.simpleMessage("Мин"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Сворачивать вместо выхода",
    ),
    "minutesAgo": m156,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "monthsAgo": m157,
    "more": MessageLookupByLibrary.simpleMessage("Ещё"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("Имя"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Сервер имен"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика сервера имен",
    ),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети, проверьте соединение и попробуйте ещё раз",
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
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Нейтральные"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "noProxy": MessageLookupByLibrary.simpleMessage("Нет доступных прокси"),
    "noResolve": MessageLookupByLibrary.simpleMessage("Не разрешать IP"),
    "none": MessageLookupByLibrary.simpleMessage("Нет"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Текущая группа прокси не может быть выбрана.",
    ),
    "nullTip": m158,
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "override": MessageLookupByLibrary.simpleMessage("Переопределить"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Переопределить DNS"),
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
    "pinNowVia": m159,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Вернуть авто"),
    "pinnedNode": m160,
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("Подключить"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Отключить"),
    "preferH3": MessageLookupByLibrary.simpleMessage("Предпочитать H3"),
    "preview": MessageLookupByLibrary.simpleMessage("Предпросмотр"),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "QR-код прочитан, но это не подписка, ссылка или конфиг",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage(
      "На картинке не найден QR-код",
    ),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("Импортировано"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage(
      "В том, что вы вставили, серверы не найдены",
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
    "redo": MessageLookupByLibrary.simpleMessage("Повторить"),
    "refresh": MessageLookupByLibrary.simpleMessage("Обновить"),
    "refusedMore": m161,
    "releases": MessageLookupByLibrary.simpleMessage("Релизы"),
    "remote": MessageLookupByLibrary.simpleMessage("Удаленный"),
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Сбросить к значениям по умолчанию?",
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
      "Держится при включённом экране и 20 с после, отпускается в Doze",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage("Окно замера"),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "Время от батареи, которое покрывает отчёт",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Соблюдение правил"),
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
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить: ещё используется. Сначала уберите ссылку.",
    ),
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
    "routingImportFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать ссылку",
    ),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Сменить режим?",
    ),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "Некоторые узлы неподдерживаемого типа пропущены",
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
    "ru": MessageLookupByLibrary.simpleMessage("Русский"),
    "rule": MessageLookupByLibrary.simpleMessage("Правило"),
    "ruleListFailed": m162,
    "ruleListMissing": m163,
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Сохранить изменения?",
    ),
    "scanFromGallery": MessageLookupByLibrary.simpleMessage("Из галереи"),
    "scanNoCamera": MessageLookupByLibrary.simpleMessage(
      "Нет доступа к камере",
    ),
    "scanTorch": MessageLookupByLibrary.simpleMessage("Фонарик"),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "serverHttpError": m164,
    "serversRefused": m165,
    "setAbout": MessageLookupByLibrary.simpleMessage("О программе"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "Автопроверка обновлений и режим разработчика вернутся к значениям по умолчанию.",
    ),
    "setAccentColor": m166,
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
    "setAppVersion": m167,
    "setAppearance": MessageLookupByLibrary.simpleMessage("Оформление"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "Тема, акцент, фон, размер текста и язык вернутся к значениям по умолчанию.",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("Приложения"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("Кроме"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("Выбранные"),
    "setAppsSummary": m168,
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
    "setBackupBound": m169,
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
    "setColorBlack": MessageLookupByLibrary.simpleMessage("чёрный"),
    "setColorBlue": MessageLookupByLibrary.simpleMessage("синий"),
    "setColorBrown": MessageLookupByLibrary.simpleMessage("коричневый"),
    "setColorCoral": MessageLookupByLibrary.simpleMessage("коралловый"),
    "setColorGreen": MessageLookupByLibrary.simpleMessage("зелёный"),
    "setColorGrey": MessageLookupByLibrary.simpleMessage("серый"),
    "setColorLightBlue": MessageLookupByLibrary.simpleMessage("голубой"),
    "setColorOrange": MessageLookupByLibrary.simpleMessage("оранжевый"),
    "setColorPink": MessageLookupByLibrary.simpleMessage("розовый"),
    "setColorPurple": MessageLookupByLibrary.simpleMessage("фиолетовый"),
    "setColorRed": MessageLookupByLibrary.simpleMessage("красный"),
    "setColorTeal": MessageLookupByLibrary.simpleMessage("бирюзовый"),
    "setColorWhite": MessageLookupByLibrary.simpleMessage("белый"),
    "setColorYellow": MessageLookupByLibrary.simpleMessage("жёлтый"),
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
    "setCoreRunningSummary": m170,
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
    "setDnsKeysAll": m171,
    "setDnsKeysCounter": m172,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint заменяет в DNS профиля только отмеченные ключи, остальное берёт из профиля. Изменённая настройка отмечается сама.",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("Ничего"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint перестанет перекрывать ключи DNS профиля.",
    ),
    "setDnsKeysSome": m173,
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
    "setDnsModeUnsupported": m174,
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
    "setDnsOwn": m175,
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
    "setGeoImport": m176,
    "setGeoImportLacks": m177,
    "setGeoImportRefused": m178,
    "setGeoImportWrong": m179,
    "setGeoImported": m180,
    "setGeoLoader": MessageLookupByLibrary.simpleMessage(
      "Лёгкая загрузка гео-баз",
    ),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Меньше памяти, загрузка медленнее",
    ),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage(
      "Нет на устройстве, скачается, когда понадобится правилу",
    ),
    "setGeoSource": m181,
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
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage(
      "Обновить используемые",
    ),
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
    "setGlobalVpnNoGroups": m182,
    "setHide": MessageLookupByLibrary.simpleMessage("Скрыть"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Прятать из недавних",
    ),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Flint не виден в списке недавних приложений, пока работает в фоне",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("Свои адреса (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("Добавить адрес"),
    "setHostsCount": m183,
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
    "setLanDesc": m184,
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
    "setLogSinksDesc": m185,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("Важное"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage(
      "ещё и предупреждения",
    ),
    "setLogging": MessageLookupByLibrary.simpleMessage("Логирование"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "Уровни логов и места записи вернутся к значениям по умолчанию.",
    ),
    "setLoggingSummary": m186,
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
    "setMtuCustomValue": m187,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("Изменить своё MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "Меньше — надёжнее в мобильных сетях и туннелях, больше — быстрее дома.",
    ),
    "setMtuRange": m188,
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
    "setNetNot": m189,
    "setNetNow": m190,
    "setNetNowDefault": m191,
    "setNetNowRule": m192,
    "setNetOr": MessageLookupByLibrary.simpleMessage("ИЛИ"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "Точная сеть важнее общего правила; при равной точности — порядок сверху вниз.",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы одно условие.",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "Правило ничего не меняет: выберите действие VPN или профиль.",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "setNetProfileIs": m193,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("Не переключать"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("Вернуть автоматику"),
    "setNetRuleEdit": m194,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Правило не распознано",
    ),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("сработало"),
    "setNetRuleN": m195,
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
    "setNetRulesOnSummary": m196,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "Правила останутся. Общий выключатель и «Если ничего не совпало» вернутся к значениям по умолчанию.",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage(
      "VPN не трогают",
    ),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN выключен"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN включён"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("Имя сети (SSID)"),
    "setNetThisNetwork": m197,
    "setNetTieAfter": m198,
    "setNetTieBefore": m199,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("Выключить"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("Включить"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN не трогать"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN выкл"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN вкл"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m200,
    "setOff": MessageLookupByLibrary.simpleMessage("Выкл"),
    "setOn": MessageLookupByLibrary.simpleMessage("Вкл"),
    "setOnDemandLists": MessageLookupByLibrary.simpleMessage(
      "Списки по требованию",
    ),
    "setOnDemandListsDesc": MessageLookupByLibrary.simpleMessage(
      "Выключено: правила читают геобазы. Включено: перед каждым вашим простым правилом GEOSITE и GEOIP встаёт небольшой список, скачанный через группу выхода профиля; правило по базе остаётся за ним на случай, если список пуст. Правила профиля и условия внутри AND, OR, NOT и SUB-RULE не меняются",
    ),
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
    "setPasswordText": m201,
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
    "setPicked": m202,
    "setPirateIcon": MessageLookupByLibrary.simpleMessage("Пиратская иконка"),
    "setPirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "Капитан Флинт на рабочем столе",
    ),
    "setPortZeroHint": MessageLookupByLibrary.simpleMessage(
      "0 — порт выключен.",
    ),
    "setProfileAdd": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "setProfileNone": MessageLookupByLibrary.simpleMessage("Профиль не выбран"),
    "setProfileUpdated": m203,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("Чёрный фон"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "Для OLED-экранов",
    ),
    "setRemove": MessageLookupByLibrary.simpleMessage("Убрать"),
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
    "setRulesCount": m204,
    "setRulesDeleteConfirm": m205,
    "setRulesDeleted": m206,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("Нет правил"),
    "setScriptDeleteConfirm": m207,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage(
      "По ссылке ничего не пришло",
    ),
    "setScriptMissingTargets": m208,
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
    "setScriptRefused": m209,
    "setScriptSync": MessageLookupByLibrary.simpleMessage("Обновить по ссылке"),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage(
      "Скрипт не изменился",
    ),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("Скрипт обновлён"),
    "setScripts": MessageLookupByLibrary.simpleMessage("Скрипты"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("Добавить скрипт"),
    "setScriptsCount": m210,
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
    "setSnifferFromFlint": m211,
    "setSnifferFromProfile": m212,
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
    "setSnifferMoreSkips": m213,
    "setSnifferNone": m214,
    "setSnifferOverProfile": m215,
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
    "setSnifferPorts": m216,
    "setSnifferPortsEdit": m217,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "Нужны порты от 1 до 65535 или диапазоны вида 8080-8880",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage(
      "Порты и диапазоны",
    ),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "Через запятую, например 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m218,
    "setSnifferProfileOff": m219,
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
    "setStackMips": MessageLookupByLibrary.simpleMessage(
      "mips — собственный лёгкий стек mihomo, его выбор по умолчанию: TCP и UDP на чистом Go, новее остальных.",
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
    "setTextScaleValue": m220,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("Светлая"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("Как в системе"),
    "setTile": MessageLookupByLibrary.simpleMessage("Плитка в шторке"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage(
      "Шторка снова будет сворачиваться после нажатия на плитку.",
    ),
    "setTitle": MessageLookupByLibrary.simpleMessage("Настройки"),
    "setTransfer": MessageLookupByLibrary.simpleMessage(
      "Перенести из другой сборки Flint",
    ),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("Перенести"),
    "setTransferDesc": m221,
    "setTunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6, перехват DNS, обход VPN, стек, MTU и маршрутизация вернутся к значениям по умолчанию.",
    ),
    "setTunnelSummary": m222,
    "setUaCustomHint": m223,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage("Свой User-Agent"),
    "setUaEdit": MessageLookupByLibrary.simpleMessage(
      "Изменить свой User-Agent",
    ),
    "setUaHint": m224,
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
    "setWebdavLastBackup": m225,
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
    "setWorkModePortHint": m226,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("Только порт"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "Режим, порты, доступ из LAN и системный прокси вернутся к значениям по умолчанию.",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage(
      "VPN — весь телефон",
    ),
    "setWorkModeVpnHint": m227,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "size": MessageLookupByLibrary.simpleMessage("Размер"),
    "sizeUnitB": MessageLookupByLibrary.simpleMessage("Б"),
    "sizeUnitGb": MessageLookupByLibrary.simpleMessage("ГБ"),
    "sizeUnitKb": MessageLookupByLibrary.simpleMessage("КБ"),
    "sizeUnitMb": MessageLookupByLibrary.simpleMessage("МБ"),
    "sizeUnitTb": MessageLookupByLibrary.simpleMessage("ТБ"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks-порт"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Исходный IP"),
    "speedPerSecond": m228,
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
    "srvHiddenGroupsText": MessageLookupByLibrary.simpleMessage(
      "Профиль скрывает свои группы. Его правила всё равно ведут трафик через их серверы.",
    ),
    "srvHiddenGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "Нет видимых групп",
    ),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage(
      "Нажмите на задержку, чтобы проверить один узел.",
    ),
    "srvModeChip": m229,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("Без прокси"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage("Всё через прокси"),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("По правилам"),
    "srvNoServersText": MessageLookupByLibrary.simpleMessage(
      "Добавьте узлы в редакторе профиля или выберите другой профиль.",
    ),
    "srvNoServersTitle": MessageLookupByLibrary.simpleMessage(
      "В профиле нет серверов",
    ),
    "srvNodeCount": m230,
    "srvPinNode": m231,
    "srvPinnedLine": m232,
    "srvPinnedVia": m233,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage(
      "Провайдер уже обновляется",
    ),
    "srvProviderDone": m234,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("Из файла"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "встроенный, обновлять нечего",
    ),
    "srvProviderLoaded": m235,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "локальный файл, обновлять нечего",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило загрузку, файл не загружен",
    ),
    "srvProviderNodeCount": m236,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "Профиль сменился, файл не загружен",
    ),
    "srvProviderQuota": m237,
    "srvProviderRuleCount": m238,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("Обновить"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило обновление",
    ),
    "srvProviderUpdated": m239,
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
    "srvProvidersNothing": MessageLookupByLibrary.simpleMessage(
      "Обновлять нечего: эти провайдеры встроенные или из локальных файлов",
    ),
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
    "srvRuleFilePartial": m240,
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
    "srvSearchInGroups": m241,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage(
      "Показать выбранный узел",
    ),
    "srvSort": m242,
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
    "srvUnpinNode": m243,
    "standard": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN…"),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "stop": MessageLookupByLibrary.simpleMessage("Стоп"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN…"),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "subDaysLeft": m244,
    "subExpired": MessageLookupByLibrary.simpleMessage("Истекла"),
    "subHoursLeft": m245,
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "subscriptionUnreachable": MessageLookupByLibrary.simpleMessage(
      "Сервер подписки недоступен",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизация"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "tab": MessageLookupByLibrary.simpleMessage("Вкладка"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Главная"),
    "tabServers": MessageLookupByLibrary.simpleMessage("Серверы"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP параллелизм"),
    "testUrl": MessageLookupByLibrary.simpleMessage("Тест URL"),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштабирование текста"),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Режим темы"),
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Тональный акцент"),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "traffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "transferConfirm": m246,
    "transferFrom": m247,
    "transferSuccess": MessageLookupByLibrary.simpleMessage(
      "Данные перенесены",
    ),
    "tunnelStartFailed": m248,
    "undo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Неизвестная сетевая ошибка",
    ),
    "unnamed": MessageLookupByLibrary.simpleMessage("Без имени"),
    "upToDate": MessageLookupByLibrary.simpleMessage(
      "Установлена последняя версия",
    ),
    "updateAvailable": m249,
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
    "updateNeedsNewerAndroid": m250,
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
    "updateToVersion": m251,
    "updates": MessageLookupByLibrary.simpleMessage("Обновления"),
    "upload": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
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
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "Переподключение для применения изменения. Активные соединения ненадолго прервутся.",
    ),
    "vpnRestoringTunnel": MessageLookupByLibrary.simpleMessage(
      "Восстанавливаем туннель…",
    ),
    "yearsAgo": m252,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Упрощенный китайский"),
  };
}
