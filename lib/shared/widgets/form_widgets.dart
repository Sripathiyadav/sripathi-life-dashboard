import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/dates.dart';
import 'app_card.dart';
import 'app_page.dart';

/// A [SmallLabel] with a field below it.
class Labelled extends StatelessWidget {
  const Labelled({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [SmallLabel(label), child],
  );
}

/// A text field that reports every change. [name] is read by screen readers.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.name,
    required this.initialValue,
    required this.onChanged,
    this.hint,
    this.maxLines = 1,
    this.autofocus = false,
    this.numbersOnly = false,
    this.onSubmitted,
  });

  final String name;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? hint;
  final int maxLines;
  final bool autofocus;
  final bool numbersOnly;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    child: TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      onFieldSubmitted: (_) => onSubmitted?.call(),
      autofocus: autofocus,
      minLines: maxLines,
      maxLines: maxLines,
      keyboardType: numbersOnly
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      inputFormatters: [
        if (numbersOnly)
          FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d*')),
      ],
      style: AppText.body,
      decoration: InputDecoration(hintText: hint, hintMaxLines: 2),
    ),
  );
}

/// Opens the date picker. [value] is `YYYY-MM-DD`, or empty for no date.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.name,
    required this.value,
    required this.today,
    required this.onChanged,
    this.canClear = true,
  });

  final String name;
  final String value;
  final String today;
  final ValueChanged<String> onChanged;
  final bool canClear;

  @override
  Widget build(BuildContext context) => _PickerField(
    name: name,
    text: value.isEmpty ? '' : '${shortDate(value)} ${yearOf(value)}',
    emptyText: 'Pick a date',
    icon: Icons.calendar_today,
    onClear: canClear && value.isNotEmpty ? () => onChanged('') : null,
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.parse(value.isEmpty ? today : value),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (picked != null) onChanged(dateKey(picked));
    },
  );
}

/// Opens the time picker. [value] is `HH:MM`, or empty for no time.
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.name,
    required this.value,
    required this.onChanged,
  });

  final String name;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => _PickerField(
    name: name,
    text: value,
    emptyText: 'Any time',
    icon: Icons.schedule,
    onClear: value.isEmpty ? null : () => onChanged(''),
    onTap: () async {
      final picked = await showTimePicker(
        context: context,
        initialTime: _parse(value) ?? const TimeOfDay(hour: 9, minute: 0),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );
      if (picked == null) return;
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      onChanged('$hour:$minute');
    },
  );

  static TimeOfDay? _parse(String value) {
    final parts = value.split(':').map(int.tryParse).toList();
    return switch (parts) {
      [final int hour, final int minute] => TimeOfDay(
        hour: hour,
        minute: minute,
      ),
      _ => null,
    };
  }
}

/// Looks like a text field, but opens a picker.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.name,
    required this.text,
    required this.emptyText,
    required this.icon,
    required this.onTap,
    required this.onClear,
  });

  final String name;
  final String text;
  final String emptyText;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.raised,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.box),
      side: BorderSide(color: AppColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: name,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.m),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(icon, size: 18, color: AppColors.textMuted),
                    Expanded(
                      child: Text(
                        text.isEmpty ? emptyText : text,
                        style: AppText.body.copyWith(
                          color: text.isEmpty ? AppColors.textMuted : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (onClear != null)
          IconButton(
            onPressed: onClear,
            tooltip: 'Clear ${name.toLowerCase()}',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            icon: const Icon(Icons.close),
          ),
      ],
    ),
  );
}

