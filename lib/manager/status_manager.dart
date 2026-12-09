import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:animations/animations.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StatusManager extends StatefulWidget {
  final Widget child;

  const StatusManager({super.key, required this.child});

  @override
  State<StatusManager> createState() => StatusManagerState();
}

class StatusManagerState extends State<StatusManager> {
  final _messagesNotifier = ValueNotifier<List<CommonMessage>>([]);
  final _bufferMessages = Queue<CommonMessage>();
  final _activeTimers = <String, Timer>{};
  bool _isDisplayingMessage = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _messagesNotifier.dispose();
    for (final timer in _activeTimers.values) {
      timer.cancel();
    }
    _activeTimers.clear();
    _bufferMessages.clear();
    super.dispose();
  }

  void message(String text, {MessageActionState? actionState}) {
    final commonMessage = CommonMessage(
      id: utils.uuidV4,
      text: text,
      actionState: actionState,
    );
    _bufferMessages.add(commonMessage);
    commonPrint.log('message: $text');
    _processQueue();
  }

  void _cancelMessage(String id) {
    _bufferMessages.removeWhere((msg) => msg.id == id);
    if (_activeTimers.containsKey(id)) {
      _removeMessage(id);
    }
  }

  void _processQueue() {
    if (_isDisplayingMessage || _bufferMessages.isEmpty) {
      return;
    }
    _isDisplayingMessage = true;
    final message = _bufferMessages.removeFirst();
    _messagesNotifier.value = List.from(_messagesNotifier.value)..add(message);
    final timer = Timer(message.duration, () {
      _removeMessage(message.id);
    });
    _activeTimers[message.id] = timer;
  }

  void _removeMessage(String id) {
    _activeTimers.remove(id)?.cancel();
    final currentMessages = List<CommonMessage>.from(_messagesNotifier.value);
    currentMessages.removeWhere((msg) => msg.id == id);
    _messagesNotifier.value = currentMessages;
    _isDisplayingMessage = false;
    _processQueue();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Consumer(
          builder: (_, ref, child) {
            final top = ref.watch(overlayTopOffsetProvider);
            return Container(
              margin: EdgeInsets.only(
                top: top + MediaQuery.of(context).viewPadding.top + 8,
              ),
              child: child,
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: AnimatedSize(
                  duration: animateDuration,
                  child: ValueListenableBuilder(
                    valueListenable: _messagesNotifier,
                    builder: (_, messages, _) {
                      final t = context.iskra;
                      return PageTransitionSwitcher(
                        transitionBuilder: (child, primary, secondary) =>
                            FadeThroughTransition(
                              animation: primary,
                              secondaryAnimation: secondary,
                              fillColor: Colors.transparent,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: child,
                              ),
                            ),
                        child: messages.isEmpty
                            ? const SizedBox()
                            : LayoutBuilder(
                                key: Key(messages.last.id),
                                builder: (_, constraints) {
                                  final message = messages.last;
                                  final action = message.actionState;
                                  return Dismissible(
                                    key: ValueKey(message.id),
                                    onDismissed: (_) =>
                                        _cancelMessage(message.id),
                                    // Above the navigator nothing sets the
                                    // text style: without a Material the
                                    // text takes the app's error style.
                                    child: Material(
                                      type: MaterialType.transparency,
                                      child: Container(
                                        width: min(constraints.maxWidth, 500),
                                        constraints: const BoxConstraints(
                                          minHeight: 56,
                                        ),
                                        padding: EdgeInsets.fromLTRB(
                                          16,
                                          4,
                                          action == null ? 16 : 4,
                                          4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: t.raised,
                                          borderRadius: IskraRadius.all(
                                            IskraRadius.m,
                                          ),
                                          border: Border.all(
                                            color: t.lineStrong,
                                          ),
                                          boxShadow: t.e2,
                                        ),
                                        child: Row(
                                          spacing: 8,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                message.text,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: IskraType.bodyS
                                                    .weight(FontWeight.w500)
                                                    .copyWith(color: t.text),
                                              ),
                                            ),
                                            if (action != null)
                                              IskraButton.text(
                                                label: action.actionText,
                                                accent: true,
                                                onPressed: () {
                                                  _cancelMessage(message.id);
                                                  action.action();
                                                },
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
