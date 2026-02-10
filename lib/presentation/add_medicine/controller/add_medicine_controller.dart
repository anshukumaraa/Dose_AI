import 'package:flutter/material.dart';
import '../../../data/models/medicine_model.dart';
import '../../../core/utils/date_time_utils.dart';

class AddMedicineController {
  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();

  // Medicine properties
  String medicineType = 'Tablet';
  String frequency = 'everyday';
  List<int>? specificDays;
  int? intervalDays;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 7));
  List<DateTime> reminderTimes = [];

  // Initialize from existing medicine (for edit mode)
  void initializeFromMedicine(MedicineModel medicine) {
    nameController.text = medicine.name;
    dosageController.text = medicine.dosage;
    instructionsController.text = medicine.instructions ?? '';
    medicineType = medicine.type;
    frequency = medicine.frequency;
    specificDays = medicine.specificDays;
    intervalDays = medicine.intervalDays;
    startDate = medicine.startDate;
    endDate = medicine.endDate;
    
    // Convert reminder time strings to DateTime objects
    reminderTimes = medicine.reminderTimes.map((timeStr) {
      final parts = timeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
        hour,
        minute,
      );
    }).toList();
  }

  // Convert to MedicineModel
  MedicineModel toMedicineModel({int? existingId}) {
    // Convert DateTime to time strings
    final timeStrings = reminderTimes.map((time) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }).toList();

    return MedicineModel(
      id: existingId,
      name: nameController.text.trim(),
      dosage: dosageController.text.trim(),
      type: medicineType,
      frequency: frequency,
      specificDays: specificDays,
      intervalDays: intervalDays,
      startDate: startDate,
      endDate: endDate,
      reminderTimes: timeStrings,
      instructions: instructionsController.text.trim().isEmpty
          ? null
          : instructionsController.text.trim(),
      isActive: true,
    );
  }

  // Get formatted dates
  String getFormattedStartDate() {
    return DateTimeUtils.formatDate(startDate);
  }

  String getFormattedEndDate() {
    return DateTimeUtils.formatDate(endDate);
  }

  // Dispose controllers
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    instructionsController.dispose();
  }
}