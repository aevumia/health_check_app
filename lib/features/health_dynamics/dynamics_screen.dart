
import 'package:flutter/material.dart';

class DynamicsScreen extends StatefulWidget {
  const DynamicsScreen({super.key});

  @override
  State<DynamicsScreen> createState() => _DynamicsScreenState();
}

class _DynamicsScreenState extends State<DynamicsScreen> {
  String selectedPeriod = '6 месяцев';

  final List<_Metric> metrics = [
    _Metric(
      title: 'Вес',
      value: '64,2',
      unit: 'кг',
      change: '−1,3 кг за период',
      icon: Icons.monitor_weight_outlined,
      values: [67, 66, 66.5, 65.2, 65, 64.2],
      color: const Color(0xFF6594C7),
    ),
    _Metric(
      title: 'Артериальное давление',
      value: '120/80',
      unit: 'мм рт. ст.',
      change: 'Последнее измерение',
      icon: Icons.favorite_outline,
      values: [125, 122, 124, 118, 121, 120],
      color: const Color(0xFFD96B6B),
    ),
    _Metric(
      title: 'Пульс',
      value: '72',
      unit: 'уд/мин',
      change: 'Последнее измерение',
      icon: Icons.monitor_heart_outlined,
      values: [78, 75, 76, 73, 70, 72],
      color: const Color(0xFF247C69),
    ),
    _Metric(
      title: 'Сон',
      value: '7,5',
      unit: 'часов',
      change: '+30 минут за период',
      icon: Icons.nightlight_outlined,
      values: [6, 6.5, 7, 7.2, 7, 7.5],
      color: const Color(0xFF9B83C7),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Text(
            'Динамика здоровья',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Отслеживайте изменения показателей и наблюдайте за тенденциями',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),

          _buildSummary(context),

          const SizedBox(height: 24),

          Text(
            'Показатели',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            children: ['1 месяц', '3 месяца', '6 месяцев', '1 год']
                .map((period) {
              return ChoiceChip(
                label: Text(period),
                selected: selectedPeriod == period,
                onSelected: (_) {
                  setState(() => selectedPeriod = period);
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
          _buildHistory(context),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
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
              _summaryItem('4', 'Показателя'),
              const SizedBox(width: 30),
              _summaryItem('6', 'Измерений'),
            ],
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

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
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
                child: Icon(metric.icon, color: metric.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  metric.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Icon(
                Icons.more_horiz,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                metric.value,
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
                  style: TextStyle(color: colors.onSurfaceVariant),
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
            child: CustomPaint(
              painter: _ChartPainter(
                values: metric.values,
                lineColor: metric.color,
                gridColor: colors.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.trending_up,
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
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('История: ${metric.title}'),
                    ),
                  );
                },
                child: const Text('Подробнее'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Последние измерения',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 16),
          _historyRow(
            'Вес',
            '64,2 кг',
            'Сегодня',
            Icons.monitor_weight_outlined,
          ),
          _historyRow(
            'Пульс',
            '72 уд/мин',
            'Вчера',
            Icons.favorite_outline,
          ),
          _historyRow(
            'Давление',
            '120/80',
            '20 ноября',
            Icons.monitor_heart_outlined,
          ),
        ],
      ),
    );
  }

  Widget _historyRow(
    String title,
    String value,
    String date,
    IconData icon,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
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
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _Metric {
  final String title;
  final String value;
  final String unit;
  final String change;
  final IconData icon;
  final List<double> values;
  final Color color;

  _Metric({
    required this.title,
    required this.value,
    required this.unit,
    required this.change,
    required this.icon,
    required this.values,
    required this.color,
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
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.7;

    for (int i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range = (maxValue - minValue).abs();

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1 == 0 ? 1 : values.length - 1);
      final normalized = range == 0 ? 0.5 : (values[i] - minValue) / range;
      final y = size.height - (normalized * (size.height - 16)) - 8;
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final pointPaint = Paint()..color = lineColor;

    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor;
  }
}
