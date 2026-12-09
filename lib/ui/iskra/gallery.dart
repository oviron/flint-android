import 'package:material_ui/material_ui.dart';

import 'iskra.dart';

/// Every Iskra component on one page, for the people building screens and
/// reviewing them. Debug builds only: opened from the developer screen.
class IskraGalleryPage extends StatefulWidget {
  static const route = '/iskra-gallery';

  const IskraGalleryPage({super.key});

  @override
  State<IskraGalleryPage> createState() => _IskraGalleryPageState();
}

enum _Look { dark, pureBlack, light }

class _IskraGalleryPageState extends State<IskraGalleryPage> {
  var _look = _Look.dark;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).extension<IskraTokens>()?.accent;
    final theme = buildIskraTheme(
      brightness: _look == _Look.light ? Brightness.light : Brightness.dark,
      accent: accent,
      pureBlack: _look == _Look.pureBlack,
    );
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => IskraScaffold(
          appBar: IskraAppBar(
            title: 'Iskra gallery',
            subtitle: _look.name,
            actions: [
              IskraResetMenuButton(
                onReset: () => setState(() => _look = _Look.dark),
              ),
              IskraIconButton(
                icon: IskraIcons.palette,
                tooltip: 'Switch look',
                onPressed: () => setState(() {
                  _look = _Look.values[(_look.index + 1) % _Look.values.length];
                }),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              IskraSpace.pageX,
              0,
              IskraSpace.pageX,
              IskraSpace.s10,
            ),
            children: const [
              _Tokens(),
              _Type(),
              _Icons(),
              _Surfaces(),
              _Buttons(),
              _Home(),
              _Rows(),
              _Selection(),
              _Inputs(),
              _Overlays(),
              _Servers(),
              _Feedback(),
              _Data(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section(this.title, this.children);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: IskraSpace.s3),
          children[i],
        ],
      ],
    );
  }
}

class _Tokens extends StatelessWidget {
  const _Tokens();

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final roles = {
      'bg': t.bg,
      'surface': t.surface,
      'raised': t.raised,
      'overlay': t.overlay,
      'line': t.line,
      'lineStrong': t.lineStrong,
      'control': t.control,
      'text': t.text,
      'text2': t.text2,
      'text3': t.text3,
      'accent': t.accent,
      'onAccent': t.onAccent,
      'accentText': t.accentText,
      'ok': t.ok,
      'warn': t.warn,
      'danger': t.danger,
      'info': t.info,
      'warm': t.warm,
    };
    return _Section('Colour', [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in roles.entries)
            Container(
              width: 104,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: e.value,
                borderRadius: IskraRadius.all(IskraRadius.s),
                border: Border.all(color: t.line),
              ),
              child: Text(
                '${e.key}\n${iskraContrast(e.value, t.surface).toStringAsFixed(1)}:1',
                style: IskraType.caption.copyWith(color: iskraInkOn(e.value)),
              ),
            ),
        ],
      ),
      Row(
        spacing: 12,
        children: [
          for (final ms in const [80, 450, 1200])
            Text(
              '$ms ms',
              style: IskraType.latency.copyWith(
                color: IskraLatencyScale.color(t, ms),
              ),
            ),
        ],
      ),
      Container(
        height: 48,
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: IskraRadius.all(IskraRadius.l),
          boxShadow: t.e2,
        ),
        alignment: Alignment.center,
        child: Text('e2', style: IskraType.caption.copyWith(color: t.text2)),
      ),
    ]);
  }
}

class _Type extends StatelessWidget {
  const _Type();

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final styles = {
      'display 34': IskraType.display,
      'title-l 26': IskraType.titleL,
      'title 20': IskraType.title,
      'title-s 16': IskraType.titleS,
      'body-l 16': IskraType.bodyL,
      'body 15': IskraType.body,
      'body-s 14': IskraType.bodyS,
      'caption 13': IskraType.caption,
      'mono 14': IskraType.mono,
      'mono-s 13': IskraType.monoS,
    };
    return _Section('Type', [
      for (final e in styles.entries)
        Text('${e.key} Подключено', style: e.value.copyWith(color: t.text)),
      Text(
        IskraType.upper('label 12'),
        style: IskraType.label.copyWith(color: t.text2),
      ),
    ]);
  }
}

