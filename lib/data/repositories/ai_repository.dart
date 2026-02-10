import 'dart:io';
import 'dart:convert';
import '../models/ai_prescription_model.dart';
import '../../core/services/gemini_service.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class AIRepository {
  final GeminiService _geminiService = GeminiService.instance;
  TextRecognizer? _textRecognizer;

  // Extract text from image using ML Kit
  Future<String> extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      _textRecognizer ??= TextRecognizer();
      final recognizedText = await _textRecognizer!.processImage(inputImage);
      
      return recognizedText.text;
    } catch (e) {
      print('Error extracting text: $e');
      throw Exception('Failed to read text from image. Please try again with a clearer image.');
    }
  }

  // Analyze prescription text with Gemini
  Future<List<AIPrescriptionModel>> analyzePrescription(String extractedText) async {
    try {
      if (extractedText.isEmpty) {
        throw Exception('No text to analyze');
      }

      print('Analyzing text with Gemini: $extractedText');

      // Analyze with Gemini
      final analysisResult = await _geminiService.analyzePrescription(extractedText);
      
      // Parse result
      final medicines = _parseAnalysisResult(analysisResult);
      
      return medicines;
    } catch (e) {
      print('Error analyzing prescription: $e');
      rethrow;
    }
  }

  // Process prescription image (combines extraction and analysis)
  Future<List<AIPrescriptionModel>> processPrescriptionImage(File imageFile) async {
    try {
      // Step 1: Extract text using OCR
      final extractedText = await extractTextFromImage(imageFile);
      
      if (extractedText.isEmpty) {
        throw Exception('No text found in the image. Please try again with a clearer image.');
      }

      print('Extracted text: $extractedText');

      // Step 2: Analyze with Gemini
      final medicines = await analyzePrescription(extractedText);
      
      return medicines;
    } catch (e) {
      print('Error processing prescription: $e');
      rethrow;
    }
  }

  // Parse Gemini analysis result
  List<AIPrescriptionModel> _parseAnalysisResult(Map<String, dynamic> result) {
    try {
      final medicinesList = result['medicines'] as List<dynamic>? ?? [];
      
      if (medicinesList.isEmpty) {
        return [];
      }

      return medicinesList.map((medicineData) {
        try {
          return AIPrescriptionModel(
            name: medicineData['name']?.toString() ?? 'Unknown Medicine',
            dosage: medicineData['dosage']?.toString() ?? '1 tablet',
            type: medicineData['type']?.toString() ?? 'tablet',
            frequency: medicineData['frequency']?.toString() ?? 'everyday',
            times: _parseTimesList(medicineData['times']),
            durationDays: _parseDuration(medicineData['duration_days']),
            instructions: medicineData['instructions']?.toString(),
          );
        } catch (e) {
          print('Error parsing individual medicine: $e');
          return null;
        }
      }).where((m) => m != null).cast<AIPrescriptionModel>().toList();
    } catch (e) {
      print('Error parsing analysis result: $e');
      return [];
    }
  }

  // Parse times list
  List<String> _parseTimesList(dynamic times) {
    try {
      if (times == null) return ['09:00', '21:00'];
      
      if (times is List) {
        return times.map((t) => t.toString()).toList();
      }
      
      if (times is String) {
        // Try to parse as JSON array
        try {
          final decoded = json.decode(times);
          if (decoded is List) {
            return decoded.map((t) => t.toString()).toList();
          }
        } catch (_) {}
        
        // Try to split by comma
        return times.split(',').map((t) => t.trim()).toList();
      }
      
      return ['09:00', '21:00'];
    } catch (e) {
      print('Error parsing times: $e');
      return ['09:00', '21:00'];
    }
  }

  // Parse duration
  int _parseDuration(dynamic duration) {
    try {
      if (duration == null) return 7;
      
      if (duration is int) return duration;
      
      if (duration is String) {
        return int.tryParse(duration) ?? 7;
      }
      
      return 7;
    } catch (e) {
      print('Error parsing duration: $e');
      return 7;
    }
  }

  // Validate medicine name
  Future<bool> validateMedicineName(String name) async {
    try {
      return await _geminiService.validateMedicineName(name);
    } catch (e) {
      print('Error validating medicine name: $e');
      return false;
    }
  }

  // Check medicine interactions
  Future<List<String>> checkMedicineInteractions(List<String> medicines) async {
    try {
      // This is a placeholder - you can implement actual interaction checking
      // For now, return empty list (no interactions found)
      return [];
    } catch (e) {
      print('Error checking interactions: $e');
      return [];
    }
  }

  // Dispose resources
  void dispose() {
    _textRecognizer?.close();
    _textRecognizer = null;
  }
}