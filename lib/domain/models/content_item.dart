enum ContentStatus {
  idea('💡 Idea'),
  scripted('✍️ Scripted'),
  filmed('🎬 Filmed'),
  edited('✂️ Edited'),
  posted('✅ Posted');

  const ContentStatus(this.label);

  /// Also what is saved, so changing a label loses that status in old data.
  final String label;
}

/// A theme that content belongs to.
class ContentPillar {
  const ContentPillar({
    required this.id,
    required this.label,
    required this.color,
    required this.examples,
  });

  final String id;
  final String label;
  final int color;
  final List<String> examples;
}

/// A ready-made idea that can be added to the pipeline.
class ContentIdea {
  const ContentIdea({
    required this.pillar,
    required this.title,
    required this.format,
  });

  /// Id of a [ContentPillar].
  final String pillar;
  final String title;
  final String format;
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

  ContentItem withStatus(ContentStatus status) => ContentItem(
    id: id,
    title: title,
    pillar: pillar,
    format: format,
    platform: platform,
    status: status,
    createdAt: createdAt,
  );
}
