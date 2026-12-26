import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/uni_application.dart';
import '../../domain/rules/web_address.dart';
import '../../shared/widgets/form_widgets.dart';
import 'uni_view_model.dart';

/// The open part of an application. Every change is saved at once.
class UniDetails extends StatelessWidget {
  const UniDetails({
    super.key,
    required this.uni,
    required this.today,
    required this.viewModel,
  });

  final UniApplication uni;
  final String today;
  final UniViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Labelled(
        label: 'Application',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in UniStatus.values)
              ChoicePill(
                text: status.label,
                selected: status == uni.status,
                onTap: () =>
                    viewModel.edit(uni, (uni) => uni.copyWith(status: status)),
              ),
          ],
        ),
      ),
      Labelled(
        label: 'uni-assist',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in UniAssistStatus.values)
              ChoicePill(
                text: status.label,
                selected: status == uni.uniAssist,
                onTap: () => viewModel.edit(
                  uni,
                  (uni) => uni.copyWith(uniAssist: status),
                ),
              ),
          ],
        ),
      ),
      _field(
        'University',
        uni.university,
        (uni, text) =>
            text.trim().isEmpty ? uni : uni.copyWith(university: text),
      ),
      _field(
        'Program',
        uni.program,
        (uni, text) => uni.copyWith(program: text),
      ),
      Labelled(
        label: 'Deadline',
        child: DateField(
          name: 'Deadline',
          value: uni.deadline,
          today: today,
          onChanged: (date) =>
              viewModel.edit(uni, (uni) => uni.copyWith(deadline: date)),
        ),
      ),
      _field(
        'Requirements',
        uni.requirements,
        (uni, text) => uni.copyWith(requirements: text),
        hint: 'English, grade, admission test...',
        maxLines: 3,
      ),
      _field('Link', uni.link, (uni, text) => uni.copyWith(link: text)),
      if (webAddress(uni.link) case final address?)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => launchUrl(address),
            child: const Text('Open the program page'),
          ),
        ),
      _field(
        'Notes',
        uni.notes,
        (uni, text) => uni.copyWith(notes: text),
        hint: 'Missing documents, fees, contact person...',
        maxLines: 3,
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () async {
            if (await confirmDelete(context, 'Delete "${uni.university}"?')) {
              viewModel.delete(uni);
            }
          },
          style: TextButton.styleFrom(foregroundColor: AppColors.redLight),
          child: const Text('Delete'),
        ),
      ),
    ],
  );

  Widget _field(
    String label,
    String value,
    UniApplication Function(UniApplication uni, String text) change, {
    String? hint,
    int maxLines = 1,
  }) => Labelled(
    label: label,
    child: AppTextField(
      name: label,
      initialValue: value,
      hint: hint,
      maxLines: maxLines,
      onChanged: (text) => viewModel.edit(uni, (uni) => change(uni, text)),
    ),
  );
}
