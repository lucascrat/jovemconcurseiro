class Topic {
  final String id;
  final String subjectId;
  final String title;
  final String? videoUrl;
  final String? content;
  final int order;

  Topic({
    required this.id,
    required this.subjectId,
    required this.title,
    this.videoUrl,
    this.content,
    required this.order,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'],
      subjectId: json['subjectId'],
      title: json['title'],
      videoUrl: json['videoUrl'],
      content: json['content'],
      order: json['order'] ?? 0,
    );
  }
}