class _Icons extends StatelessWidget {
  const _Icons();

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return _Section('Icons', [
      Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (final icon in IskraIcons.values)
            Tooltip(
              message: icon.name,
              child: SizedBox.square(
                dimension: 44,
                child: Center(child: IskraIcon(icon, color: t.text)),
              ),
            ),
        ],
      ),
    ]);
  }
}

class _Surfaces extends StatelessWidget {
  const _Surfaces();

  @override
  Widget build(BuildContext context) {
    return const _Section('Surfaces', [
      IskraCard(padding: EdgeInsets.all(IskraSpace.card), child: Text('Card')),
      IskraCard(
        style: IskraCardStyle.warm,
        padding: EdgeInsets.all(IskraSpace.card),
        child: Text('Warm card'),
      ),
      IskraCard(
        style: IskraCardStyle.dashed,
        padding: EdgeInsets.all(IskraSpace.card),
        child: Text('Dashed card'),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          IskraBadge('Вручную', outlined: true),
          IskraBadge('сейчас', tone: IskraTone.ok),
          IskraBadge('2', tone: IskraTone.accent),
          IskraBadge('VPN выкл', tone: IskraTone.warn),
          IskraBadge('Ошибка', tone: IskraTone.danger, icon: IskraIcons.error),
          IskraBadge('📌', tone: IskraTone.accent, outlined: true),
        ],
      ),
      Row(
        spacing: 12,
        children: [
          IskraDot(),
          IskraDot(tone: IskraTone.accent, large: true, pulse: true),
          IskraDot(tone: IskraTone.warn),
          IskraDot(off: true),
          IskraSpinner(),
          IskraSpinner(small: true),
          IskraIconPlate(icon: IskraIcons.shield),
          IskraIconPlate(icon: IskraIcons.layers, accent: true),
          IskraIconPlate(glyph: 'C'),
        ],
      ),
      IskraSteps(count: 3, current: 1),
    ]);
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Buttons', [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          IskraButton.primary(label: 'Сохранить', onPressed: noop),
          IskraButton.secondary(
            label: 'Проверить',
            icon: IskraIcons.refresh,
            onPressed: noop,
          ),
          IskraButton.text(label: 'Отмена', onPressed: noop),
          IskraButton.text(
            label: 'Вернуть авто',
            accent: true,
            onPressed: noop,
          ),
          IskraButton.danger(label: 'Удалить', onPressed: noop),
          IskraButton.danger(
            label: 'Перезапустить',
            soft: true,
            onPressed: noop,
          ),
          IskraButton(
            label: 'Добавить',
            icon: IskraIcons.plus,
            variant: IskraButtonVariant.dashed,
            onPressed: noop,
          ),
          const IskraButton.primary(label: 'Disabled', onPressed: null),
          IskraButton.primary(label: 'Busy', busy: true, onPressed: noop),
        ],
      ),
      IskraButton.primary(
        label: 'Подключить',
        large: true,
        expand: true,
        onPressed: noop,
      ),
      Wrap(
        spacing: 4,
        children: [
          for (final v in IskraIconButtonVariant.values)
            IskraIconButton(
              icon: IskraIcons.pin,
              tooltip: v.name,
              variant: v,
              onPressed: noop,
            ),
          IskraIconButton(
            icon: IskraIcons.pin,
            tooltip: 'selected',
            selected: true,
            onPressed: noop,
          ),
        ],
      ),
      Align(
        alignment: Alignment.centerRight,
        child: IskraFab(
          label: 'Проверить задержку · VPN',
          icon: IskraIcons.bolt,
          onPressed: noop,
          onMenu: noop,
          menuTooltip: 'Все группы',
        ),
      ),
      SizedBox(
        height: 96,
        child: IskraDock(
          children: [
            IskraButton.secondary(label: 'Отмена', onPressed: noop),
            IskraButton.primary(label: 'Сохранить', onPressed: noop),
          ],
        ),
      ),
    ]);
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  var _state = PowerState.off;

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Home', [
      PowerButton(
        state: _state,
        onPressed: () => setState(() {
          _state = PowerState.values[(_state.index + 1) % 3];
        }),
      ),
      StatusBlock(
        word: switch (_state) {
          PowerState.on => 'Подключено',
          PowerState.connecting => 'Подключаемся…',
          _ => 'Отключено',
        },
        dot: _state == PowerState.on
            ? IskraTone.ok
            : _state == PowerState.connecting
            ? IskraTone.accent
            : null,
        dotPulse: _state == PowerState.connecting,
        timer: _state == PowerState.on ? '00:00:14' : null,
        hint: _state == PowerState.on
            ? 'Проверено через VPN · 142 мс'
            : 'Нажмите, чтобы подключиться',
        hintIcon: _state == PowerState.on ? IskraIcons.shieldCheck : null,
        footer: _state == PowerState.on
            ? StatusTraffic(
                flag: '🇳🇱',
                primary: '203.0.113.7',
                secondary: '↓ 12 KB ↑ 3 KB',
                onTap: noop,
              )
            : null,
      ),
      ReasonLine(
        icon: IskraIcons.wifi,
        text: 'Выключен правилом по сети: ',
        strong: 'Wi-Fi Example',
        onTap: noop,
      ),
      ReasonLine(
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
        title: 'Разрешить работу в фоне',
        text: 'Иначе Android может остановить VPN',
        onTap: noop,
      ),
      EventCard(
        kind: EventKind.warning,
        title: 'Интернет через VPN не работает',
        text: 'Сервер example-node не ответил за 5 секунд.',
        actions: [
          EventAction(
            label: 'Повторить',
            icon: IskraIcons.refresh,
            onPressed: noop,
          ),
          EventAction(
            label: 'Диагностика',
            variant: IskraButtonVariant.text,
            onPressed: noop,
          ),
        ],
      ),
      EventCard(
        kind: EventKind.error,
        title: 'Ядро не запустилось',
        text: 'example.yaml: неизвестный ключ.',
        actions: [
          EventAction(
            label: 'Перезапустить',
            variant: IskraButtonVariant.dangerSoft,
            onPressed: noop,
          ),
        ],
      ),
      const EventCard(
        kind: EventKind.info,
        title: 'Доступно обновление',
        text: 'Версия 0.0.0',
      ),
      ServerCard(
        name: 'example-node',
        flag: '🇳🇱',
        route: const ['VPN', 'auto', 'example'],
        latency: const IskraLatency.ms(142),
        onTap: noop,
      ),
      ProfileRow(
        name: 'Example.yaml',
        detail: 'обновлён 10 дн. назад',
        onTap: noop,
      ),
      ProfileRow(
        name: 'Broken.yaml',
        detail: 'Не обновилась: HTTP 403',
        error: true,
        onTap: noop,
      ),
    ]);
  }
}

