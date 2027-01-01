import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';

/// Where you write about a day. It has no frame, like a sheet of paper, and it
/// saves with every letter.
class JournalField extends StatefulWidget {
  const JournalField({
    super.key,
    required this.text,
    required this.onChanged,
    this.hint = 'Write about today...',
    this.minLines = 1,
    this.maxLines,
  });

  /// What is saved. When it changes somewhere else, such as on another device,
  /// the field follows.
  final String text;
  final ValueChanged<String> onChanged;
  final String hint;
  final int minLines;

  /// Null to grow with the text.
  final int? maxLines;

  @override
  State<JournalField> createState() => _JournalFieldState();
}

class _JournalFieldState extends State<JournalField> {
  late final _controller = TextEditingController(text: widget.text);

  /// What was saved last, as far as this field knows.
  late var _saved = widget.text;

  @override
  void didUpdateWidget(JournalField old) {
    super.didUpdateWidget(old);
    if (widget.text == _saved) return;
    _saved = widget.text;
    _controller.value = TextEditingValue(
      text: widget.text,
      selection: TextSelection.collapsed(offset: widget.text.length),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _change(String text) {
    // Only spaces are saved as nothing.
    _saved = text.trim().isEmpty ? '' : text;
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Journal',
    child: TextField(
      controller: _controller,
      onChanged: _change,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      style: AppText.body.copyWith(height: widget.minLines > 1 ? 1.5 : null),
      decoration: InputDecoration(
        isCollapsed: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: widget.hint,
      ),
    ),
  );
}

/// Today's entry on the Today page. It is the same one as on the Journal page.
class TodayJournal extends StatelessWidget {
  const TodayJournal({super.key, required this.text, required this.onChanged});

  final String text;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => AppPage.isWide(context)
      ? LineCard(
          icon: Icons.edit_outlined,
          title: 'Journal',
          child: JournalField(text: text, onChanged: onChanged, maxLines: 5),
        )
      : AppCard(
          title: 'Journal',
          end: 'today',
          child: JournalField(
            text: text,
            onChanged: onChanged,
            minLines: 3,
            maxLines: 8,
          ),
        );
}
