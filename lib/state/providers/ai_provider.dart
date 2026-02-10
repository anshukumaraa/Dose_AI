import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/models/ai_prescription_model.dart';
import '../../data/repositories/ai_repository.dart';

class AIProvider with ChangeNotifier {
  final AIRepository _repository = AIRepository();

  List<AIPrescriptionModel> _detectedMedicines = [];
  String _extractedText = '';
  bool _isProcessing = false;
  bool _isExtracting = false;
  bool _isAnalyzing = false;
  String? _error;
  double _progress = 0.0;

  // Getters
  List<AIPrescriptionModel> get detectedMedicines => _detectedMedicines;
  String get extractedText => _extractedText;
  bool get isProcessing => _isProcessing;
  bool get isExtracting => _isExtracting;
  bool get isAnalyzing => _isAnalyzing;
  String? get error => _error;
  double get progress => _progress;
  bool get hasMedicines => _detectedMedicines.isNotEmpty;

  // Process Prescription Image
  Future<bool> processPrescriptionImage(File imageFile) async {
    try {
      _isProcessing = true;
      _isExtracting = true;
      _error = null;
      _progress = 0.0;
      notifyListeners();

      // Step 1: Extract text (OCR)
      _progress = 0.3;
      notifyListeners();
      
      _extractedText = await _repository.extractTextFromImage(imageFile);
      _isExtracting = false;
      _isAnalyzing = true;
      _progress = 0.6;
      notifyListeners();

      // Step 2: Analyze with AI
      _detectedMedicines = await _repository.analyzePrescription(_extractedText);
      _progress = 1.0;
      
      _isAnalyzing = false;
      _isProcessing = false;
      notifyListeners();
      
      return true;
    } catch (e) {
      _error = e.toString();
      _isProcessing = false;
      _isExtracting = false;
      _isAnalyzing = false;
      _progress = 0.0;
      notifyListeners();
      return false;
    }
  }

  // Extract Text Only
  Future<bool> extractText(File imageFile) async {
    try {
      _isExtracting = true;
      _error = null;
      notifyListeners();

      _extractedText = await _repository.extractTextFromImage(imageFile);

      _isExtracting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isExtracting = false;
      notifyListeners();
      return false;
    }
  }

  // Analyze Extracted Text
  Future<bool> analyzeText(String text) async {
    try {
      _isAnalyzing = true;
      _error = null;
      notifyListeners();

      _detectedMedicines = await _repository.analyzePrescription(text);

      _isAnalyzing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isAnalyzing = false;
      notifyListeners();
      return false;
    }
  }

  // Update Medicine in List
  void updateMedicine(int index, AIPrescriptionModel medicine) {
    if (index >= 0 && index < _detectedMedicines.length) {
      _detectedMedicines[index] = medicine;
      notifyListeners();
    }
  }

  // Remove Medicine from List
  void removeMedicine(int index) {
    if (index >= 0 && index < _detectedMedicines.length) {
      _detectedMedicines.removeAt(index);
      notifyListeners();
    }
  }

  // Add Medicine to List
  void addMedicine(AIPrescriptionModel medicine) {
    _detectedMedicines.add(medicine);
    notifyListeners();
  }

  // Clear Detected Medicines
  void clearDetectedMedicines() {
    _detectedMedicines.clear();
    _extractedText = '';
    _error = null;
    _progress = 0.0;
    notifyListeners();
  }

  // Validate Medicine Name
  Future<bool> validateMedicineName(String name) async {
    try {
      return await _repository.validateMedicineName(name);
    } catch (e) {
      return false;
    }
  }

  // Check Medicine Interactions
  Future<List<String>> checkInteractions(List<String> medicines) async {
    try {
      return await _repository.checkMedicineInteractions(medicines);
    } catch (e) {
      return [];
    }
  }

  // Clear Error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Reset State
  void reset() {
    _detectedMedicines.clear();
    _extractedText = '';
    _isProcessing = false;
    _isExtracting = false;
    _isAnalyzing = false;
    _error = null;
    _progress = 0.0;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}