// Video Task model - converted from Hive to plain Dart class for Supabase

class VideoTask {
  final String? id;
  final String title;
  final String videoUrl;
  final String description;
  final int xpReward;
  final bool isCompleted;
  final String? quizId;
  final String subject;

  VideoTask({
    this.id,
    required this.title,
    required this.videoUrl,
    required this.description,
    required this.xpReward,
    this.isCompleted = false,
    this.quizId,
    this.subject = 'General',
  });

  VideoTask copyWith({
    String? id,
    String? title,
    String? videoUrl,
    String? description,
    int? xpReward,
    bool? isCompleted,
    String? quizId,
    String? subject,
  }) {
    return VideoTask(
      id: id ?? this.id,
      title: title ?? this.title,
      videoUrl: videoUrl ?? this.videoUrl,
      description: description ?? this.description,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
      quizId: quizId ?? this.quizId,
      subject: subject ?? this.subject,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'title': title,
    'videoUrl': videoUrl,
    'description': description,
    'xpReward': xpReward,
    'isCompleted': isCompleted,
    if (quizId != null) 'quizId': quizId,
    'subject': subject,
  };

  factory VideoTask.fromJson(Map<String, dynamic> json) => VideoTask(
    id: json['id'],
    title: json['title'],
    videoUrl: json['videoUrl'],
    description: json['description'],
    xpReward: json['xpReward'],
    isCompleted: json['isCompleted'] ?? false,
    quizId: json['quizId'],
    subject: json['subject'] ?? 'General',
  );
}
