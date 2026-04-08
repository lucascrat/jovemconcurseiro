class Subject {
  final String id;
  final String name;
  final String level;
  final String? description;

  Subject({
    required this.id,
    required this.name,
    required this.level,
    this.description,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      level: json['level'],
      description: json['description'],
    );
  }
}
