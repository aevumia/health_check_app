
import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';

class BmiMeasurement {
  final String id;
  final double weightKg;
  final double heightCm;
  final DateTime date;

  const BmiMeasurement({
    required this.id,
    required this.weightKg,
    required this.heightCm,
    required this.date,
  });

  double get bmi {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  factory BmiMeasurement.fromJson(Map<String, dynamic> json) {
    return BmiMeasurement(
      id: json['id'].toString(),
      weightKg: _parseDouble(json['weight_kg']),
      heightCm: _parseDouble(json['height_cm']),
      date: DateTime.parse(json['measured_at'].toString()).toLocal(),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.parse(value.toString());
  }
}

class BmiMeasurementStore extends ChangeNotifier {
  BmiMeasurementStore._();

  static final BmiMeasurementStore instance =
      BmiMeasurementStore._();

  final List<BmiMeasurement> _measurements = [];

  bool isLoading = false;

  List<BmiMeasurement> get measurements {
    final result = [..._measurements];
    result.sort((a, b) => a.date.compareTo(b.date));
    return List.unmodifiable(result);
  }

  BmiMeasurement? get latest {
    if (_measurements.isEmpty) return null;

    final result = [..._measurements]
      ..sort((a, b) => b.date.compareTo(a.date));

    return result.first;
  }

  Future<void> loadFromBackend(String profileId) async {
    if (profileId.isEmpty) return;

    isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient.instance.get<dynamic>(
        '/profiles/$profileId/bmi',
      );

      final data = response.data;

      if (data is! List) {
        throw const FormatException(
          'Некорректный формат истории ИМТ',
        );
      }

      final loaded = data.map((item) {
        return BmiMeasurement.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      _measurements
        ..clear()
        ..addAll(loaded);

      _measurements.sort(
        (a, b) => a.date.compareTo(b.date),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<BmiMeasurement> addMeasurement({
    required String profileId,
    required double weightKg,
    required double heightCm,
  }) async {
    if (profileId.isEmpty) {
      throw Exception('Не найден ID профиля пользователя');
    }

    if (weightKg <= 0 || heightCm <= 0) {
      throw ArgumentError('Некорректные значения измерения');
    }

    final response = await ApiClient.instance.post<dynamic>(
      '/profiles/$profileId/bmi',
      data: {
        'weight_kg': weightKg,
        'height_cm': heightCm,
        'measured_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    final data = Map<String, dynamic>.from(
      response.data as Map,
    );

    final measurement = BmiMeasurement.fromJson(data);

    _measurements.add(measurement);

    _measurements.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    notifyListeners();

    return measurement;
  }

  List<BmiMeasurement> getMeasurementsForPeriod(
    String period,
  ) {
    final now = DateTime.now();

    final startDate = switch (period) {
      '1 месяц' => DateTime(now.year, now.month - 1, now.day),
      '3 месяца' => DateTime(now.year, now.month - 3, now.day),
      '6 месяцев' => DateTime(now.year, now.month - 6, now.day),
      '1 год' => DateTime(now.year - 1, now.month, now.day),
      _ => DateTime(2000),
    };

    return measurements
        .where((item) => !item.date.isBefore(startDate))
        .toList();
    }

  void replaceMeasurements(List<BmiMeasurement> measurements) {
  _measurements
    ..clear()
    ..addAll(measurements);

  notifyListeners();
}

}