class _Rows extends StatefulWidget {
  const _Rows();

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  var _switch = true;
  var _radio = 0;
  bool? _check = true;

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Rows', [
      IskraCardList(
        children: [
          IskraRow(
            icon: IskraIcons.layers,
            iconStyle: IskraRowIcon.accent,
            title: 'Example.yaml',
            subtitle: 'Обновлён 10 дн. назад',
            trailing: const IskraTrailing.chevron(),
            onTap: noop,
          ),
          IskraRow(
            icon: IskraIcons.shield,
            title: 'Режим работы',
            trailing: const IskraTrailing.value('VPN'),
            onTap: noop,
          ),
          IskraRow(
            icon: IskraIcons.power,
            title: 'Подключаться при открытии',
            trailing: IskraTrailing.switcher(
              value: _switch,
              onChanged: (v) => setState(() => _switch = v),
            ),
          ),
          for (var i = 0; i < 2; i++)
            IskraRow(
              title: 'Вариант ${i + 1}',
              selected: _radio == i,
              trailing: IskraTrailing.radio(_radio == i),
              onTap: () => setState(() => _radio = i),
            ),
          IskraRow(
            title: 'Выбрать все',
            trailing: IskraTrailing.checkbox(_check),
            onTap: () => setState(() {
              _check = switch (_check) {
                true => null,
                null => false,
                false => true,
              };
            }),
          ),
          IskraRow(
            title: 'example.com',
            subtitle: 'Домен',
            dragHandle: true,
            trailing: IskraTrailing.widget(
              RoutePill(kind: RouteKind.direct, onTap: noop),
            ),
          ),
          const IskraRow(
            icon: IskraIcons.lock,
            title: 'Disabled',
            subtitle: 'Недоступно',
            enabled: false,
          ),
          IskraRow(
            icon: IskraIcons.trash,
            title: 'Сбросить все данные',
            danger: true,
            onTap: noop,
          ),
        ],
      ),
      SectionHeader(
        'Правила',
        aside: IskraButton.text(
          label: 'Добавить',
          icon: IskraIcons.plus,
          accent: true,
          onPressed: noop,
        ),
      ),
      for (var i = 0; i < 2; i++)
        IskraOption(
          icon: i == 0 ? IskraIcons.shield : IskraIcons.server,
          title: i == 0 ? 'VPN' : 'Только прокси-порт',
          subtitle: i == 0 ? 'Весь телефон' : 'Порт 7890',
          selected: _radio == i,
          onTap: () => setState(() => _radio = i),
        ),
    ]);
  }
}

