enum HistoryType { quiz, task }

class HistoryItem {
  final String id;
  final String title;
  final String content; // Score for quiz, deadline/status for task
  final DateTime date;
  final HistoryType type;

  HistoryItem({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.type,
  });
}
