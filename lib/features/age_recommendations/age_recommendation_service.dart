
import '../../core/network/api_client.dart';
import 'age_recommendation_model.dart';

class AgeRecommendationService {
  AgeRecommendationService._();

  static final AgeRecommendationService instance =
      AgeRecommendationService._();

  Future<AgeRecommendationResponse> getRecommendations(
    String profileId,
  ) async {
    final response = await ApiClient.instance.get<Map<String, dynamic>>(
      '/profiles/$profileId/age-recommendations',
    );

    final data = response.data;

    if (data == null) {
      throw Exception('Сервер вернул пустой ответ.');
    }

    return AgeRecommendationResponse.fromJson(data);
  }
}