class _Selection extends StatefulWidget {
  const _Selection();

  @override
  State<_Selection> createState() => _SelectionState();
}

class _SelectionState extends State<_Selection> {
  var _mode = 'rule';
  final _filters = <String>{'Адрес'};
  var _choice = 'Мимо VPN';
  final _values = ['Example HOME', 'Mobile'];

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Selection', [
      IskraSegmented<String>(
        value: _mode,
        onChanged: (v) => setState(() => _mode = v),
        hint: 'Трафик идёт по правилам профиля.',
        segments: const [
          IskraSegment(value: 'rule', label: 'По правилам'),
          IskraSegment(value: 'global', label: 'Всё через прокси'),
          IskraSegment(value: 'direct', label: 'Без прокси'),
        ],
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final f in const ['Адрес', 'IP', 'По списку'])
            IskraChip.filter(
              label: f,
              icon: f == 'Адрес' ? IskraIcons.globe : null,
              selected: _filters.contains(f),
              onTap: () => setState(() {
                _filters.contains(f) ? _filters.remove(f) : _filters.add(f);
              }),
            ),
          IskraChip.filter(
            label: 'Группы',
            selected: false,
            caret: true,
            onTap: noop,
          ),
        ],
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final c in const ['Через VPN', 'Мимо VPN', 'Блокировать'])
            IskraChip.choice(
              label: c,
              selected: _choice == c,
              onTap: () => setState(() => _choice = c),
            ),
        ],
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final v in _values)
            IskraChip.removable(
              label: v,
              icon: IskraIcons.wifi,
              onRemove: () => setState(() => _values.remove(v)),
            ),
          IskraChip.add(
            label: 'условие',
            onTap: () => setState(() => _values.add('Сеть ${_values.length}')),
          ),
        ],
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          RoutePill(kind: RouteKind.vpn, onTap: noop),
          const RoutePill(kind: RouteKind.direct),
          const RoutePill(kind: RouteKind.block),
          RoutePill(
            kind: RouteKind.scenario,
            label: 'browser-route',
            onTap: noop,
          ),
        ],
      ),
    ]);
  }
}

class _Inputs extends StatefulWidget {
  const _Inputs();

  @override
  State<_Inputs> createState() => _InputsState();
}

class _InputsState extends State<_Inputs> {
  final _address = TextEditingController(text: 'example.com');
  var _hidden = true;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Inputs', [
      IskraTextField(
        label: 'Адрес, IP, страна или приложение',
        controller: _address,
        helper: 'С поддоменами',
        typeChip: 'Домен',
        onTypeChipTap: noop,
      ),
      const IskraTextField(
        label: 'Порт',
        hint: '7890',
        error: 'Порт занят другим приложением',
        keyboardType: TextInputType.number,
      ),
      IskraTextField(
        label: 'Пароль',
        mono: true,
        obscure: _hidden,
        trailing: IskraIconButton(
          icon: _hidden ? IskraIcons.eye : IskraIcons.eyeOff,
          tooltip: 'Показать',
          variant: IskraIconButtonVariant.muted,
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      const IskraTextField(label: 'Disabled', hint: '—', enabled: false),
      const IskraSearchField(hint: 'Адрес или приложение'),
    ]);
  }
}

class _Overlays extends StatelessWidget {
  const _Overlays();