/// A menu to pick one of [options] (value -> what is shown).
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.name,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String name;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
      decoration: BoxDecoration(
        color: AppColors.raised,
        borderRadius: BorderRadius.circular(AppRadius.box),
        border: Border.all(color: AppColors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
          dropdownColor: AppColors.card,
          style: AppText.body.copyWith(
            fontFamily: AppTheme.font,
            fontFamilyFallback: AppTheme.fallbackFonts,
            color: AppColors.text,
          ),
          items: [
            for (final option in options.entries)
              DropdownMenuItem(
                value: option.key,
                child: Text(option.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    ),
  );
}

/// A pill that can be selected.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? AppColors.tint : AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.accent : AppColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Text(
            text,
            style: AppText.body.copyWith(
              color: selected ? AppColors.accent : AppColors.text,
              fontWeight: selected ? FontWeight.w600 : null,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A field with a + button. It is empty again after each addition.
class QuickAddField extends StatefulWidget {
  const QuickAddField({
    super.key,
    required this.hint,
    required this.onAdd,
    this.autofocus = false,
  });

  final String hint;
  final ValueChanged<String> onAdd;
  final bool autofocus;

  @override
  State<QuickAddField> createState() => _QuickAddFieldState();
}

class _QuickAddFieldState extends State<QuickAddField> {
  var _text = '';
  var _round = 0;

  void _add() {
    final text = _text;
    setState(() {
      _text = '';
      _round++; // a new key gives a fresh field
    });
    widget.onAdd(text);
  }

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: AppTextField(
          key: ValueKey(_round),
          name: widget.hint,
          initialValue: '',
          hint: widget.hint,
          autofocus: widget.autofocus || _round > 0,
          onChanged: (text) => _text = text,
          onSubmitted: _add,
        ),
      ),
      IconButton.filled(
        onPressed: _add,
        tooltip: 'Add',
        style: IconButton.styleFrom(foregroundColor: AppColors.onAccent),
        icon: const Icon(Icons.add, size: 21),
      ),
    ],
  );
}

/// Asks before something is deleted. True when the user confirms.
Future<bool> confirmDelete(
  BuildContext context,
  String question, {
  String action = 'Delete',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// A round button with a line around it.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// Null when it has nothing to do right now.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    onPressed: onTap,
    tooltip: label,
    style: IconButton.styleFrom(
      foregroundColor: AppColors.text,
      backgroundColor: AppColors.card,
      side: BorderSide(color: AppColors.line),
      padding: EdgeInsets.zero,
      fixedSize: Size.square(AppTheme.controlHeight(AppPage.isWide(context))),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: Icon(icon, size: 20),
  );
}

/// A month or a day with a button on each side to change it. A tap on the name
/// goes back to now.
class StepSwitch extends StatelessWidget {
  const StepSwitch({
    super.key,
    required this.text,
    required this.unit,
    required this.onPrevious,
    required this.onNext,
    this.onNow,
  });

  final String text;

  /// "month" or "day".
  final String unit;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  /// Null while it already shows now.
  final VoidCallback? onNow;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpace.s,
    children: [
      RoundButton(
        icon: Icons.chevron_left,
        label: 'Previous $unit',
        onTap: onPrevious,
      ),
      Flexible(
        child: Tooltip(
          message: onNow == null ? '' : 'Back to this $unit',
          child: InkWell(
            onTap: onNow,
            borderRadius: BorderRadius.circular(AppSpace.s),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120),
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.xs),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppText.strong,
                ),
              ),
            ),
          ),
        ),
      ),
      RoundButton(
        icon: Icons.chevron_right,
        label: 'Next $unit',
        onTap: onNext,
      ),
    ],
  );
}

/// A few choices in one capsule, of which one is selected.
class PillGroup<T> extends StatelessWidget {
  const PillGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  /// Value -> what is shown.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final height = AppTheme.controlHeight(AppPage.isWide(context));
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      // Shrinks a little on a narrow phone.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(height / 2 + AppSpace.xs),
            border: Border.all(color: AppColors.line),
            boxShadow: AppShadow.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xs),
            child: Row(
              spacing: AppSpace.xs,
              children: [
                for (final MapEntry(:key, :value) in options.entries)
                  Semantics(
                    button: true,
                    selected: key == selected,
                    child: Material(
                      color: key == selected
                          ? AppColors.tint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(height / 2),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onSelect(key),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: height),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppPage.isWide(context) ? 17 : 13,
                            ),
                            child: Center(
                              widthFactor: 1,
                              child: Text(
                                value,
                                style: AppText.body.copyWith(
                                  color: key == selected
                                      ? AppColors.accent
                                      : AppColors.textMuted,
                                  fontWeight: key == selected
                                      ? FontWeight.w600
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
