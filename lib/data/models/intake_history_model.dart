class IntakeHistoryModel {
  final int? id;
  final int medicineId;
  final int? reminderId;
  final DateTime scheduledTime;
  final DateTime? actualTime; // Made nullable
  final bool wasTaken;
  final String? notes;
  final DateTime? createdAt;

  IntakeHistoryModel({
    this.id,
    required this.medicineId,
    this.reminderId,
    required this.scheduledTime,
    this.actualTime, // Can be null when skipped
    required this.wasTaken,
    this.notes,
    this.createdAt,
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'reminderId': reminderId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'actualTime': actualTime?.toIso8601String(),
      'wasTaken': wasTaken ? 1 : 0,
      'notes': notes,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  // Create from Map (database)
  factory IntakeHistoryModel.fromMap(Map<String, dynamic> map) {
    return IntakeHistoryModel(
      id: map['id'] as int?,
      medicineId: map['medicineId'] as int,
      reminderId: map['reminderId'] as int?,
      scheduledTime: DateTime.parse(map['scheduledTime'] as String),
      actualTime: map['actualTime'] != null
          ? DateTime.parse(map['actualTime'] as String)
          : null,
      wasTaken: map['wasTaken'] == 1,
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : null,
    );
  }

  // Copy with method
  IntakeHistoryModel copyWith({
    int? id,
    int? medicineId,
    int? reminderId,
    DateTime? scheduledTime,
    DateTime? actualTime,
    bool? wasTaken,
    String? notes,
    DateTime? createdAt,
  }) {
    return IntakeHistoryModel(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      reminderId: reminderId ?? this.reminderId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      actualTime: actualTime ?? this.actualTime,
      wasTaken: wasTaken ?? this.wasTaken,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'reminderId': reminderId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'actualTime': actualTime?.toIso8601String(),
      'wasTaken': wasTaken,
      'notes': notes,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory IntakeHistoryModel.fromJson(Map<String, dynamic> json) {
    return IntakeHistoryModel(
      id: json['id'] as int?,
      medicineId: json['medicineId'] as int,
      reminderId: json['reminderId'] as int?,
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      actualTime: json['actualTime'] != null
          ? DateTime.parse(json['actualTime'] as String)
          : null,
      wasTaken: json['wasTaken'] as bool,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'IntakeHistoryModel(id: $id, medicineId: $medicineId, scheduledTime: $scheduledTime, wasTaken: $wasTaken)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is IntakeHistoryModel &&
        other.id == id &&
        other.medicineId == medicineId &&
        other.reminderId == reminderId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ medicineId.hashCode ^ reminderId.hashCode;
  }
}