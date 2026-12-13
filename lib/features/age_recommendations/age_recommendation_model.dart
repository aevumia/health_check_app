
class ExistingExamination {
  final String id;
  final String title;
  final String status;
  final DateTime? scheduledDate;
  final DateTime? completedAt;

  const ExistingExamination({
    required this.id,
    required this.title,
    required this.status,
    this.scheduledDate,
    this.completedAt,
  });

  factory ExistingExamination.fromJson(Map<String, dynamic> json) {
    return ExistingExamination(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      scheduledDate: json['scheduled_date'] != null
          ? DateTime.tryParse(json['scheduled_date'].toString())
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'].toString())
          : null,
    );
  }
}

class AgeRecommendation {
  final String id;
  final String title;
  final String category;
  final List<String> components;
  final int ageMin;
  final int? ageMax;
  final String? gender;
  final String recommendationType;
  final String description;
  final List<ExistingExamination> existingExaminations;
  final String completionStatus;

  const AgeRecommendation({
    required this.id,
    required this.title,
    required this.category,
    required this.components,
    required this.ageMin,
    this.ageMax,
    this.gender,
    required this.recommendationType,
    required this.description,
    required this.existingExaminations,
    required this.completionStatus,
  });

  factory AgeRecommendation.fromJson(Map<String, dynamic> json) {
    final existing = json['existing_examinations'] as List? ?? [];
    final components = json['components'] as List? ?? [];

    return AgeRecommendation(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      components: components.map((e) => e.toString()).toList(),
      ageMin: (json['age_min'] as num?)?.toInt() ?? 20,
      ageMax: (json['age_max'] as num?)?.toInt(),
      gender: json['gender']?.toString(),
      recommendationType:
          json['recommendation_type']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      existingExaminations: existing
          .map(
            (e) => ExistingExamination.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      completionStatus:
          json['completion_status']?.toString() ?? 'not_added',
    );
  }
}

class AgeRecommendationResponse {
  final String status;
  final String message;
  final int? age;
  final String? ageGroup;
  final String? gender;
  final bool genderInformationRequired;
  final int recommendationsCount;
  final List<AgeRecommendation> recommendations;
  final String? disclaimer;

  const AgeRecommendationResponse({
    required this.status,
    required this.message,
    this.age,
    this.ageGroup,
    this.gender,
    required this.genderInformationRequired,
    required this.recommendationsCount,
    required this.recommendations,
    this.disclaimer,
  });

  factory AgeRecommendationResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    final items = json['recommendations'] as List? ?? [];

    return AgeRecommendationResponse(
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      age: (json['age'] as num?)?.toInt(),
      ageGroup: json['age_group']?.toString(),
      gender: json['gender']?.toString(),
      genderInformationRequired:
          json['gender_information_required'] as bool? ?? false,
      recommendationsCount:
          (json['recommendations_count'] as num?)?.toInt() ?? 0,
      recommendations: items
          .map(
            (e) => AgeRecommendation.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      disclaimer: json['disclaimer']?.toString(),
    );
  }
}
