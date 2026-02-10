class AppStrings {
  AppStrings._();

  // App Info
  static const String appName = 'Dose';
  static const String appTagline = 'Never miss a dose again';

  // Screen Titles
  static const String home = 'Home';
  static const String addMedicine = 'Add Medicine';
  static const String editMedicine = 'Edit Medicine';
  static const String scanPrescription = 'Scan Prescription';
  static const String reminders = 'Reminders';
  static const String history = 'History';
  static const String settings = 'Settings';
  static const String about = 'About';
  static const String version = 'Version';

  // Medicine Form
  static const String medicineName = 'Medicine Name';
  static const String medicineNameHint = 'e.g., Paracetamol';
  static const String dosage = 'Dosage';
  static const String dosageHint = 'e.g., 500mg, 2 tablets';
  static const String medicineType = 'Medicine Type';
  static const String frequency = 'Frequency';
  static const String duration = 'Duration';
  static const String startDate = 'Start Date';
  static const String endDate = 'End Date';
  static const String reminderTimes = 'Reminder Times';
  static const String addTime = 'Add Time';
  static const String addAtLeastOneTime = 'Please add at least one reminder time';
  static const String instructions = 'Instructions';

  // Medicine Types
  static const String tablet = 'Tablet';
  static const String capsule = 'Capsule';
  static const String syrup = 'Syrup';
  static const String injection = 'Injection';
  static const String drops = 'Drops';
  static const String others = 'Others';

  // Frequency
  static const String everyday = 'Everyday';
  static const String specificDays = 'Specific Days';
  static const String intervalDays = 'Every N Days';

  // Week Days
  static const List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  // Actions
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String editDetails = 'Edit Details';
  static const String remove = 'Remove';
  static const String confirm = 'Confirm';
  static const String tryAgain = 'Try Again';
  static const String goBack = 'Go Back';
  static const String takePhoto = 'Take Photo';
  static const String retake = 'Retake';
  static const String confirmAndSave = 'Confirm and Save';

  // Messages
  static const String medicineAdded = 'Medicine added successfully';
  static const String medicineUpdated = 'Medicine updated successfully';
  static const String medicineDeleted = 'Medicine deleted successfully';
  static const String deleteMedicineTitle = 'Delete Medicine?';
  static const String deleteMedicineMessage = 'Are you sure you want to delete this medicine? All reminders will be cancelled.';
  static const String noMedicinesDetected = 'No medicines detected in the prescription. Please try again.';
  static const String medicinesDetected = 'medicines detected';
  static const String reviewMedicines = 'Review Medicines';
  static const String processing = 'Processing...';
  static const String extractingText = 'Extracting text from image...';
  static const String analyzingPrescription = 'Analyzing prescription...';
  static const String errorOccurred = 'An error occurred';
  static const String endDateBeforeStart = 'End date must be after start date';

  // Empty States
  static const String noReminders = 'No Reminders';
  static const String noHistory = 'No History';
  static const String medicationBreak = 'Taking a break today?';
  static const String noMedicationsToday = 'No medications for today';
  static const String addFirstMedicine = 'Add your first medicine to get started';

  // Settings
  static const String notifications = 'Notifications';
  static const String darkMode = 'Dark Mode';
  static const String adherenceRate = 'Adherence Rate';
}