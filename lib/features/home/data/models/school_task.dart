class SchoolTask {
  final String id;
  final String subjectName;
  final String taskInfo;
  final DateTime deadline;
  final DateTime createdAt;

  SchoolTask({
    required this.id,
    required this.subjectName,
    required this.taskInfo,
    required this.deadline,
    required this.createdAt,
  });

  factory SchoolTask.fromJson(Map<String, dynamic> json) {
    return SchoolTask(
      id: json['id']?.toString() ?? '',
      subjectName: json['subject_name'] ?? 'No Subject',
      taskInfo: json['task_info'] ?? '',
      deadline: DateTime.parse(json['deadline']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subject_name': subjectName,
      'task_info': taskInfo,
      'deadline': deadline.toIso8601String(),
    };
  }
}
