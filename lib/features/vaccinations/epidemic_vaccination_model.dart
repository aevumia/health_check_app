
class EpidemicVaccinationResponse {
  final String profileId;
  final DateTime? birthDate;
  final String gender;
  final int total;
  final int potentialTotal;
  final int requiresReviewTotal;
  final bool riskProfileCompleted;
  final bool medicalReviewRequired;
  final List<EpidemicVaccinationIndication> indications;

  const EpidemicVaccinationResponse({
    required this.profileId,
    this.birthDate,
    required this.gender,
    required this.total,
    required this.potentialTotal,
    required this.requiresReviewTotal,
    required this.riskProfileCompleted,
    required this.medicalReviewRequired,
    required this.indications,
  });

  factory EpidemicVaccinationResponse.fromMap(
    Map<String, dynamic> map,
  ) {
    final rawIndications =
        map['indications'] as List<dynamic>? ?? [];

    return EpidemicVaccinationResponse(
      profileId: map['profile_id']?.toString() ?? '',
      birthDate: _parseDate(map['birth_date']),
      gender: map['gender']?.toString() ?? '',
      total: _parseInt(map['total']),
      potentialTotal: _parseInt(map['potential_total']),
      requiresReviewTotal: _parseInt(map['requires_review_total']),
      riskProfileCompleted: map['risk_profile_completed'] == true,
      medicalReviewRequired: map['medical_review_required'] == true,
      indications: rawIndications
          .whereType<Map>()
          .map(
            (item) => EpidemicVaccinationIndication.fromMap(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  factory EpidemicVaccinationResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return EpidemicVaccinationResponse.fromMap(json);
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class EpidemicVaccinationIndication {
  final String id;
  final String name;
  final String disease;
  final List<String> categories;
  final List<String> conditions;
  final String calculationMode;
  final bool requiresHistory;
  final bool requiresClinicalReview;
  final String? notes;
  final String? source;
  final String status;
  final int? age;
  final List<String> matchedFactors;
  final List<String> unknownFactors;
  final bool medicalReviewRequired;

  const EpidemicVaccinationIndication({
    required this.id,
    required this.name,
    required this.disease,
    required this.categories,
    required this.conditions,
    required this.calculationMode,
    required this.requiresHistory,
    required this.requiresClinicalReview,
    this.notes,
    this.source,
    required this.status,
    this.age,
    required this.matchedFactors,
    required this.unknownFactors,
    required this.medicalReviewRequired,
  });

  factory EpidemicVaccinationIndication.fromMap(
    Map<String, dynamic> map,
  ) {
    return EpidemicVaccinationIndication(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      disease: map['disease']?.toString() ?? '',
      categories: _parseStringList(map['categories']),
      conditions: _parseStringList(map['conditions']),
      calculationMode:
          map['calculation_mode']?.toString() ?? '',
      requiresHistory: map['requires_history'] == true,
      requiresClinicalReview:
          map['requires_clinical_review'] == true,
      notes: map['notes']?.toString(),
      source: map['source']?.toString(),
      status: map['status']?.toString() ?? '',
      age: _parseNullableInt(map['age']),
      matchedFactors: _parseStringList(map['matched_factors']),
      unknownFactors: _parseStringList(map['unknown_factors']),
      medicalReviewRequired:
          map['medical_review_required'] == true,
    );
  }

  factory EpidemicVaccinationIndication.fromJson(
    Map<String, dynamic> json,
  ) {
    return EpidemicVaccinationIndication.fromMap(json);
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is! List) return const [];

    return value
        .where((item) => item != null)
        .map((item) => item.toString())
        .toList();
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  bool get isPotential => status == 'potential';

  bool get requiresReview => status == 'requires_review';

  String get statusLabel {
    switch (status) {
      case 'potential':
        return 'Возможное показание';
      case 'requires_review':
        return 'Требуется уточнение';
      default:
        return 'Не определено';
    }
  }
}
