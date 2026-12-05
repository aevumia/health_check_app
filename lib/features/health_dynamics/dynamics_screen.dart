import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'add_result_screen.dart';
import 'health_metric_model.dart';
import 'metric_details_screen.dart';

class DynamicsScreen extends StatefulWidget {
  const DynamicsScreen({super.key});

  @override
  State<DynamicsScreen> createState() => _DynamicsScreenState();
}

class _DynamicsScreenState extends State<DynamicsScreen> {
  String selectedPeriod = '6 месяцев';

  final List<String> periods = [
    '1 месяц',
    '3 месяца',
    '6 месяцев',
    '1 год',
  ];

  late List<_Metric> metrics;

  @override
  void initState() {
    super.initState();
    metrics = _createDemoMetrics();
  }

  List<_Metric> _createDemoMetrics() {
    final now = DateTime.now();

    List<MetricResult> createResults(
      String name,
      String unit,
      List<double> values,
    ) {
      return List.generate(values.length, (index) {
        final monthsAgo = values.length - index - 1;

        return MetricResult(
          id: '${name.hashCode}_$index',
          metricName: name,
          unit: unit,
          value: values[index],
          date: DateTime(
            now.year,
            now.month - monthsAgo,
            1,
          ),
          laboratory: 'Демонстрационные данные',
        );
      });
    }

    return [
      _Metric(
        title: 'Вес',
        unit: 'кг',
        icon: Icons.monitor_weight_outlined,
        color: const Color(0xFF6594C7),
        results: createResults(
          'Вес',
          'кг',
          [67, 66, 66.5, 65.2, 65, 64.2],
        ),
        referenceRange: 'Не задан',
      ),
      _Metric(
        title: 'Артериальное давление',
        unit: 'мм рт. ст.',
        displayValue: '120/80',
        icon: Icons.favorite_outline,
        color: const Color(0xFFD96B6B),
        results: createResults(
          'Артериальное давление',
          'мм рт. ст.',
          [125, 122, 124, 118, 121, 120],
        ),
        referenceRange: 'Смотрите индивидуальные рекомендации врача',
      ),
      _Metric(
        title: 'Пульс',
        unit: 'уд/мин',
        icon: Icons.monitor_heart_outlined,
        color: const Color(0xFF247C69),
        results: createResults(
          'Пульс',
          'уд/мин',
          [78, 75, 76, 73, 70, 72],
        ),
        referenceRange: 'Не задан',
      ),
      _Metric(
        title: 'Сон',
        unit: 'часов',
        icon: Icons.nightlight_outlined,
        color: const Color(0xFF9B83C7),
        results: createResults(
          'Сон',
          'часов',
          [6, 6.5, 7, 7.2, 7, 7.5],
        ),
        referenceRange: 'Не задан',
      ),
    ];
  }

  int get totalResults {
    return metrics.fold(
      0,
      (total, metric) => total + metric.results.length,
    );
  }

