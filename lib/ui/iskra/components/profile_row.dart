import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'layout.dart';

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
    final title = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: IskraType.body.weight(FontWeight.w600).copyWith(color: t.text),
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
                      child: detail == null
                          ? title
                          : IskraBesideOrBelow(
                              wholeMain: true,
                              endAtEdge: false,
                              main: title,
                              separator: Text(' · ', style: detailStyle),
                              end: Text(
                                detail!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: detailStyle,
                              ),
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