  @override
  Widget build(BuildContext context) {
    return _Section('Overlays', [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          IskraButton.secondary(
            label: 'Sheet',
            onPressed: () => showIskraSheet<void>(
              context: context,
              title: 'Новое правило',
              builder: (ctx) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  const IskraTextField(label: 'Адрес'),
                  IskraRow(
                    title: 'Точнее',
                    subtitle: 'Порт, сеть, способ сравнения',
                    trailing: const IskraTrailing.chevron(),
                    onTap: () => IskraSheet.of(ctx).push(
                      IskraSheetPage(
                        title: 'Точнее',
                        crumb: 'Новое правило',
                        builder: (_) => const IskraTextField(label: 'Порт'),
                      ),
                    ),
                  ),
                  IskraButton.primary(
                    label: 'Сохранить',
                    expand: true,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
          ),
          IskraButton.secondary(
            label: 'Dialog',
            onPressed: () => showIskraDialog(
              context: context,
              icon: IskraIcons.refresh,
              title: 'Перезапустить ядро?',
              text: 'Соединения оборвутся, Flint подключится снова.',
              confirmLabel: 'Перезапустить',
            ),
          ),
          IskraButton.secondary(
            label: 'Danger dialog',
            onPressed: () => showIskraDialog(
              context: context,
              icon: IskraIcons.trash,
              title: 'Удалить профиль?',
              text: 'Активным станет другой профиль.',
              confirmLabel: 'Удалить',
              danger: true,
            ),
          ),
          IskraButton.secondary(
            label: 'Done sheet',
            onPressed: () => showIskraSheet<void>(
              context: context,
              title: 'Режим маршрута',
              dismiss: IskraSheetDismiss.done,
              builder: (_) => const Text('Applies as you go.'),
            ),
          ),
          IskraButton.secondary(
            label: 'Save changes?',
            onPressed: () async {
              final choice = await showSaveChangesDialog(context);
              if (context.mounted && choice != null) {
                showIskraToast(context, choice.name);
              }
            },
          ),
          IskraButton.secondary(
            label: 'Toast',
            onPressed: () => showIskraToast(context, 'Скопировано'),
          ),
          IskraButton.secondary(
            label: 'Undo',
            onPressed: () => showUndoSnackBar(
              context,
              message: 'Правило удалено',
              onUndo: () => showIskraToast(context, 'Возвращено'),
            ),
          ),
          IskraMenuButton<String>(
            onSelected: (v) => showIskraToast(context, v),
            items: const [
              IskraMenuItem(
                value: 'edit',
                label: 'Изменить',
                icon: IskraIcons.edit,
              ),
              IskraMenuItem(
                value: 'update',
                label: 'Обновить',
                icon: IskraIcons.refresh,
                selected: true,
              ),
              IskraMenuItem(
                value: 'yaml',
                label: 'YAML',
                subtitle: 'Просмотр и правка',
                icon: IskraIcons.code,
              ),
              IskraMenuItem.separator(),
              IskraMenuItem(
                value: 'delete',
                label: 'Удалить',
                icon: IskraIcons.trash,
                danger: true,
              ),
            ],
          ),
        ],
      ),
    ]);
  }
}

class _Servers extends StatefulWidget {
  const _Servers();

  @override
  State<_Servers> createState() => _ServersState();
}

class _ServersState extends State<_Servers> {
  var _open = 0;
  var _selected = 'auto';
  var _pinned = 'ru';

