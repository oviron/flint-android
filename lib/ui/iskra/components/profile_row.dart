import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';

/// The profile row of Home (`.profile-row`): «Mobile.yaml · обновлён …» with
/// a caret; opens the profiles sheet. [error] turns the detail red.
class ProfileRow extends StatelessWidget {
  final String name;
  final String? detail;
  final bool error;
  final VoidCallback? onTap;

  const ProfileRow({
    super.key,
    required this.name,
    this.detail,
    this.error = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final detailStyle = IskraType.bodyS.copyWith(
      color: error ? t.danger : t.text2,
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: [name, ?detail].join(' · '),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: IskraSize.row),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                spacing: 10,
                children: [
                  IskraIcon(IskraIcons.layers, size: 20, color: t.text2),
                  // A detail that does not fit beside the name goes under it.
                  Expanded(
                    child: ExcludeSemantics(
                      child: _BesideOrBelow(
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IskraType.body
                                .weight(FontWeight.w600)
                                .copyWith(color: t.text),
                          ),
                          if (detail != null) ...[
                            Text(' · ', style: detailStyle),
                            Text(
                              detail!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: detailStyle,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: t.line),
                    ),
                    child: IskraIcon(
                      IskraIcons.chevronDown,
                      size: 18,
                      color: t.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A name, a separator and a detail on one line, or the detail under the name
/// and no separator when the line is too short. The name may be alone.
class _BesideOrBelow extends MultiChildRenderObjectWidget {
  const _BesideOrBelow({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBesideOrBelow();
}

class _PartData extends ContainerBoxParentData<RenderBox> {
  bool shown = true;
}

class _RenderBesideOrBelow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PartData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PartData) child.parentData = _PartData();
  }

  // The size, and where each part goes; null for one that is not shown.
  (Size, List<Offset?>) _arrange(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final sizes = [
      for (final part in getChildrenAsList()) layoutChild(part, loose),
    ];
    final width = sizes.fold(0.0, (sum, size) => sum + size.width);
    if (width <= constraints.maxWidth || sizes.length < 3) {
      final height = sizes.fold(0.0, (max, s) => math.max(max, s.height));
      var x = 0.0;
      final offsets = <Offset?>[];
      for (final size in sizes) {
        offsets.add(Offset(x, (height - size.height) / 2));
        x += size.width;
      }
      return (constraints.constrain(Size(width, height)), offsets);
    }
    final [name, _, detail] = sizes;
    return (
      constraints.constrain(
        Size(math.max(name.width, detail.width), name.height + detail.height),
      ),
      [Offset.zero, null, Offset(0, name.height)],
    );
  }

  @override
  void performLayout() {
    final (arranged, offsets) = _arrange(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = arranged;
    for (final (i, part) in getChildrenAsList().indexed) {
      (part.parentData! as _PartData)
        ..shown = offsets[i] != null
        ..offset = offsets[i] ?? Offset.zero;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).$1;

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (max, part) => math.max(max, part.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (sum, part) => sum + part.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final part in getChildrenAsList()) {
      final data = part.parentData! as _PartData;
      if (data.shown) context.paintChild(part, offset + data.offset);
    }
  }
}
