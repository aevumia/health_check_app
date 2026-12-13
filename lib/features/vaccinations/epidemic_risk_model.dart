
class EpidemicRiskProfile {
  final String id;
  final String profileId;
  final String? region;
  final Map<String, dynamic> answers;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EpidemicRiskProfile({
    required this.id,
    required this.profileId,
    this.region,
    required this.answers,
    this.createdAt,
    this.updatedAt,
  });

  /// Пустая анкета для нового профиля.
  factory EpidemicRiskProfile.empty({
    required String profileId,
  }) {
    return EpidemicRiskProfile(
      id: '',
      profileId: profileId,
      region: null,
      answers: {
        'occupational': {
          'professions': <String>[],
          'activities': <String>[],
        },
        'travel': {
          'planned': false,
          'destinations': <Map<String, dynamic>>[],
        },
        'regional_exposure': {
          'outdoor_activities': <String>[],
          'animal_contacts': <String>[],
        },
        'contacts': {
          'diseases': <String>[],
          'exposure_confirmed': false,
        },
        'medical_risk_factors': <String>[],
        'history': {
          'past_infections': <String>[],
          'known_vaccinations': <String>[],
          'vaccination_history_unknown': false,
        },
      },
    );
  }

  factory EpidemicRiskProfile.fromMap(
    Map<String, dynamic> map,
  ) {
    final rawAnswers = map['answers'];

    return EpidemicRiskProfile(
      id: map['id']?.toString() ?? '',
      profileId: map['profile_id']?.toString() ?? '',
      region: map['region']?.toString(),
      answers: rawAnswers is Map
          ? Map<String, dynamic>.from(rawAnswers)
          : <String, dynamic>{},
      createdAt: _parseDate(map['created_at']),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  factory EpidemicRiskProfile.fromJson(
    Map<String, dynamic> json,
  ) {
    return EpidemicRiskProfile.fromMap(json);
  }

  /// Данные для создания или полного обновления анкеты.
  Map<String, dynamic> toMap() {
    return {
      'region': region,
      'answers': answers,
    };
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  EpidemicRiskProfile copyWith({
    String? region,
    Map<String, dynamic>? answers,
  }) {
    return EpidemicRiskProfile(
      id: id,
      profileId: profileId,
      region: region ?? this.region,
      answers: answers ?? this.answers,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
