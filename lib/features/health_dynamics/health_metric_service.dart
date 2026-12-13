
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'health_metric_model.dart';

class HealthMetricService {
  HealthMetricService({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  /// Получить ID собственного профиля пользователя.
  Future<String> getSelfProfileId() async {
    final response = await _api.get('/profiles');

    final data = response.data;

    if (data is! List) {
      throw Exception('Некорректный ответ при получении профилей');
    }

    for (final item in data) {
      if (item is Map &&
          item['profile_type']?.toString() == 'self') {
        final id = item['id']?.toString();

        if (id != null && id.isNotEmpty) {
          return id;
        }
      }
    }

    throw Exception('Собственный профиль не найден');
  }

  /// Получить все показатели здоровья профиля.
  Future<List<HealthMetric>> getMetrics(
    String profileId,
  ) async {
    final response = await _api.get(
      '/profiles/$profileId/metrics',
    );

    final data = response.data;

    if (data is! List) {
      throw Exception('Некорректный ответ при получении показателей');
    }

    return data
        .whereType<Map>()
        .map(
          (item) => _parseMetric(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  /// Создать новый показатель.
  Future<HealthMetric> createMetric({
    required String profileId,
    required String name,
    required String unit,
  }) async {
    final response = await _api.post(
      '/profiles/$profileId/metrics',
      data: {
        'name': name.trim(),
        'unit': unit.trim(),
      },
    );

    return _parseMetric(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  /// Найти существующий показатель или создать новый.
  ///
  /// Уникальность определяется сочетанием названия и единицы измерения.
  Future<HealthMetric> getOrCreateMetric({
    required String profileId,
    required String name,
    required String unit,
  }) async {
    final normalizedName = _normalize(name);
    final normalizedUnit = _normalize(unit);

    var metrics = await getMetrics(profileId);

    for (final metric in metrics) {
      if (_normalize(metric.name) == normalizedName &&
          _normalize(metric.unit) == normalizedUnit) {
        return metric;
      }
    }

    try {
      return await createMetric(
        profileId: profileId,
        name: name,
        unit: unit,
      );
    } on DioException catch (error) {
      // Возможна ситуация, когда такой показатель создался
      // параллельно в другом запросе.
      if (error.response?.statusCode != 409) {
        rethrow;
      }

      metrics = await getMetrics(profileId);

      for (final metric in metrics) {
        if (_normalize(metric.name) == normalizedName &&
            _normalize(metric.unit) == normalizedUnit) {
          return metric;
        }
      }

      rethrow;
    }
  }

  /// Добавить результат измерения.
  Future<MetricResult> addMetricResult({
    required String profileId,
    required String metricId,
    required double value,
    required DateTime measuredAt,
    String? referenceRange,
    String? laboratory,
    String? notes,
  }) async {
    final response = await _api.post(
      '/profiles/$profileId/metrics/$metricId/results',
      data: {
        'value': value,
        'reference_range': _nullableText(referenceRange),
        'laboratory': _nullableText(laboratory),
        'measured_at': measuredAt.toUtc().toIso8601String(),
        'notes': _nullableText(notes),
      },
    );

    return _parseResult(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  /// Получить результаты конкретного показателя.
  Future<List<MetricResult>> getMetricResults({
    required String profileId,
    required String metricId,
  }) async {
    final response = await _api.get(
      '/profiles/$profileId/metrics/$metricId/results',
    );

    final data = response.data;

    if (data is! List) {
      throw Exception('Некорректный ответ при получении результатов');
    }

    return data
        .whereType<Map>()
        .map(
          (item) => _parseResult(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  /// Получить историю показателя.
  Future<Map<String, dynamic>> getMetricHistory({
    required String profileId,
    required String metricId,
  }) async {
    final response = await _api.get(
      '/profiles/$profileId/metrics/$metricId/history',
    );

    if (response.data is! Map) {
      throw Exception('Некорректный ответ при получении истории');
    }

    return Map<String, dynamic>.from(response.data as Map);
  }

  HealthMetric _parseMetric(Map<String, dynamic> json) {
    return HealthMetric(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      referenceRange: '',
      results: const [],
    );
  }

  MetricResult _parseResult(Map<String, dynamic> json) {
  return MetricResult(
    id: json['id'].toString(),
    metricName: '',
    unit: '',
    value: _parseDouble(json['value']),
    date: DateTime.parse(
      json['measured_at'].toString(),
    ).toLocal(),
    referenceRange:
        json['reference_range']?.toString() ?? '',
    laboratory: json['laboratory']?.toString() ?? '',
    notes: json['notes']?.toString() ?? '',
  );
}

  double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.parse(value.toString());
  }

  String _normalize(String value) {
    return value.trim().toLowerCase().replaceAll(
          RegExp(r'\s+'),
          ' ',
        );
  }

  String? _nullableText(String? value) {
    final normalized = value?.trim();

    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return normalized;
  }
}
