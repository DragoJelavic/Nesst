class Prayer {
  const Prayer({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.intentionTags = const [],
    this.source,
    this.saintId,
    this.isTraditional = true,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final List<String> intentionTags;
  final String? source;
  final String? saintId;
  final bool isTraditional;
  final DateTime? createdAt;

  factory Prayer.fromJson(Map<String, dynamic> json) {
    final rawTags = json['intention_tags'];
    final tags = rawTags is List
        ? rawTags.cast<String>()
        : <String>[];

    return Prayer(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      category: json['category'] as String,
      intentionTags: tags,
      source: json['source'] as String?,
      saintId: json['saint_id'] as String?,
      isTraditional: (json['is_traditional'] as bool?) ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }
}
