import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../models/note_view.dart";

/// What is in a note, in a few lines: the open points of its checklist, else the start of its text.
class NotePreview extends StatelessWidget {
  const NotePreview({required this.view, this.color, super.key});

  final NoteView view;
  final Color? color;

  /// At most this many open points.
  static const _points = 3;

  /// At most this many lines of text.
  static const _lines = 3;

  @override
  Widget build(BuildContext context) {
    final t = context.t.notes;
    final style = context.typo.secondary.copyWith(color: color ?? context.appColors.inkMuted);
    final open = view.items.where((item) => !item.done).toList();
    if (view.items.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in open.take(_points))
            Text("• ${item.text}", style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (open.length > _points) Text(t.more(n: open.length - _points), style: style),
          Text(
            t.progress(done: view.items.length - open.length, total: view.items.length),
            style: style,
          ),
        ],
      );
    }
    final body = view.note.body;
    if (body == null) return const SizedBox.shrink();
    return Text(body, style: style, maxLines: _lines, overflow: TextOverflow.ellipsis);
  }
}
