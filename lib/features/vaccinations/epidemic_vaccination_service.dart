
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'epidemic_vaccination_model.dart';

class EpidemicVaccinationService {
  EpidemicVaccinationService._();

  static final EpidemicVaccinationService instance =
      EpidemicVaccinationService._();

  final ApiClient _api = ApiClient.instance;

  Future<EpidemicVaccinationResponse> getIndications(
    String profileId,
  ) async {
    if (profileId.trim().isEmpty) {
      throw Exception('Не найден ID медицинского профиля.');
    }

    try {
      final response = await _api.get<dynamic>(
        '/profiles/$profileId/epidemic-vaccination-indications',
      );

      if (response.data is! Map) {
        throw Exception('Сервер вернул некорректный формат данных.');
      }

      final data = Map<String, dynamic>.from(
        response.data as Map,
      );

      return EpidemicVaccinationResponse.fromMap(data);
    } on DioException catch (error) {
      final detail = error.response?.data is Map
          ? (error.response?.data as Map)['detail']?.toString()
          : null;

      throw Exception(
        detail ??
            'Не удалось загрузить эпидемиологические показания.',
      );
    }
  }
}
