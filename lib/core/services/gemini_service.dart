import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  GeminiService._();

  static final GeminiService instance = GeminiService._();

  // TODO: Add your Gemini API key here
  static const String _apiKey = 'AIzaSyB9FWlLt1VUr8zCdiX_durQfi9MQeC2KZI';

  GenerativeModel? _model;

  // Initialize Gemini
  void initialize() {
    if (_apiKey.isEmpty || _apiKey == 'ADD_YOUR_KEY_HERE') {
      print('⚠️ Gemini API key not configured');
      return;
    }

    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
    );
  }

  // Analyze prescription text
  Future<Map<String, dynamic>> analyzePrescription(String extractedText) async {
    try {
      if (_model == null) {
        initialize();
      }

      if (_model == null) {
        throw Exception('Gemini API key not configured. Please add your API key in gemini_service.dart');
      }

      final prompt = '''
You are a medical prescription analyzer. Analyze the following prescription text and extract medicine information.

Prescription Text:
$extractedText

Extract and return ONLY a valid JSON object with this exact structure (no markdown, no backticks, no extra text):
{
  "medicines": [
    {
      "name": "Medicine name",
      "dosage": "500mg",
      "frequency": "everyday",
      "times": ["09:00", "21:00"],
      "duration_days": 7,
      "type": "tablet",
      "instructions": "Take after meals"
    }
  ]
}

Rules:
1. Extract only clear medicine names
2. Include dosage if mentioned (e.g., "500mg", "2 tablets")
3. Always use "everyday" for frequency
4. Extract times in 24-hour format (HH:mm) - if not specified, use ["09:00", "21:00"]
5. Duration in days (default: 7 if not mentioned)
6. Type should be one of: tablet, capsule, syrup, injection, drops, others
7. Return empty medicines array if no medicines found: {"medicines": []}
8. Return ONLY the JSON object, no markdown, no extra text

Important: Your response must be ONLY valid JSON, nothing else.
''';

      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);

      if (response.text == null) {
        throw Exception('No response from Gemini');
      }

      // Clean the response (remove markdown code blocks if present)
      String jsonString = response.text!.trim();
      
      print('Raw Gemini response: $jsonString');
      
      // Remove markdown code blocks
      jsonString = jsonString.replaceAll('```json', '');
      jsonString = jsonString.replaceAll('```', '');
      jsonString = jsonString.trim();

      // Parse JSON
      final data = _parseJson(jsonString);
      
      return data;
    } catch (e) {
      print('Error analyzing prescription: $e');
      rethrow;
    }
  }

  // Safe JSON parsing
  Map<String, dynamic> _parseJson(String jsonString) {
    try {
      // Try to parse directly
      final decoded = json.decode(jsonString);
      
      if (decoded is Map<String, dynamic>) {
        return decoded;
      } else {
        print('Decoded JSON is not a Map: $decoded');
        return {'medicines': []};
      }
    } catch (e) {
      print('JSON parse error: $e');
      
      // If parsing fails, try to extract JSON from text
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(jsonString);
      if (jsonMatch != null) {
        try {
          final decoded = json.decode(jsonMatch.group(0)!);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
        } catch (e) {
          print('Failed to parse extracted JSON: $e');
        }
      }
      
      // Return empty medicines array if all parsing fails
      return {'medicines': []};
    }
  }

  // Validate medicine name
  Future<bool> validateMedicineName(String name) async {
    try {
      if (_model == null) {
        initialize();
      }

      if (_model == null) {
        return false;
      }

      final prompt = 'Is "$name" a valid medicine name? Answer only "yes" or "no".';
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);

      return response.text?.toLowerCase().contains('yes') ?? false;
    } catch (e) {
      print('Error validating medicine: $e');
      return false;
    }
  }
}