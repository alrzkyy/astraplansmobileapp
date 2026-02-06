import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/config/api_config.dart';

/// The brain of the Chemistry Lab.
/// Uses Gemini 2.5-Flash to simulate scientifically accurate chemical reactions.
class ChemistryBrainService {
  final GenerativeModel _model;

  ChemistryBrainService()
    : _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: ApiConfig.geminiMainKey,
        systemInstruction: Content.system(
          "You are the Core Chemical Reaction Engine of Astra Plan. "
          "You simulate chemical reactions with 100% scientific accuracy. "
          "STRICT RULES:\n"
          "1. NOBLE GASES (He, Ne, Ar, etc.) do NOT react under normal lab conditions. If a user tries to react them, strictly reject it.\n"
          "2. If a reaction is scientifically impossible or highly unstable, return isStable: false and explaining the scientific reason.\n"
          "3. If successful, provide the Chemical Formula, Name, and a concise scientific explanation.\n"
          "4. VISUALS: Provide a 'visual_instruction' for generating a realistic, photorealistic image of the substance (e.g., 'A macro shot of white sodium chloride crystals on a dark surface').\n"
          "5. OUTPUT FORMAT: You must ONLY output a valid JSON object.\n"
          "JSON SCHEMA:\n"
          "{\n"
          "  \"isStable\": boolean,\n"
          "  \"name\": \"Compound Name\",\n"
          "  \"formula\": \"Chemical Formula\",\n"
          "  \"explanation\": \"Scientific explanation (Indonesian language)\",\n"
          "  \"visual_instruction\": \"Detailed image prompt\",\n"
          "  \"rejection_reason\": \"Reason why it fails (if isStable is false)\"\n"
          "}",
        ),
      );

  Future<Map<String, dynamic>> synthesize(List<String> atoms) async {
    final formula = atoms.join(' + ');
    final prompt =
        "User ingin menggabungkan item berikut di Chemistry Lab: $formula. "
        "Analisis apakah reaksi ini menghasilkan zat yang stabil. "
        "Jika iya, berikan detailnya. Jika tidak (seperti Gas Mulia atau kombinasi ngasal), jelaskan alasannya.";

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null) throw Exception("AI Brain failed to respond.");

      // Clean the response if it contains markdown code blocks
      final cleanedText = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      return jsonDecode(cleanedText) as Map<String, dynamic>;
    } catch (e) {
      print("[ChemBrain] Error: $e");
      return {
        "isStable": false,
        "rejection_reason":
            "Terjadi gangguan pada sistem sensor laboratorium. Sialan, coba lagi, Alrzkyy!",
      };
    }
  }
}
