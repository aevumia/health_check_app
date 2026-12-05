class HealthMetric {
  final String id;
  final String name;
  final String unit;
  final String referenceRange;
  final List<MetricResult> results;

  const HealthMetric({
    required this.id,
    required this.name,
    required this.unit,
    required this.referenceRange,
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
  final String laboratory;
  final String notes;

  const MetricResult({
    required this.id,
    required this.metricName,
    required this.unit,
    required this.value,
    required this.date,
    this.laboratory = '',
    this.notes = '',
  });
}