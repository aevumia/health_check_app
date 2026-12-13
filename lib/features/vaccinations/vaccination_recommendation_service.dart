
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'vaccination_recommendation_model.dart';

class VaccinationRecommendationService {
  VaccinationRecommendationService._();

  static final VaccinationRecommendationService instance =
      VaccinationRecommendationService._();

  final ApiClient _api = ApiClient.instance;

  Future<List<VaccinationRecommendation>> getRecommendations(
    String profileId,
  ) async {
    if (profileId.trim().isEmpty) {
      throw Exception('Не найден ID медицинского профиля.');
    }

    try {
      final response = await _api.get<dynamic>(
        '/profiles/$profileId/vaccination-recommendations',
      );

      final data = Map<String, dynamic>.from(
        response.data as Map,
      );

      final recommendations =
          data['recommendations'] as List<dynamic>? ?? [];

      return recommendations
          .map(
            (item) => VaccinationRecommendation.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on DioException catch (error) {
      final detail = error.response?.data is Map
          ? (error.response?.data as Map)['detail']?.toString()
          : null;

      throw Exception(
        detail ?? 'Не удалось загрузить рекомендации по вакцинации.',
      );
    }
  }
}
