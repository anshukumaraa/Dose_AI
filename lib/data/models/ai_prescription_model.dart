class AIPrescriptionModel {
  final String name;
  final String dosage;
  final String frequency;
  final List<String> times;
  final int durationDays;
  final String type;
  final String? instructions;

  AIPrescriptionModel({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    required this.durationDays,
    required this.type,
    this.instructions,
  });

  // Create from JSON (OpenAI Response)
  factory AIPrescriptionModel.fromJson(Map<String, dynamic> json) {
    return AIPrescriptionModel(
      name: json['name'] as String,
      dosage: json['dosage'] as String? ?? '',
      frequency: json['frequency'] as String? ?? 'everyday',
      times: json['times'] != null
          ? List<String>.from(json['times'])
          : ['09:00'],
      durationDays: json['duration_days'] as int? ?? 7,
      type: json['type'] as String? ?? 'tablet',
      instructions: json['instructions'] as String?,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'times': times,
      'duration_days': durationDays,
      'type': type,
      'instructions': instructions,
    };
  }

  // Convert to MedicineModel
  Map<String, dynamic> toMedicineMap() {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, now.day);
    final endDate = startDate.add(Duration(days: durationDays));

    return {
      'name': name,
      'dosage': dosage,
      'type': type,
      'frequency': frequency,
      'startDate': startDate,
      'endDate': endDate,
      'reminderTimes': times,
      'instructions': instructions,
    };
  }

  // Copy With
  AIPrescriptionModel copyWith({
    String? name,
    String? dosage,
    String? frequency,
    List<String>? times,
    int? durationDays,
    String? type,
    String? instructions,
  }) {
    return AIPrescriptionModel(
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      durationDays: durationDays ?? this.durationDays,
      type: type ?? this.type,
      instructions: instructions ?? this.instructions,
    );
  }

  @override
  String toString() {
    return 'AIPrescriptionModel{name: $name, dosage: $dosage, frequency: $frequency}';
  }
}