
class HealthMetric {
  final String id;
  final String name;
  final String unit;

  /// Для совместимости со старым интерфейсом.
  /// Backend хранит референсные значения отдельно у каждого результата.
  final String referenceRange;

  final List<MetricResult> results;

  const HealthMetric({
    required this.id,
    required this.name,
    required this.unit,
    this.referenceRange = '',
    this.results = const [],
  });

  HealthMetric copyWith({
    String? id,
    String? name,
    String? unit,
    String? referenceRange,
    List<MetricResult>? results,
  }) {
    return HealthMetric(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      referenceRange: referenceRange ?? this.referenceRange,
      results: results ?? this.results,
    );
  }
}

class MetricResult {
  final String id;
  final String metricName;
  final String unit;
  final double value;
  final DateTime date;
  final String referenceRange;
  final String laboratory;
  final String notes;

  const MetricResult({
    required this.id,
    required this.metricName,
    required this.unit,
    required this.value,
    required this.date,
    this.referenceRange = '',
    this.laboratory = '',
    this.notes = '',
  });

  MetricResult copyWith({
    String? id,
    String? metricName,
    String? unit,
    double? value,
    DateTime? date,
    String? referenceRange,
    String? laboratory,
    String? notes,
  }) {
    return MetricResult(
      id: id ?? this.id,
      metricName: metricName ?? this.metricName,
      unit: unit ?? this.unit,
      value: value ?? this.value,
      date: date ?? this.date,
      referenceRange: referenceRange ?? this.referenceRange,
      laboratory: laboratory ?? this.laboratory,
      notes: notes ?? this.notes,
    );
  }
}
