class UserProgress {
  final String id;
  final String userId;
  final String topicId;
  final bool completed;
  final int score;

  UserProgress({
    required this.id,
    required this.userId,
    required this.topicId,
    required this.completed,
    required this.score,
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      id: json['id'],
      userId: json['userId'],
      topicId: json['topicId'],
      completed: json['completed'],
      score: json['score'],
    );
  }
}