  @override
  Widget build(BuildContext context) {
    void noop() {}
    void toggle(int i) => setState(() => _open = _open == i ? -1 : i);
    return _Section('Servers', [
      RouteStrip(
        links: [
          RouteStripLink('VPN', onTap: () => setState(() => _open = 0)),
          RouteStripLink('auto', onTap: () => setState(() => _open = 1)),
          const RouteStripLink('example'),
          const RouteStripLink('example-node'),
        ],
      ),
      IskraCardList(
        children: [
          AccordionGroup(
            name: 'VPN',
            typeLabel: 'Вручную',
            choice: _selected,
            now: 'example-node',
            expanded: _open == 0,
            onToggle: () => toggle(0),
            children: [
              for (final name in const ['auto', 'udp'])
                MemberRow(
                  name: name,
                  note: '→ example → example-node',
                  radio: true,
                  selected: _selected == name,
                  onTap: () => setState(() => _selected = name),
                  onLatencyTap: noop,
                  onOpen: noop,
                ),
            ],
          ),
          AccordionGroup(
            name: 'auto',
            typeLabel: 'Авто',
            choice: _pinned.isEmpty ? 'example' : _pinned,
            latency: const IskraLatency.ms(142),
            onLatencyTap: noop,
            expanded: _open == 1,
            onToggle: () => toggle(1),
            plate: _pinned.isEmpty
                ? null
                : PinnedPlate(
                    node: _pinned,
                    now: 'example → example-node',
                    onUnpin: () => setState(() => _pinned = ''),
                  ),
            children: [
              for (final (name, lat) in const [
                ('example', IskraLatency.ms(142)),
                ('ru', IskraLatency.ms(480)),
                ('slow', IskraLatency.ms(1300)),
                ('fresh', IskraLatency.untested()),
                ('probing', IskraLatency.measuring()),
                ('dead', IskraLatency.timeout()),
              ])
                MemberRow(
                  name: name,
                  flag: '🇳🇱',
                  badge: name == 'example'
                      ? const IskraBadge('сейчас', tone: IskraTone.ok)
                      : null,
                  latency: lat,
                  pinned: _pinned == name,
                  onLatencyTap: noop,
                  onPin: () => setState(() {
                    _pinned = _pinned == name ? '' : name;
                  }),
                ),
            ],
          ),
          AccordionGroup(
            name: 'Google',
            typeLabel: 'Резерв',
            summary: '3 узла',
            expanded: _open == 2,
            onToggle: () => toggle(2),
          ),
        ],
      ),
    ]);
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback();

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Feedback', [
      ApplyBar(onApply: noop, onDiscard: noop, subtitle: '3 правила'),
      EmptyState(
        icon: IskraIcons.history,
        title: 'Активных соединений нет',
        text: 'VPN выключен. Закрытые соединения хранятся в Истории.',
        actions: [
          IskraButton.secondary(
            label: 'Открыть историю',
            icon: IskraIcons.history,
            onPressed: noop,
          ),
        ],
      ),
      const Row(
        spacing: 14,
        children: [
          Skeleton(shape: SkeletonShape.plate),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Skeleton(shape: SkeletonShape.title, width: 160),
                Skeleton(width: 220),
              ],
            ),
          ),
        ],
      ),
      const Skeleton(shape: SkeletonShape.box, height: 64),
    ]);
  }
}

class _Data extends StatelessWidget {
  const _Data();

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return _Section('Data', [
      const StatTiles(
        tiles: [
          StatTile(
            value: '142',
            unit: 'MB',
            label: 'Память',
            icon: IskraIcons.chip,
          ),
          StatTile(
            value: '3',
            label: 'Соединения',
            icon: IskraIcons.activity,
            accent: true,
          ),
          StatTile(value: '12', unit: 'KB', label: 'Загрузка'),
        ],
      ),
      const KeyValueList(
        items: [
          KeyValue('Правило', '—'),
          KeyValue('Адрес', '198.51.100.4:853', mono: true),
          KeyValue.widget('Куда идёт', RoutePill(kind: RouteKind.direct)),
        ],
      ),
      const CodeBlock(
        'mixed-port: 7890\n'
        'allow-lan: false\n'
        '# a comment\n'
        'mode: "rule"\n'
        'proxies:\n'
        '  - name: example',
        yaml: true,
        copyButton: true,
      ),
      CheckListCard(
        title: 'Проверка',
        subtitle: 'только что',
        action: IskraButton.secondary(
          label: 'Проверить',
          icon: IskraIcons.refresh,
          onPressed: noop,
        ),
        items: [
          const CheckItem(
            title: 'Интернет через VPN',
            value: '142 мс',
            state: CheckState.ok,
          ),
          const CheckItem(
            title: 'DNS',
            value: 'нет ответа',
            state: CheckState.fail,
          ),
          const CheckItem(title: 'Внешний IP', state: CheckState.pending),
          CheckItem(
            title: 'Качество IP',
            value: 'открыть',
            state: CheckState.warn,
            onTap: noop,
          ),
        ],
      ),
    ]);
  }
}
