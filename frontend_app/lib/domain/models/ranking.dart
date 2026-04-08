class Ranking {
  final String id;
  final String userId;
  final int position;
  final int score;

  Ranking({
    required this.id,
    required this.userId,
    required this.position,
    required this.score,
  });

  factory Ranking.fromJson(Map<String, dynamic> json) {
    return Ranking(
      id: json['id'],
      userId: json['userId'],
      position: json['position'],
      score: json['score'],
    );
  }
}
