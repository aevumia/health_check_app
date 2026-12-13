
class VaccinationRecommendation {
  final String id;
  final String name;
  final String disease;
  final String dose;

  final DateTime? windowStart;
  final DateTime? windowEnd;

  final String status;
  final String message;
  final String applicability;
  final String calculationMode;

  final List<String> conditions;
  final String? notes;

  final bool requiresHistory;
  final bool requiresClinicalReview;

  final String? matchedRecordId;
  final String? source;

  const VaccinationRecommendation({
    required this.id,
    required this.name,
    required this.disease,
    required this.dose,
    this.windowStart,
    this.windowEnd,
    required this.status,
    required this.message,
    required this.applicability,
    required this.calculationMode,
    this.conditions = const [],
    this.notes,
    this.requiresHistory = false,
    this.requiresClinicalReview = false,
    this.matchedRecordId,
    this.source,
  });

  factory VaccinationRecommendation.fromMap(
    Map<String, dynamic> map,
  ) {
    return VaccinationRecommendation(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      disease: map['disease']?.toString() ?? '',
      dose: map['dose']?.toString() ?? '',
      windowStart: _parseDate(map['window_start']),
      windowEnd: _parseDate(map['window_end']),
      status: map['status']?.toString() ?? '',
      message: map['message']?.toString() ?? '',
      applicability: map['applicability']?.toString() ?? '',
      calculationMode:
          map['calculation_mode']?.toString() ?? '',
      conditions: (map['conditions'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      notes: map['notes']?.toString(),
      requiresHistory: map['requires_history'] == true,
      requiresClinicalReview:
          map['requires_clinical_review'] == true,
      matchedRecordId: map['matched_record_id']?.toString(),
      source: map['source']?.toString(),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  factory VaccinationRecommendation.fromJson(
    Map<String, dynamic> json,
  ) {
    return VaccinationRecommendation.fromMap(json);
  }

  bool get isCompleted => status == 'completed';

  bool get isPlanned => status == 'planned';

  bool get requiresHistoryCheck => status == 'history_required';

  bool get requiresReview => status == 'requires_review';

  bool get isUpcoming => status == 'upcoming';

  String get statusLabel {
    switch (status) {
      case 'completed':
        return 'Выполнена';
      case 'planned':
        return 'Запланирована';
      case 'upcoming':
        return 'Предстоит';
      case 'history_required':
        return 'Уточнить историю';
      case 'requires_review':
        return 'Нужна проверка';
      case 'overdue':
        return 'Просрочена';
      default:
        return 'Не определён';
    }
  }
}
