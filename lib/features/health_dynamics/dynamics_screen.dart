
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../bmi/bmi_measurement_store.dart';
import 'add_result_screen.dart';
import 'health_metric_model.dart';
import 'health_metric_service.dart';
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

  final HealthMetricService _metricService = HealthMetricService();

  final BmiMeasurementStore _bmiStore =
      BmiMeasurementStore.instance;

  List<_Metric> metrics = [];

  bool _isBmiLoading = false;
  bool _bmiLoaded = false;
  String? _bmiError;

  bool _isMetricsLoading = false;
  String? _metricsError;

  @override
  void initState() {
    super.initState();

    _bmiStore.addListener(_onBmiStoreChanged);

    _loadMetricsHistory();
    _loadBmiHistory();
  }

  @override
  void dispose() {
    _bmiStore.removeListener(_onBmiStoreChanged);
    super.dispose();
  }

  // ============================================================
  // СИНХРОНИЗАЦИЯ С ХРАНИЛИЩЕМ ИМТ
  // ============================================================

  void _onBmiStoreChanged() {
    if (!mounted) return;

    _syncBmiMetricsFromStore();
  }

  void _syncBmiMetricsFromStore() {
    final measurements = _bmiStore.measurements;

    final weightResults = <MetricResult>[];
    final bmiResults = <MetricResult>[];

    for (final item in measurements) {
      weightResults.add(
        MetricResult(
          id: '${item.id}_weight',
          metricName: 'Вес',
          unit: 'кг',
          value: item.weightKg,
          date: item.date,
          laboratory: 'Health Check',
        ),
      );

      bmiResults.add(
        MetricResult(
          id: item.id,
          metricName: 'ИМТ',
          unit: 'кг/м²',
          value: item.bmi,
          date: item.date,
          laboratory: 'Health Check',
        ),
      );
    }

    final latestBmi = measurements.isEmpty
        ? null
        : measurements.last.bmi;

    final latestCategory = latestBmi == null
        ? 'Пока нет измерений'
        : _bmiCategoryFromValue(latestBmi);

    if (!mounted) return;

    setState(() {
      metrics.removeWhere((metric) => metric.isBmi);

      metrics.insertAll(0, [
        _Metric(
          id: 'bmi',
          isBmi: true,
          title: 'ИМТ',
          unit: 'кг/м²',
          icon: Icons.monitor_heart_outlined,
          color: const Color(0xFF6594C7),
          results: bmiResults,
          referenceRange: 'Информационный показатель',
          change: latestCategory,
        ),
        _Metric(
          id: 'weight',
          isBmi: true,
          title: 'Вес',
          unit: 'кг',
          icon: Icons.monitor_weight_outlined,
          color: const Color(0xFF247C69),
          results: weightResults,
          referenceRange: 'История измерений',
          change: weightResults.isEmpty
              ? 'Пока нет измерений'
              : 'Последнее измерение',
        ),
      ]);

      _bmiLoaded = true;
    });
  }

  String _bmiCategoryFromValue(double? bmi) {
    if (bmi == null) {
      return 'Категория не определена';
    }

    if (bmi < 18.5) {
      return 'Недостаточная масса тела';
    }

    if (bmi < 25) {
      return 'Нормальная масса тела';
    }

    if (bmi < 30) {
      return 'Избыточная масса тела';
    }

    return 'Ожирение';
  }

  // ============================================================
  // ЗАГРУЗКА ПОКАЗАТЕЛЕЙ ИЗ BACKEND
  // ============================================================

  Future<void> _loadMetricsHistory() async {
    if (!mounted) return;

    setState(() {
      _isMetricsLoading = true;
      _metricsError = null;
    });

    try {
      final profileId = await _metricService.getSelfProfileId();

      final healthMetrics = await _metricService.getMetrics(
        profileId,
      );

      final loadedMetrics = await Future.wait(
        healthMetrics.map((healthMetric) async {
          final results = await _metricService.getMetricResults(
            profileId: profileId,
            metricId: healthMetric.id,
          );

          final enrichedResults = results.map((result) {
            return result.copyWith(
              metricName: healthMetric.name,
              unit: healthMetric.unit,
            );
          }).toList()
            ..sort((a, b) => a.date.compareTo(b.date));

          final latestResult = enrichedResults.isEmpty
              ? null
              : enrichedResults.last;

          return _Metric(
            id: healthMetric.id,
            title: healthMetric.name,
            unit: healthMetric.unit,
            icon: _metricIcon(healthMetric.name),
            color: _metricColor(healthMetric.name),
            results: enrichedResults,
            referenceRange: latestResult?.referenceRange ?? '',
            change: enrichedResults.isEmpty
                ? 'Пока нет измерений'
                : 'Последнее измерение',
          );
        }),
      );

      if (!mounted) return;

      setState(() {
        metrics.removeWhere((metric) => !metric.isBmi);

        metrics.addAll(loadedMetrics);

        _isMetricsLoading = false;
        _metricsError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isMetricsLoading = false;
        _metricsError = error.toString();
      });
    }
  }

  // ============================================================
  // ИКОНКИ И ЦВЕТА ПОКАЗАТЕЛЕЙ
  // ============================================================

  IconData _metricIcon(String name) {
    final normalized = name.toLowerCase();

    if (normalized.contains('давлен')) {
      return Icons.favorite_outline;
    }

    if (normalized.contains('пульс')) {
      return Icons.monitor_heart_outlined;
    }

    if (normalized.contains('глюкоз') ||
        normalized.contains('сахар')) {
      return Icons.water_drop_outlined;
    }

    if (normalized.contains('холестерин')) {
      return Icons.bloodtype_outlined;
    }

    if (normalized.contains('гемоглобин')) {
      return Icons.science_outlined;
    }

    if (normalized.contains('вес')) {
      return Icons.monitor_weight_outlined;
    }

    return Icons.science_outlined;
  }

  Color _metricColor(String name) {
    final normalized = name.toLowerCase();

    if (normalized.contains('давлен')) {
      return const Color(0xFFD96B6B);
    }

    if (normalized.contains('пульс')) {
      return const Color(0xFF247C69);
    }

    if (normalized.contains('глюкоз') ||
        normalized.contains('сахар')) {
      return const Color(0xFFE0A44F);
    }

    if (normalized.contains('холестерин')) {
      return const Color(0xFF9B83C7);
    }

    return const Color(0xFF6594C7);
  }

  // ============================================================
  // ЗАГРУЗКА ИСТОРИИ ВЕСА И ИМТ ЧЕРЕЗ STORE
  // ============================================================

  Future<void> _loadBmiHistory() async {
    if (!mounted) return;

    setState(() {
      _isBmiLoading = true;
      _bmiError = null;
    });

    try {
      final profileId = await _metricService.getSelfProfileId();

      await _bmiStore.loadFromBackend(profileId);

      if (!mounted) return;

      _syncBmiMetricsFromStore();

      setState(() {
        _bmiLoaded = true;
        _isBmiLoading = false;
        _bmiError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isBmiLoading = false;
        _bmiError = error.toString();
      });
    }
  }

  // ============================================================
  // ОБЩИЕ МЕТОДЫ
  // ============================================================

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

    await Future.wait([
      _loadBmiHistory(),
      _loadMetricsHistory(),
    ]);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Результат «${result.metricName}» сохранён',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openMetricDetails(_Metric metric) {
    final latestResult = metric.results.isEmpty
        ? null
        : _latestResult(metric);

    final healthMetric = HealthMetric(
      id: metric.id,
      name: metric.title,
      unit: metric.unit,
      referenceRange:
          latestResult?.referenceRange ?? metric.referenceRange,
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

    return value.toStringAsFixed(2).replaceAll('.', ',');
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

    final cutoff = DateTime.now().subtract(
      switch (selectedPeriod) {
        '1 месяц' => const Duration(days: 30),
        '3 месяца' => const Duration(days: 90),
        '6 месяцев' => const Duration(days: 183),
        '1 год' => const Duration(days: 365),
        _ => const Duration(days: 183),
      },
    );

    final filtered = sorted
        .where((result) => !result.date.isBefore(cutoff))
        .toList();

    final selected = filtered.isEmpty ? sorted : filtered;

    return selected
        .skip(selected.length > count ? selected.length - count : 0)
        .map((result) => result.value)
        .toList();
  }

  // ============================================================
  // ОСНОВНОЙ ЭКРАН
  // ============================================================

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

          if (_bmiError != null) ...[
            _buildBmiError(context),
            const SizedBox(height: 16),
          ],

          if (_metricsError != null) ...[
            _buildMetricsError(context),
            const SizedBox(height: 16),
          ],

          if (_isMetricsLoading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 16),
          ],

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

          if (metrics.isEmpty &&
              !_isMetricsLoading &&
              !_isBmiLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Пока нет показателей здоровья.\n'
                  'Добавьте первый результат измерения.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),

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

  // ============================================================
  // ОШИБКИ ЗАГРУЗКИ
  // ============================================================

  Widget _buildBmiError(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.redAccent,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Не удалось загрузить историю веса и ИМТ',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Проверь подключение к серверу и попробуй ещё раз.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _isBmiLoading ? null : _loadBmiHistory,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsError(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.redAccent,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Не удалось загрузить показатели здоровья',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Проверь подключение к серверу и попробуй ещё раз.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed:
                _isMetricsLoading ? null : _loadMetricsHistory,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // СВОДКА
  // ============================================================

  Widget _buildSummary(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      backgroundColor: Theme.of(context).colorScheme.primary,
      borderColor: Theme.of(context).colorScheme.primary,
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
          StatusBadge(
            label: _isBmiLoading || _isMetricsLoading
                ? 'Синхронизация...'
                : _bmiError != null || _metricsError != null
                    ? 'Есть ошибки загрузки'
                    : _bmiLoaded
                        ? 'Данные синхронизированы'
                        : 'Данные не загружены',
            color: Colors.white,
            backgroundColor: const Color(0x33FFFFFF),
            icon: _isBmiLoading || _isMetricsLoading
                ? Icons.sync
                : _bmiError != null || _metricsError != null
                    ? Icons.error_outline
                    : Icons.check_circle_outline,
          ),
          if (_isBmiLoading || _isMetricsLoading) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(
              backgroundColor: Color(0x33FFFFFF),
              color: Colors.white,
            ),
          ],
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

  // ============================================================
  // КАРТОЧКА ПОКАЗАТЕЛЯ
  // ============================================================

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
                      metric.results.isEmpty
                          ? 'Пока нет измерений'
                          : 'Добавьте ещё результаты для графика',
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

  // ============================================================
  // ПОСЛЕДНИЕ ИЗМЕРЕНИЯ
  // ============================================================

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
                (item) => item.results.any(
                  (itemResult) => itemResult.id == result.id,
                ),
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

// ============================================================
// МОДЕЛЬ ПОКАЗАТЕЛЯ ДЛЯ ЭКРАНА
// ============================================================

class _Metric {
  final String id;
  final String title;
  final String unit;
  final IconData icon;
  final Color color;
  final String referenceRange;
  final List<MetricResult> results;
  final bool isBmi;

  String change;

  _Metric({
    required this.id,
    required this.title,
    required this.unit,
    required this.icon,
    required this.color,
    required this.results,
    required this.referenceRange,
    this.isBmi = false,
    this.change = 'Последнее измерение',
  });
}

// ============================================================
// ОТРИСОВКА ГРАФИКА
// ============================================================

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
