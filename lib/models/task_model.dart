class Task {
  int? id;
  String title;
  String description;
  String category;
  String priority;
  String dueDate;
  int isCompleted;
  int userId; // 🔥 Personalized user identifier

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.dueDate,
    this.isCompleted = 0,
    this.userId = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'dueDate': dueDate,
      'isCompleted': isCompleted,
      'userId': userId,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      priority: map['priority'] ?? '',
      dueDate: map['dueDate'] ?? '',
      isCompleted: map['isCompleted'] ?? 0,
      userId: map['userId'] ?? 0,
    );
  }
}