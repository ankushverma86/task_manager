class Task {
  final String id;
  final String title;
  final DateTime date;
  final List<String> tags;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.date,
    required this.tags,
    this.isCompleted = false,
  });
}
