class ContentItem {
  final String id;
  final String title;
  final String summary;
  final String imageUrl;
  final String url;
  final String publishedAt;
  final String source;

  ContentItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.url,
    required this.publishedAt,
    required this.source,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    final imageUrl = _extractString(json, [
      'imageUrl',
      'image_url',
      'banner_image_url',
      'image',
      'featured_image',
      'featured_image_url',
    ]);

    final summary = _extractString(json, ['summary', 'body', 'description']);
    final publishedAt =
        json['publishedAt'] ?? json['published_at'] ?? json['created_at'] ?? '';
    final source = _extractString(json, ['newsSite', 'site', 'source']);

    return ContentItem(
      id: json['id']?.toString() ?? '',
      title: _extractString(json, ['title']) == ''
          ? 'No title'
          : _extractString(json, ['title']),
      summary: summary,
      imageUrl: imageUrl,
      url: json['url']?.toString() ?? '',
      publishedAt: publishedAt?.toString() ?? '',
      source: source,
    );
  }

  static String _extractString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }
}
