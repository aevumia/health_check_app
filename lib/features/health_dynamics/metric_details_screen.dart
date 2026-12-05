import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'health_metric_model.dart';

class MetricDetailsScreen extends StatelessWidget {
  final HealthMetric metric;

  const MetricDetailsScreen({
    super.key,
    required this.metric,
  });

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  List<MetricResult> get _sortedResults {
    final results = [...metric.results];
    results.sort((a, b) => a.date.compareTo(b.date));
    return results;
  }

  String _trendDescription(List<MetricResult> results) {
    if (results.length < 2) {
      return 'Добавьте ещё результаты, чтобы увидеть динамику';
    }

    final difference = results.last.value - results[results.length - 2].value;

    if (difference > 0) {
      return 'Последнее значение выше предыдущего на '
          '${difference.abs().toStringAsFixed(2)} ${metric.unit}';
    }

    if (difference < 0) {
      return 'Последнее значение ниже предыдущего на '
          '${difference.abs().toStringAsFixed(2)} ${metric.unit}';
    }

    return 'Последнее значение совпадает с предыдущим';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final results = _sortedResults;

    final latest = results.isNotEmpty ? results.last : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Динамика показателя'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            SectionHeader(
              title: metric.name,
              subtitle: 'История результатов исследований',
            ),

            const SizedBox(height: 20),

            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Последний результат',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (latest == null) ...[
                    Text(
                      'Нет данных',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Добавьте первый результат, чтобы начать '
                      'отслеживать изменения.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          latest.value.toString(),
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            metric.unit,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          _formatDate(latest.date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'История изменений',
                    subtitle: 'Значения по датам',
                  ),
                  const SizedBox(height: 16),

                  if (results.length >= 2) ...[
                    SizedBox(
                      height: 190,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _MetricChartPainter(
                          values: results.map((e) => e.value).toList(),
                          lineColor: colors.primary,
                          gridColor: colors.outlineVariant,
                          pointColor: colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(results.first.date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          _formatDate(results.last.date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _trendDescription(results),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ] else
                    _emptyChart(context),
                ],
              ),
            ),

            const SizedBox(height: 16),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Референсный интервал',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    metric.referenceRange.isEmpty
                        ? 'Не указан'
                        : metric.referenceRange,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ориентируйтесь на референсные значения, '
                    'указанные в вашем лабораторном бланке. '
                    'Интервалы зависят от лаборатории и других факторов.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const SectionHeader(
              title: 'Все результаты',
              subtitle: 'История внесённых измерений',
            ),

            const SizedBox(height: 12),

            if (results.isEmpty)
              _emptyHistory(context)
            else
              ...results.reversed.map(
                (result) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _resultCard(context, result),
                ),
              ),

            const SizedBox(height: 8),

            AppCard(
              backgroundColor: colors.secondaryContainer.withValues(
                alpha: 0.4,
              ),
              borderColor: colors.secondaryContainer,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'График показывает только внесённые вами значения. '
                      'Он не определяет диагноз и не оценивает состояние '
                      'здоровья. Интерпретацию результатов обсудите '
                      'с лечащим врачом.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyChart(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.show_chart,
            size: 38,
            color: colors.primary,
          ),
          const SizedBox(height: 10),
          const Text(
            'Пока недостаточно данных',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Для построения графика добавьте минимум два результата',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyHistory(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.history,
            size: 38,
            color: colors.primary,
          ),
          const SizedBox(height: 10),
          const Text(
            'История пока пуста',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Добавленные результаты появятся здесь',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(BuildContext context, MetricResult result) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Icon(
              Icons.science_outlined,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(result.date),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (result.laboratory.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    result.laboratory,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (result.notes.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    result.notes,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                result.value.toString(),
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                result.unit,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 5),
              const StatusBadge(
                label: 'Внесено',
                icon: Icons.check_circle_outline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color pointColor;

  const _MetricChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.pointColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) {
      return;
    }

    const horizontalPadding = 12.0;
    const verticalPadding = 16.0;

    final chartWidth = size.width - horizontalPadding * 2;
    final chartHeight = size.height - verticalPadding * 2;

    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = maxValue - minValue;
    final safeRange = range == 0 ? 1.0 : range;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var i = 0; i < 4; i++) {
      final y = verticalPadding + chartHeight * i / 3;

      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(size.width - horizontalPadding, y),
        gridPaint,
      );
    }

    final points = <Offset>[];

    for (var i = 0; i < values.length; i++) {
      final x = horizontalPadding +
          chartWidth * i / (values.length - 1);

      final normalized = (values[i] - minValue) / safeRange;
      final y = verticalPadding + chartHeight * (1 - normalized);

      points.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, linePaint);

    final pointPaint = Paint()
      ..color = pointColor
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final point in points) {
      canvas.drawCircle(point, 5, pointPaint);
      canvas.drawCircle(point, 5, outlinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MetricChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.pointColor != pointColor;
  }
}