  Future<void> _addResult({_Metric? metric}) async {
    final result = await Navigator.push<MetricResult>(
      context,
      MaterialPageRoute(
        builder: (_) => AddResultScreen(
          initialMetricName: metric?.title,
          initialUnit: metric?.unit,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      final existingIndex = metrics.indexWhere(
        (item) =>
            item.title.toLowerCase() ==
            result.metricName.toLowerCase(),
      );

      if (existingIndex >= 0) {
        final existing = metrics[existingIndex];

        existing.results.add(result);
        existing.displayValue = null;
        existing.change = 'Последнее измерение';
      } else {
        metrics.add(
          _Metric(
            title: result.metricName,
            unit: result.unit,
            icon: Icons.science_outlined,
            color: const Color(0xFF6594C7),
            results: [result],
            referenceRange: 'Не задан',
            change: 'Новый показатель',
          ),
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Результат «${result.metricName}» добавлен',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openMetricDetails(_Metric metric) {
    final healthMetric = HealthMetric(
      id: metric.title.hashCode.toString(),
      name: metric.title,
      unit: metric.unit,
      referenceRange: metric.referenceRange,
      results: List<MetricResult>.from(metric.results),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MetricDetailsScreen(
          metric: healthMetric,
        ),
      ),
    );
  }

  String _formatValue(_Metric metric) {
    if (metric.displayValue != null) {
      return metric.displayValue!;
    }

    if (metric.results.isEmpty) return '—';

    final latest = _latestResult(metric);

    return _formatNumber(latest.value);
  }

  MetricResult _latestResult(_Metric metric) {
    final sorted = [...metric.results]
      ..sort((a, b) => a.date.compareTo(b.date));

    return sorted.last;
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toString().replaceAll('.', ',');
  }

  List<double> _chartValues(_Metric metric) {
    final sorted = [...metric.results]
      ..sort((a, b) => a.date.compareTo(b.date));

    if (sorted.isEmpty) return [];

    final count = switch (selectedPeriod) {
      '1 месяц' => 2,
      '3 месяца' => 3,
      '6 месяцев' => 6,
      '1 год' => 12,
      _ => 6,
    };

    return sorted
        .skip(sorted.length > count ? sorted.length - count : 0)
        .map((result) => result.value)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const SectionHeader(
            title: 'Динамика здоровья',
            subtitle:
                'Отслеживайте изменения показателей '
                'и наблюдайте за тенденциями',
          ),

          const SizedBox(height: 24),

          _buildSummary(context),

          const SizedBox(height: 26),

          SectionHeader(
            title: 'Показатели',
            subtitle: 'История изменений за выбранный период',
            trailing: StatusBadge(
              label: '${metrics.length} показателя',
              icon: Icons.insights_outlined,
              color: colors.primary,
            ),
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: periods.map((period) {
              final isSelected = selectedPeriod == period;

              return ChoiceChip(
                label: Text(period),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    selectedPeriod = period;
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          ...metrics.map(
            (metric) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _metricCard(context, metric),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: () => _addResult(),
              icon: const Icon(Icons.add),
              label: const Text('Добавить результат'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildHistory(context),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      backgroundColor: colors.primary,
      borderColor: colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.insights_outlined,
            color: Colors.white,
            size: 28,
          ),

          const SizedBox(height: 14),

          const Text(
            'Ваша история здоровья',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Здесь собраны основные показатели, '
            'которые помогут наблюдать за изменениями со временем.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              _summaryItem('${metrics.length}', 'Показателя'),
              const SizedBox(width: 30),
              _summaryItem('$totalResults', 'Измерений'),
            ],
          ),

          const SizedBox(height: 14),

          const StatusBadge(
            label: 'Есть демонстрационные данные',
            color: Colors.white,
            backgroundColor: Color(0x33FFFFFF),
            icon: Icons.info_outline,
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _metricCard(BuildContext context, _Metric metric) {
    final colors = Theme.of(context).colorScheme;
    final values = _chartValues(metric);

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 18,
      onTap: () => _openMetricDetails(metric),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: metric.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  metric.icon,
                  color: metric.color,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  metric.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_horiz,
                  color: colors.onSurfaceVariant,
                ),
                onSelected: (value) {
                  if (value == 'add') {
                    _addResult(metric: metric);
                  } else if (value == 'details') {
                    _openMetricDetails(metric);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'add',
                    child: Text('Добавить результат'),
                  ),
                  PopupMenuItem(
                    value: 'details',
                    child: Text('Открыть историю'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatValue(metric),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(width: 7),

              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  metric.unit,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),

              const Spacer(),

              Text(
                selectedPeriod,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 85,
            width: double.infinity,
            child: values.length >= 2
                ? CustomPaint(
                    painter: _ChartPainter(
                      values: values,
                      lineColor: metric.color,
                      gridColor: colors.outlineVariant,
                    ),
                  )
                : Center(
                    child: Text(
                      'Добавьте ещё результаты для графика',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Icon(
                Icons.trending_flat,
                color: metric.color,
                size: 18,
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  metric.change,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),

              TextButton(
                onPressed: () => _openMetricDetails(metric),
                child: const Text('Подробнее'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context) {
    final allResults = <MetricResult>[];

    for (final metric in metrics) {
      allResults.addAll(metric.results);
    }

    allResults.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    final recentResults = allResults.take(5).toList();

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Последние измерения',
            subtitle: 'Недавно внесённые показатели',
          ),

          const SizedBox(height: 18),

          if (recentResults.isEmpty)
            const Text('Пока нет внесённых результатов')
          else
            ...recentResults.map((result) {
              final metric = metrics.firstWhere(
                (item) => item.title == result.metricName,
              );

              return _historyRow(
                result.metricName,
                '${_formatNumber(result.value)} ${result.unit}',
                _formatDate(result.date),
                metric.icon,
                () => _openMetricDetails(metric),
              );
            }),
        ],
      ),
    );
  }

  Widget _historyRow(
    String title,
    String value,
    String date,
    IconData icon,
    VoidCallback onTap,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: colors.primary,
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    date,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}

class _Metric {
  final String title;
  final String unit;
  final IconData icon;
  final Color color;
  final String referenceRange;

  final List<MetricResult> results;

  String? displayValue;
  String change;

  _Metric({
    required this.title,
    required this.unit,
    required this.icon,
    required this.color,
    required this.results,
    required this.referenceRange,
    this.displayValue,
    this.change = 'Последнее измерение',
  });
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;

  _ChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.7;

    for (int i = 1; i < 4; i++) {
      final y = size.height * i / 4;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    final minValue = values.reduce(
      (a, b) => a < b ? a : b,
    );

    final maxValue = values.reduce(
      (a, b) => a > b ? a : b,
    );

    final range = (maxValue - minValue).abs();

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : size.width * i / (values.length - 1);

      final normalized = range == 0
          ? 0.5
          : (values[i] - minValue) / range;

      final y = size.height -
          (normalized * (size.height - 16)) -
          8;

      points.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (points.length == 1) {
      final pointPaint = Paint()..color = lineColor;
      canvas.drawCircle(points.first, 4, pointPaint);
      return;
    }

    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(
        points[i].dx,
        points[i].dy,
      );
    }

    canvas.drawPath(path, linePaint);

    final pointPaint = Paint()..color = lineColor;

    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}