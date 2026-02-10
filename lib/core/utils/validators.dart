class Validators {
  Validators._();

  // Validate Medicine Name
  static String? validateMedicineName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter medicine name';
    }
    if (value.trim().length < 2) {
      return 'Medicine name must be at least 2 characters';
    }
    return null;
  }

  // Validate Dosage
  static String? validateDosage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter dosage';
    }
    return null;
  }

  // Validate Date Range (removed - handle inline instead)
  // This was causing the null check error
}