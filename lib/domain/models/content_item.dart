enum ContentStatus {
  idea('💡 Idea', 'Idea'),
  scripted('✍️ Scripted', 'Scripted'),
  filmed('🎬 Filmed', 'Filmed'),
  edited('✂️ Edited', 'Edited'),
  posted('✅ Posted', 'Posted');

  const ContentStatus(this.saved, this.label);

  /// What is saved. Never change it, or old data loses that status.
  final String saved;

  /// What the screens show.
  final String label;
}

/// A theme that content belongs to.
class ContentPillar {
  const ContentPillar({
    required this.id,
    required this.label,
    required this.examples,
  });

  final String id;
  final String label;
  final List<String> examples;
}

/// A ready-made idea that can be added to the pipeline.
class ContentIdea {
  const ContentIdea({
    required this.pillar,
    required this.title,
    required this.format,
    this.slides = const [],
  });

  /// Id of a [ContentPillar].
  final String pillar;
  final String title;
  final String format;

  /// The finished text of a carousel, slide by slide, or empty.
  final List<String> slides;

  /// The slides as one text, numbered.
  String get script =>
      [for (final (i, slide) in slides.indexed) '${i + 1}. $slide']
          .join('\n\n');
}

/// One piece of content in the pipeline.
class ContentItem {
  const ContentItem({
    required this.id,
    required this.title,
    required this.pillar,
    required this.format,
    required this.platform,
    required this.status,
    required this.createdAt,
    this.script = '',
  });

  final int id;
  final String title;

  /// Id of a [ContentPillar].
  final String pillar;
  final String format;
  final String platform;
  final ContentStatus status;

  /// `YYYY-MM-DD`.
  final String createdAt;

  /// The text of the slides, or what to say.
  final String script;

  ContentItem copyWith({ContentStatus? status, String? script}) => ContentItem(
    id: id,
    title: title,
    pillar: pillar,
    format: format,
    platform: platform,
    status: status ?? this.status,
    createdAt: createdAt,
    script: script ?? this.script,
  );
}
