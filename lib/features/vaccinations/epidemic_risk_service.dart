
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'epidemic_risk_model.dart';

class EpidemicRiskService {
  EpidemicRiskService._();

  static final EpidemicRiskService instance =
      EpidemicRiskService._();

  final ApiClient _api = ApiClient.instance;

  /// Получение сохранённой анкеты.
  ///
  /// Если анкета ещё не создана (404), возвращаем пустую.
  Future<EpidemicRiskProfile> getProfile(
    String profileId,
  ) async {
    _validateProfileId(profileId);

    try {
      final response = await _api.get<dynamic>(
        '/profiles/$profileId/epidemic-risk',
      );

      if (response.data is! Map) {
        throw Exception(
          'Сервер вернул некорректный формат анкеты.',
        );
      }

      return EpidemicRiskProfile.fromMap(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return EpidemicRiskProfile.empty(
          profileId: profileId,
        );
      }

      throw Exception(_extractError(
        error,
        'Не удалось загрузить анкету эпидемиологических рисков.',
      ));
    }
  }

  /// Создание или полное обновление анкеты.
  Future<EpidemicRiskProfile> saveProfile(
    EpidemicRiskProfile profile,
  ) async {
    _validateProfileId(profile.profileId);

    try {
      final response = await _api.put<dynamic>(
        '/profiles/${profile.profileId}/epidemic-risk',
        data: profile.toMap(),
      );

      if (response.data is! Map) {
        throw Exception(
          'Сервер вернул некорректный формат сохранённой анкеты.',
        );
      }

      return EpidemicRiskProfile.fromMap(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw Exception(_extractError(
        error,
        'Не удалось сохранить анкету эпидемиологических рисков.',
      ));
    }
  }

  void _validateProfileId(String profileId) {
    if (profileId.trim().isEmpty) {
      throw Exception(
        'Не найден ID медицинского профиля.',
      );
    }
  }

  String _extractError(
    DioException error,
    String fallback,
  ) {
    final data = error.response?.data;

    if (data is Map && data['detail'] != null) {
      return data['detail'].toString();
    }

    return fallback;
  }
}
