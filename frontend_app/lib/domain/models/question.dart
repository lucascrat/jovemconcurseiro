class Question {
  final String id;
  final String topicId;
  final String banca;
  final String statement;
  final List<String>? options;
  final String correctAnswer;
  final String type;
  final String? explanation;

  Question({
    required this.id,
    required this.topicId,
    required this.banca,
    required this.statement,
    this.options,
    required this.correctAnswer,
    required this.type,
    this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      topicId: json['topicId'],
      banca: json['banca'],
      statement: json['statement'],
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      correctAnswer: json['correctAnswer'],
      type: json['type'],
      explanation: json['explanation'],
    );
  }
}
