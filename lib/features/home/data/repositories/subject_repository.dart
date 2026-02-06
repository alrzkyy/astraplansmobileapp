import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SubjectRepository {
  final GenerativeModel _model;

  SubjectRepository()
    : _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
      );

  // Generate a lesson topic and content
  Future<Map<String, String>> generateLesson(String subject) async {
    final prompt =
        """
      Act as an expert teacher in $subject.
      Generate a short, engaging lesson topic for a high school student in Bahasa Indonesia.
      
      Return ONLY a JSON object with these keys:
      {
        "topic": "The Title of the Lesson",
        "content": "A 3-paragraph explanation of the concept. Make it interesting and deep. Use markdown formatting."
      }
      Do not include markdown code blocks (```json) in the response, just the raw JSON string.
    """;

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      String text = response.text?.trim() ?? "{}";

      // Sanitization
      text = text.replaceAll('```json', '').replaceAll('```', '');

      final Map<String, dynamic> json = jsonDecode(text);
      return {
        "topic": json['topic'] as String,
        "content": json['content'] as String,
      };
    } catch (e) {
      return {
        "topic": "$subject Basics",
        "content":
            "Failed to generate content via AI. Please check connection. Error: $e",
      };
    }
  }

  // Generate a critical thinking question based on the content
  Future<Map<String, dynamic>> generateQuiz(
    String subject,
    String content,
  ) async {
    final prompt =
        """
      Based on the following lesson about $subject:
      "$content"
      
      Create a critical thinking question in Bahasa Indonesia that requires analysis, not just recall.
      Provide the question and a hidden logic to evaluate the answer.
      
      Return ONLY a JSON object:
      {
        "question": "The critical thinking question?",
        "evaluation_criteria": "What key points must the answer include to be considered correct?"
      }
      Do not include markdown code blocks.
    """;

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      String text = response.text?.trim() ?? "{}";
      text = text.replaceAll('```json', '').replaceAll('```', '');
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (e) {
      return {
        "question": "What did you learn from this lesson?",
        "evaluation_criteria": "Any relevant answer.",
      };
    }
  }

  // Evaluate the user's answer
  Future<Map<String, dynamic>> evaluateAnswer(
    String question,
    String criteria,
    String userAnswer,
  ) async {
    final prompt =
        """
      Question: $question
      Criteria: $criteria
      User Answer: "$userAnswer"
      
      Act as a strict teacher. Evaluate if the user's answer demonstrates critical thinking and meets the criteria.
      The feedback must be in Bahasa Indonesia.
      
      Return ONLY a JSON object:
      {
        "isCorrect": true/false,
        "xp": (integer between 50 and 100 based on quality),
        "feedback": "Short feedback explaining why it's correct or incorrect."
      }
      Do not include markdown code blocks.
    """;

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      String text = response.text?.trim() ?? "{}";
      text = text.replaceAll('```json', '').replaceAll('```', '');
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (e) {
      return {
        "isCorrect": false,
        "xp": 0,
        "feedback": "AI Evaluation failed. $e",
      };
    }
  }
}
