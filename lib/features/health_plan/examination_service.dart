
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'add_examination_screen.dart';

class ExaminationService {
  ExaminationService._();

  static final ExaminationService instance =
      ExaminationService._();

  /// Получение ID основного профиля пользователя.
  Future<String> _getSelfProfileId() async {
    final response = await ApiClient.instance.get<dynamic>(
      '/profiles',
    );

    final data = response.data;

    if (data is! List) {
      throw Exception(
        'Не удалось получить список профилей пользователя.',
      );
    }

    final selfProfiles = data.where(
      (profile) =>
          profile is Map &&
          profile['profile_type'] == 'self',
    );

    if (selfProfiles.isEmpty) {
      throw Exception(
        'Основной профиль пользователя не найден.',
      );
    }

    final profileId = selfProfiles.first['id'];

    if (profileId == null || profileId.toString().isEmpty) {
      throw Exception(
        'Не удалось определить ID основного профиля.',
      );
    }

    return profileId.toString();
  }

  /// Загрузка всех обследований с сервера.
  Future<List<Map<String, dynamic>>> getExaminations() async {
    try {
      final profileId = await _getSelfProfileId();

      final response = await ApiClient.instance.get<dynamic>(
        '/profiles/$profileId/examinations',
      );

      final data = response.data;

      if (data is! List) {
        throw Exception(
          'Сервер вернул некорректный список обследований.',
        );
      }

      return data
          .whereType<Map>()
          .map(
            (item) => Map<String, dynamic>.from(item),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Не удалось загрузить обследования.',
        ),
      );
    }
  }

  /// Создание обследования на сервере.
  Future<Map<String, dynamic>> createExamination(
    AddExaminationResult examination,
  ) async {
    try {
      final profileId = await _getSelfProfileId();

      final response =
          await ApiClient.instance.post<Map<String, dynamic>>(
        '/profiles/$profileId/examinations',
        data: {
          'title': examination.title.trim(),
          'category': examination.category,
          'scheduled_date': _formatDate(examination.date),
          'status': _convertStatus(examination.status),
          'doctor': _nullableText(examination.doctor),
          'clinic': _nullableText(examination.clinic),
          'notes': _nullableText(examination.notes),
        },
      );

      final data = response.data;

      if (data == null) {
        throw Exception(
          'Сервер не вернул сохранённое обследование.',
        );
      }

      return data;
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Не удалось сохранить обследование.',
        ),
      );
    }
  }

  /// Обновление существующего обследования на сервере.
  Future<Map<String, dynamic>> updateExamination({
    required String examinationId,
    required String title,
    required String category,
    required DateTime date,
    required String status,
    required String doctor,
    required String clinic,
    required String notes,
  }) async {
    try {
      final profileId = await _getSelfProfileId();

      final response =
          await ApiClient.instance.patch<Map<String, dynamic>>(
        '/profiles/$profileId/examinations/$examinationId',
        data: {
          'title': title.trim(),
          'category': category.trim(),
          'scheduled_date': _formatDate(date),
          'status': _convertStatus(status),
          'doctor': _nullableText(doctor),
          'clinic': _nullableText(clinic),
          'notes': _nullableText(notes),
        },
      );

      final data = response.data;

      if (data == null) {
        throw Exception(
          'Сервер не вернул обновлённое обследование.',
        );
      }

      return data;
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Не удалось обновить обследование.',
        ),
      );
    }
  }

  /// Удаление обследования с сервера.
  Future<void> deleteExamination(
    String examinationId,
  ) async {
    try {
      final profileId = await _getSelfProfileId();

      await ApiClient.instance.delete<dynamic>(
        '/profiles/$profileId/examinations/$examinationId',
      );
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Не удалось удалить обследование.',
        ),
      );
    }
  }

  /// Форматирование даты для backend.
  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Преобразование пустой строки в null.
  String? _nullableText(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Преобразование статуса Flutter в статус backend.
  String _convertStatus(String status) {
    switch (status) {
      case 'Выполнено':
        return 'completed';
      case 'Просрочено':
        return 'overdue';
      default:
        return 'planned';
    }
  }

  /// Формирование понятного сообщения об ошибке.
  String _getErrorMessage(
    DioException error,
    String defaultMessage,
  ) {
    final responseData = error.response?.data;
    final statusCode = error.response?.statusCode;

    if (responseData is Map &&
        responseData['detail'] != null) {
      return responseData['detail'].toString();
    }

    switch (statusCode) {
      case 401:
        return 'Сессия истекла. Войдите в приложение снова.';
      case 403:
        return 'Недостаточно прав для доступа к профилю.';
      case 404:
        return 'Профиль или обследование не найдены.';
      case 422:
        return 'Сервер не смог обработать запрос.';
      default:
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.connectionError) {
          return 'Нет соединения с сервером.';
        }

        return defaultMessage;
    }
  }
}
