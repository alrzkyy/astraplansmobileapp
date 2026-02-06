// Quiz and Subject models - converted from Hive to plain Dart classes for Supabase

class QuizModel {
  final String? id;
  final String title;
  final String subject;
  final List<Question> questions;

  QuizModel({
    this.id,
    required this.title,
    required this.subject,
    required this.questions,
  });

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'title': title,
    'subject': subject,
    'questions': questions.map((q) => q.toJson()).toList(),
  };

  factory QuizModel.fromJson(Map<String, dynamic> json) => QuizModel(
    id: json['id'],
    title: json['title'],
    subject: json['subject'],
    questions: (json['questions'] as List)
        .map((q) => Question.fromJson(q))
        .toList(),
  );
}

class Question {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  Question({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
    'question': question,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
  };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    question: json['question'],
    options: List<String>.from(json['options']),
    correctIndex: json['correctIndex'],
    explanation: json['explanation'],
  );
}
