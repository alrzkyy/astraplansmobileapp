import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get geminiMainKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  static String get geminiQuizKey => dotenv.env['GEMINI_QUIZ_API_KEY'] ?? '';
  static String get geminiLibraryKey =>
      dotenv.env['GEMINI_LIBRARY_API_KEY'] ?? '';
}
