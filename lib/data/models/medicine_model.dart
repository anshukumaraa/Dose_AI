import 'reminder_model.dart';
class MedicineModel {
  final int? id;
  final String name;
  final String dosage;
  final String type;
  final String frequency; // 'everyday', 'specific_days', 'interval'
  final List<int>? specificDays; // For specific_days: [1,2,3,4,5,6,7] (Mon-Sun)
  final int? intervalDays; // For interval: e.g., every 2 days
  final DateTime startDate;
  final DateTime endDate;
  final List<String> reminderTimes; // ['09:00', '21:00']
  final String? instructions;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MedicineModel({
    this.id,
    required this.name,
    required this.dosage,
    required this.type,
    required this.frequency,
    this.specificDays,
    this.intervalDays,
    required this.startDate,
    required this.endDate,
    required this.reminderTimes,
    this.instructions,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'type': type,
      'frequency': frequency,
      'specificDays': specificDays?.join(','),
      'intervalDays': intervalDays,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'reminderTimes': reminderTimes.join(','),
      'instructions': instructions,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  // Create from Map (database)
  factory MedicineModel.fromMap(Map<String, dynamic> map) {
    return MedicineModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      type: map['type'] as String,
      frequency: map['frequency'] as String,
      specificDays: map['specificDays'] != null
          ? (map['specificDays'] as String)
              .split(',')
              .map((e) => int.parse(e))
              .toList()
          : null,
      intervalDays: map['intervalDays'] as int?,
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      reminderTimes: (map['reminderTimes'] as String).split(','),
      instructions: map['instructions'] as String?,
      isActive: map['isActive'] == 1,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }

  // Copy with method
  MedicineModel copyWith({
    int? id,
    String? name,
    String? dosage,
    String? type,
    String? frequency,
    List<int>? specificDays,
    int? intervalDays,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? reminderTimes,
    String? instructions,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      specificDays: specificDays ?? this.specificDays,
      intervalDays: intervalDays ?? this.intervalDays,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      instructions: instructions ?? this.instructions,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Check if medicine should be taken on a specific date
  bool shouldTakeToday(DateTime date) {
    // Check if date is within the medicine period
    if (date.isBefore(startDate) || date.isAfter(endDate)) {
      return false;
    }

    switch (frequency) {
      case 'everyday':
        return true;

      case 'specific_days':
        if (specificDays == null || specificDays!.isEmpty) return false;
        // weekday: 1 = Monday, 7 = Sunday
        return specificDays!.contains(date.weekday);

      case 'interval':
        if (intervalDays == null || intervalDays! < 1) return false;
        final daysSinceStart = date.difference(startDate).inDays;
        return daysSinceStart % intervalDays! == 0;

      default:
        return false;
    }
  }

  // Get reminder times for a specific date
  List<String> getReminderTimesForDate(DateTime date) {
    if (!shouldTakeToday(date)) {
      return [];
    }
    return reminderTimes;
  }

  // Generate reminders for the medicine
  List<ReminderModel> generateReminders() {
    final List<ReminderModel> reminders = [];
    
    DateTime currentDate = startDate;
    
    while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
      // Check if medicine should be taken on this date
      if (shouldTakeToday(currentDate)) {
        // Get reminder times for this date
        final times = getReminderTimesForDate(currentDate);
        
        for (var timeString in times) {
          final timeParts = timeString.split(':');
          final hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          
          final scheduledTime = DateTime(
            currentDate.year,
            currentDate.month,
            currentDate.day,
            hour,
            minute,
          );
          
          // Only create reminders for future times
          if (scheduledTime.isAfter(DateTime.now())) {
            reminders.add(
              ReminderModel(
                medicineId: id!,
                scheduledTime: scheduledTime,
                isTaken: false,
                isSkipped: false,
              ),
            );
          }
        }
      }
      
      currentDate = currentDate.add(const Duration(days: 1));
    }
    
    return reminders;
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'type': type,
      'frequency': frequency,
      'specificDays': specificDays,
      'intervalDays': intervalDays,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'reminderTimes': reminderTimes,
      'instructions': instructions,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    return MedicineModel(
      id: json['id'] as int?,
      name: json['name'] as String,
      dosage: json['dosage'] as String,
      type: json['type'] as String,
      frequency: json['frequency'] as String,
      specificDays: json['specificDays'] != null
          ? List<int>.from(json['specificDays'] as List)
          : null,
      intervalDays: json['intervalDays'] as int?,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      reminderTimes: List<String>.from(json['reminderTimes'] as List),
      instructions: json['instructions'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'MedicineModel(id: $id, name: $name, dosage: $dosage, type: $type, frequency: $frequency)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MedicineModel &&
        other.id == id &&
        other.name == name &&
        other.dosage == dosage &&
        other.type == type &&
        other.frequency == frequency;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        dosage.hashCode ^
        type.hashCode ^
        frequency.hashCode;
  }
}

// Import ReminderModel at the top of the file
