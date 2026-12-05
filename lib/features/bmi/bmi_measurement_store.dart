
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';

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
}

class BmiMeasurementStore extends ChangeNotifier {
  BmiMeasurementStore._();

  static final BmiMeasurementStore instance =
      BmiMeasurementStore._();

  final List<BmiMeasurement> _measurements = [];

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

  void initializeFromProfile(AppUser user) {
    if (_measurements.isNotEmpty) return;

    final weight = user.weightKg;
    final height = user.heightCm;

    if (weight == null ||
        height == null ||
        weight <= 0 ||
        height <= 0) {
      return;
    }

    _measurements.add(
      BmiMeasurement(
        id: 'initial_${DateTime.now().microsecondsSinceEpoch}',
        weightKg: weight,
        heightCm: height,
        date: DateTime.now(),
      ),
    );
  }

  void addMeasurement({
    required double weightKg,
    required double heightCm,
    DateTime? date,
  }) {
    if (weightKg <= 0 || heightCm <= 0) return;

    _measurements.add(
      BmiMeasurement(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        weightKg: weightKg,
        heightCm: heightCm,
        date: date ?? DateTime.now(),
      ),
    );

    notifyListeners();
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
}
