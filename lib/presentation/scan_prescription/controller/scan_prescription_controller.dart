import 'dart:io';
import '../../../data/models/ai_prescription_model.dart';

class ScanPrescriptionController {
  File? capturedImage;
  List<AIPrescriptionModel> detectedMedicines = [];
  bool isProcessing = false;
  String? error;

  void setCapturedImage(File? image) {
    capturedImage = image;
  }

  void setDetectedMedicines(List<AIPrescriptionModel> medicines) {
    detectedMedicines = medicines;
  }

  void setProcessing(bool processing) {
    isProcessing = processing;
  }

  void setError(String? errorMessage) {
    error = errorMessage;
  }

  void reset() {
    capturedImage = null;
    detectedMedicines.clear();
    isProcessing = false;
    error = null;
  }

  bool get hasImage => capturedImage != null;
  bool get hasMedicines => detectedMedicines.isNotEmpty;
  bool get hasError => error != null;
}