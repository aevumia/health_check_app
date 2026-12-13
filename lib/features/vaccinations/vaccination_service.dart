
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'vaccination_model.dart';

class VaccinationService {
  VaccinationService._();

  static final VaccinationService instance =
      VaccinationService._();

  final ApiClient _api = ApiClient.instance;

  /// Получение всех прививок медицинского профиля.
  Future<List<Vaccination>> getVaccinations(
    String profileId,
  ) async {
    if (profileId.trim().isEmpty) {
      throw Exception('Не указан медицинский профиль.');
    }

    try {
      final response = await _api.get<dynamic>(
        '/profiles/$profileId/vaccinations',
      );

      final data = response.data;

      if (data is! List) {
        throw Exception(
          'Сервер вернул некорректный список прививок.',
        );
      }

      return data
          .whereType<Map<String, dynamic>>()
          .map(Vaccination.fromJson)
          .toList();
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  /// Получение одной записи о вакцинации.
  Future<Vaccination> getVaccination(
    String profileId,
    String vaccinationId,
  ) async {
    try {
      final response = await _api.get<dynamic>(
        '/profiles/$profileId/vaccinations/$vaccinationId',
      );

      if (response.data is! Map<String, dynamic>) {
        throw Exception(
          'Сервер вернул некорректную запись о вакцинации.',
        );
      }

      return Vaccination.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  /// Добавление новой прививки.
  Future<Vaccination> createVaccination(
    Vaccination vaccination,
  ) async {
    if (vaccination.profileId.trim().isEmpty) {
      throw Exception('Не указан медицинский профиль.');
    }

    try {
      final response = await _api.post<dynamic>(
        '/profiles/${vaccination.profileId}/vaccinations',
        data: vaccination.toCreateJson(),
      );

      if (response.data is! Map<String, dynamic>) {
        throw Exception(
          'Сервер вернул некорректный ответ при создании прививки.',
        );
      }

      return Vaccination.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  /// Изменение существующей прививки.
  Future<Vaccination> updateVaccination(
    Vaccination vaccination,
  ) async {
    if (vaccination.profileId.trim().isEmpty ||
        vaccination.id.trim().isEmpty) {
      throw Exception(
        'Не указан профиль или идентификатор прививки.',
      );
    }

    try {
      final response = await _api.patch<dynamic>(
        '/profiles/${vaccination.profileId}/vaccinations/${vaccination.id}',
        data: vaccination.toUpdateJson(),
      );

      if (response.data is! Map<String, dynamic>) {
        throw Exception(
          'Сервер вернул некорректный ответ при изменении прививки.',
        );
      }

      return Vaccination.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  /// Удаление прививки.
  Future<void> deleteVaccination(
    String profileId,
    String vaccinationId,
  ) async {
    if (profileId.trim().isEmpty ||
        vaccinationId.trim().isEmpty) {
      throw Exception(
        'Не указан профиль или идентификатор прививки.',
      );
    }

    try {
      await _api.delete(
        '/profiles/$profileId/vaccinations/$vaccinationId',
      );
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  String _getErrorMessage(DioException error) {
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final detail = data['detail'];

      if (detail is String && detail.isNotEmpty) {
        return detail;
      }
    }

    if (error.response?.statusCode == 401) {
      return 'Необходима повторная авторизация.';
    }

    if (error.response?.statusCode == 403) {
      return 'Недостаточно прав для выполнения операции.';
    }

    if (error.response?.statusCode == 404) {
      return 'Запись или медицинский профиль не найдены.';
    }

    if (error.response?.statusCode == 422) {
      return 'Проверьте правильность заполненных данных.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Не удалось подключиться к серверу.';
    }

    return error.message ?? 'Ошибка при работе с вакцинацией.';
  }
}
