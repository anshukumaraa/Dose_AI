class ReminderModel {
  final int? id;
  final int medicineId;
  final DateTime scheduledTime;
  final bool isTaken;
  final bool isSkipped;
  final DateTime? takenAt;
  final String? notes;
  final DateTime createdAt;

  ReminderModel({
    this.id,
    required this.medicineId,
    required this.scheduledTime,
    this.isTaken = false,
    this.isSkipped = false,
    this.takenAt,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to Map for Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'isTaken': isTaken ? 1 : 0,
      'isSkipped': isSkipped ? 1 : 0,
      'takenAt': takenAt?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from Map
  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'] as int?,
      medicineId: map['medicineId'] as int,
      scheduledTime: DateTime.parse(map['scheduledTime'] as String),
      isTaken: (map['isTaken'] as int) == 1,
      isSkipped: (map['isSkipped'] as int) == 1,
      takenAt: map['takenAt'] != null
          ? DateTime.parse(map['takenAt'] as String)
          : null,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'isTaken': isTaken,
      'isSkipped': isSkipped,
      'takenAt': takenAt?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as int?,
      medicineId: json['medicineId'] as int,
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      isTaken: json['isTaken'] as bool,
      isSkipped: json['isSkipped'] as bool,
      takenAt: json['takenAt'] != null
          ? DateTime.parse(json['takenAt'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Copy With
  ReminderModel copyWith({
    int? id,
    int? medicineId,
    DateTime? scheduledTime,
    bool? isTaken,
    bool? isSkipped,
    DateTime? takenAt,
    String? notes,
    DateTime? createdAt,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      isTaken: isTaken ?? this.isTaken,
      isSkipped: isSkipped ?? this.isSkipped,
      takenAt: takenAt ?? this.takenAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Check if reminder is overdue
  bool get isOverdue {
    return !isTaken && !isSkipped && scheduledTime.isBefore(DateTime.now());
  }

  // Check if reminder is upcoming
  bool get isUpcoming {
    return !isTaken && !isSkipped && scheduledTime.isAfter(DateTime.now());
  }

  // Get status
  String get status {
    if (isTaken) return 'Taken';
    if (isSkipped) return 'Skipped';
    if (isOverdue) return 'Missed';
    return 'Scheduled';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ReminderModel{id: $id, medicineId: $medicineId, scheduledTime: $scheduledTime, status: $status}';
  }
}