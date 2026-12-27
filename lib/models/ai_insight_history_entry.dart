class AiInsightHistoryEntry {
  final String id;
  final String insight;
  final String engine;
  final DateTime generatedAt;

  const AiInsightHistoryEntry({
    required this.id,
    required this.insight,
    required this.engine,
    required this.generatedAt,
  });

  bool get isFallback => engine == 'smart-pattern-agent';

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'insight': insight,
      'engine': engine,
      'generatedAt': generatedAt.toIso8601String(),
    };
  }

  factory AiInsightHistoryEntry.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse((json['generatedAt'] ?? '').toString());
    return AiInsightHistoryEntry(
      id: (json['id'] ?? '').toString(),
      insight: (json['insight'] ?? '').toString(),
      engine: (json['engine'] ?? 'unknown').toString(),
      generatedAt: parsedDate ?? DateTime.now(),
    );
  }
}
