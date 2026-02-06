import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:studdyappv2/core/config/api_config.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correct_answer_index'] as int,
      explanation: json['explanation'] as String,
    );
  }

  Map<String, dynamic> toSupabasePayload(String subject) {
    return {
      'subject_name': subject,
      'question': question,
      'options': options,
      'correct_answer': correctAnswerIndex,
      'explanation': explanation,
    };
  }
}

class MatchPair {
  final String left;
  final String right;

  MatchPair({required this.left, required this.right});

  factory MatchPair.fromJson(Map<String, dynamic> json) {
    return MatchPair(
      left: json['left'] as String,
      right: json['right'] as String,
    );
  }
}

class SequenceStep {
  final String text;
  final int orderIndex;

  SequenceStep({required this.text, required this.orderIndex});

  factory SequenceStep.fromJson(Map<String, dynamic> json) {
    return SequenceStep(
      text: json['text'] as String,
      orderIndex: json['order_index'] as int,
    );
  }
}

class QuizGeneratorService {
  late final GenerativeModel _model;

  QuizGeneratorService() {
    final apiKey = ApiConfig.geminiQuizKey;
    if (apiKey.isEmpty) {
      throw Exception('GEMINI_QUIZ_API_KEY not found in ApiConfig');
    }
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<List<QuizQuestion>> generateMultipleQuizzes(
    String category,
    int count,
  ) async {
    final prompt =
        '''
    Kamu adalah Profesor Sains jenius di bidang $category.
    Buatlah $count soal pilihan ganda menantang untuk siswa SMA tentang $category.
    
    Format Output WAJIB JSON List:
    [
      {
        "question": "Pertanyaan dalam Bahasa Indonesia...",
        "options": ["Pilihan A", "Pilihan B", "Pilihan C", "Pilihan D"],
        "correct_answer_index": 0,
        "explanation": "Penjelasan detail..."
      }
    ]
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final list = json.decode(response.text!) as List;
      return list.map((e) => QuizQuestion.fromJson(e)).toList();
    } catch (e) {
      print('AI Quiz Error: $e');
      return [];
    }
  }

  Future<List<MatchPair>> generateMatchItems(String category, int count) async {
    final prompt =
        '''
    Buatlah $count pasangan konsep dan definisinya (Match Game) untuk bidang $category.
    Format Output JSON List:
    [
      { "left": "Konsep/Istilah", "right": "Definisi/Pasangannya" }
    ]
    ''';
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final list = json.decode(response.text!) as List;
      return list.map((e) => MatchPair.fromJson(e)).toList();
    } catch (e) {
      print('AI Match Error: $e');
      return [];
    }
  }

  Future<List<SequenceStep>> generateSequenceItems(
    String category,
    int count,
  ) async {
    final prompt =
        '''
    Buatlah $count langkah berurutan (Sequence Game) untuk proses di bidang $category.
    Pastikan urutannya logis.
    Format Output JSON List:
    [
      { "text": "Langkah X...", "order_index": 0 }
    ]
    ''';
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final list = json.decode(response.text!) as List;
      return list.map((e) => SequenceStep.fromJson(e)).toList();
    } catch (e) {
      print('AI Sequence Error: $e');
      return [];
    }
  }

  Future<QuizQuestion> generateQuiz(
    String category,
    String topic,
    String description,
  ) async {
    String categoryRules = '';
    if (category.toLowerCase().contains('matematika')) {
      categoryRules =
          'Soal WAJIB melibatkan perhitungan angka, rumus matematika, atau logika pemecahan masalah (Problem Solving). Jangan hanya teori definisi.';
    } else if (category.toLowerCase().contains('fisika')) {
      categoryRules =
          'Soal WAJIB melibatkan hukum fisika, hubungan antar variabel, atau aplikasi rumus dalam kehidupan nyata.';
    } else if (category.toLowerCase().contains('kimia')) {
      categoryRules =
          'Soal WAJIB melibatkan reaksi kimia, tabel periodik, stokiometri, atau sifat unsur.';
    } else if (category.toLowerCase().contains('english') ||
        category.toLowerCase().contains('japan')) {
      categoryRules =
          'Soal WAJIB menguji pemahaman tata bahasa (Grammar), kosakata (Vocabulary) dalam konteks kalimat, atau pemahaman bacaan.';
    } else if (category.toLowerCase().contains('sejarah')) {
      categoryRules =
          'Soal WAJIB berbasis fakta sejarah, urutan kejadian, atau tokoh penting dengan tahun/era yang akurat.';
    }

    final prompt =
        '''
    Kamu adalah Profesor Sains yang tegas dan jenius di bidang $category.
    Tugasmu membuat 1 soal pilihan ganda menantang untuk siswa SMA berdasarkan materi: "$topic".
    
    Konteks Materi (Summary dari Database): "$description".
    
    ATURAN KHUSUS KATEGORI ($category):
    $categoryRules

    INSTRUKSI UTAMA:
    1. Gunakan data dari variabel summary di atas. Jika summary minim, gunakan pengetahuan internalmu tentang topik "$topic".
    2. Kamu WAJIB membuat 1 soal pilihan ganda.
    3. DILARANG KERAS menjawab "Quiz tidak tersedia" atau "Data tidak cukup". Kamu harus kreatif.
    4. Soal harus bersifat teknis/akademik sesuai mata pelajaran. Hindari hal-hal fiksi/detektif.
    
    Format Output WAJIB JSON murni (tanpa Markdown):
    {
      "question": "Pertanyaan dalam Bahasa Indonesia...",
      "options": ["Pilihan A", "Pilihan B", "Pilihan C", "Pilihan D"],
      "correct_answer_index": 0, // Integer 0-3
      "explanation": "Penjelasan detail dengan gaya Profesor..."
    }
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null) {
        throw Exception('Empty response from AI');
      }

      final jsonMap = json.decode(responseText) as Map<String, dynamic>;
      return QuizQuestion.fromJson(jsonMap);
    } catch (e) {
      print('Quiz Generation Error: $e');
      // Fallback question in case of error to avoid app crash
      return QuizQuestion(
        question: 'Gagal membuat pertanyaan AI untuk $topic. Berapakah 2+2?',
        options: ['3', '4', '5', '6'],
        correctAnswerIndex: 1,
        explanation: 'Aritmatika dasar.',
      );
    }
  }
}
