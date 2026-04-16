class Task {
  int? id;
  String title;
  String description;
  String dueDate;
  String dueTime;
  bool isCompleted;
  bool isRepeating;
  String repeatDays; // "Mon,Tue,Wed" format
  String category;
  int progress;

  Task({
    this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.dueTime = '',
    this.isCompleted = false,
    this.isRepeating = false,
    this.repeatDays = '',
    this.category = 'General',
    this.progress = 0,
  });

  // Database se Task banana
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      dueDate: map['dueDate'],
      dueTime: map['dueTime'] ?? '',
      isCompleted: map['isCompleted'] == 1,
      isRepeating: map['isRepeating'] == 1,
      repeatDays: map['repeatDays'] ?? '',
      category: map['category'] ?? 'General',
      progress: map['progress'] ?? 0,
    );
  }

  // Task ko Database ke liye Map banana
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate,
      'dueTime': dueTime,
      'isCompleted': isCompleted ? 1 : 0,
      'isRepeating': isRepeating ? 1 : 0,
      'repeatDays': repeatDays,
      'category': category,
      'progress': progress,
    };
  }
}