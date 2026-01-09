import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  static const String _apiKey = 'AIzaSyAethlL4DYR0ejyjnEw9ZZ43Q8lxdyBFG4';

  static final model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: _apiKey,
  );

  static Future<String> getLiveTip(String category, String userContext) async {
    try {
      final prompt =
          "You are FlexiFit AI coach. Provide one short tip for $category. Context: $userContext. Keep it under 15 words.";
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text?.trim() ?? "Keep pushing toward your goals!";
    } catch (e) {
      return "Stay consistent and keep moving!";
    }
  }
}
