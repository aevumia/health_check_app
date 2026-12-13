
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/network/api_client.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'bmi_measurement_store.dart';

class BmiScreen extends StatefulWidget {
  const BmiScreen({super.key});

  @override
  State<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> {
  final store = BmiMeasurementStore.instance;

  String selectedPeriod = '6 месяцев';

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  final periods = const [
    '1 месяц',
    '3 месяца',
    '6 месяцев',
    '1 год',
  ];

  @override
  void initState() {
    super.initState();
    _loadMeasurements();
  }

  // ============================================================
  // ЗАГРУЗКА ИСТОРИИ С BACKEND
  // ============================================================

  Future<void> _loadMeasurements() async {
    final profileId = AppUserData.instance.user.profileId;

    if (profileId.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = 'Не найден профиль пользователя.';
      });
      return;
    }

    try {
      final response = await ApiClient.instance.get<dynamic>(
        '/profiles/$profileId/bmi',
      );

      final responseData = response.data;

      List<dynamic> records;

      if (responseData is List) {
        records = responseData;
      } else if (responseData is Map<String, dynamic>) {
        final items = responseData['items'] ??
            responseData['results'] ??
            responseData['data'];

        if (items is List) {
          records = items;
        } else {
          records = [];
        }
      } else {
        records = [];
      }

      final measurements = <BmiMeasurement>[];

      for (final record in records) {
        if (record is! Map) continue;

        final weight = _toDouble(record['weight_kg']);
        final height = _toDouble(record['height_cm']);
        final date = DateTime.tryParse(
          record['measured_at']?.toString() ?? '',
        );

        if (weight == null ||
            height == null ||
            weight <= 0 ||
            height <= 0 ||
            date == null) {
          continue;
        }

        measurements.add(
          BmiMeasurement(
            id: record['id']?.toString() ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            weightKg: weight,
            heightCm: height,
            date: date.toLocal(),
          ),
        );
      }

      measurements.sort(
        (a, b) => a.date.compareTo(b.date),
      );

      store.replaceMeasurements(measurements);

      // Последнее измерение становится актуальными
      // значениями веса и роста в профиле.
      if (measurements.isNotEmpty) {
        final latest = measurements.last;
        final user = AppUserData.instance.user;

        user.weightKg = latest.weightKg;
        user.heightCm = latest.heightCm;

        AppUserData.instance.updateUser(user);
      }

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = null;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = _getApiError(error);
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = 'Не удалось загрузить историю измерений.';
      });
    }
  }

  double? _toDouble(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value.toString().replaceAll(',', '.'),
    );
  }

  String _getApiError(DioException error) {
    final data = error.response?.data;

    if (data is Map) {
      final detail = data['detail'];

      if (detail is String && detail.isNotEmpty) {
        return detail;
      }
    }

    if (error.response?.statusCode == 403) {
      return 'У вас нет прав на просмотр измерений.';
    }

    if (error.response?.statusCode == 404) {
      return 'Профиль или история измерений не найдены.';
    }

    return 'Не удалось связаться с сервером. Проверьте подключение.';
  }

  // ============================================================
  // ФОРМАТИРОВАНИЕ
  // ============================================================

  String _formatNumber(double value) {
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  // ============================================================
  // РАСЧЁТЫ И СТАТУСЫ
  // ============================================================

  double? _calculateDailyWater(double? weightKg) {
    if (weightKg == null || weightKg <= 0) {
      return null;
    }

    return weightKg * 30;
  }

  String _getStatus(double bmi) {
    if (bmi < 18.5) return 'Ниже нормы';
    if (bmi < 25) return 'В пределах нормы';
    if (bmi < 30) return 'Выше нормы';
    return 'Высокий показатель';
  }

  Color _getStatusColor(BuildContext context, double bmi) {
    final colors = Theme.of(context).colorScheme;

    if (bmi < 18.5) return colors.tertiary;
    if (bmi < 25) return colors.primary;
    if (bmi < 30) return Colors.orange;
    return colors.error;
  }

  String _getDescription(double bmi) {
    if (bmi < 18.5) {
      return 'Показатель находится ниже стандартного диапазона '
          'для взрослых. Причины могут быть разными. '
          'При необходимости обсудите результат с врачом.';
    }

    if (bmi < 25) {
      return 'Показатель находится в стандартном диапазоне '
          'ИМТ для взрослых. Продолжайте следить за общим '
          'самочувствием и изменениями показателей.';
    }

    if (bmi < 30) {
      return 'Показатель находится выше стандартного диапазона '
          'для взрослых. ИМТ не учитывает состав тела, поэтому '
          'результат важно оценивать в контексте других факторов.';
    }

    return 'Показатель находится в диапазоне, при котором '
        'стоит обсудить состояние здоровья с медицинским '
        'специалистом. ИМТ сам по себе не является диагнозом.';
  }

  // ============================================================
  // ДОБАВЛЕНИЕ ИЗМЕРЕНИЯ
  // ============================================================

  Future<void> _addMeasurement() async {
    if (!mounted || _isSaving) return;

    final user = AppUserData.instance.user;

    final result = await showDialog<_BmiMeasurementInput>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return _AddBmiMeasurementDialog(
          initialWeight: user.weightKg,
          initialHeight: user.heightCm,
        );
      },
    );

    if (!mounted || result == null) return;

    final profileId = user.profileId;

    if (profileId.isEmpty) {
      _showMessage('Не найден профиль пользователя.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final measuredAt = DateTime.now().toUtc();

      final response = await ApiClient.instance.post<dynamic>(
        '/profiles/$profileId/bmi',
        data: {
          'weight_kg': result.weightKg,
          'height_cm': result.heightCm,
          'measured_at': measuredAt.toIso8601String(),
        },
      );

      // Проверяем ответ сервера.
      if (response.data is! Map) {
        throw Exception('Некорректный ответ сервера.');
      }

      final record = response.data as Map;

      final savedWeight = _toDouble(record['weight_kg']);
      final savedHeight = _toDouble(record['height_cm']);
      final savedDate = DateTime.tryParse(
        record['measured_at']?.toString() ?? '',
      );

      if (savedWeight == null ||
          savedHeight == null ||
          savedDate == null) {
        throw Exception('Сервер вернул неполные данные измерения.');
      }

      // Добавляем только подтверждённую сервером запись.
      final measurement = BmiMeasurement(
        id: record['id']?.toString() ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        weightKg: savedWeight,
        heightCm: savedHeight,
        date: savedDate.toLocal(),
      );

      final updatedMeasurements = [
        ...store.measurements,
        measurement,
      ];

      updatedMeasurements.sort(
        (a, b) => a.date.compareTo(b.date),
      );

      store.replaceMeasurements(updatedMeasurements);

      // Обновляем профиль только после успешного POST.
      user.weightKg = savedWeight;
      user.heightCm = savedHeight;

      AppUserData.instance.updateUser(user);

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage('Измерение сохранено');
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage(_getApiError(error));
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage(
        'Не удалось сохранить измерение. Попробуйте ещё раз.',
      );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // ОСНОВНОЙ ЭКРАН
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final user = AppUserData.instance.user;
    final age = user.age;

    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        final measurements =
            store.getMeasurementsForPeriod(selectedPeriod);

        final latest = store.latest;
        final bmi = latest?.bmi ?? user.bmi;
        final isChild = age != null && age < 18;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Индекс массы тела'),
            actions: [
              IconButton(
                tooltip: 'Обновить историю',
                onPressed: _isLoading ? null : _loadMeasurements,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _isSaving ? null : _addMeasurement,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add),
            label: Text(_isSaving ? 'Сохранение...' : 'Измерить'),
          ),
          body: SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _loadError != null && store.measurements.isEmpty
                    ? _buildLoadError(context)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          100,
                        ),
                        children: [
                          if (_loadError != null) ...[
                            _buildWarning(context, _loadError!),
                            const SizedBox(height: 16),
                          ],

                          _buildMainCard(
                            context,
                            bmi,
                            age,
                            isChild,
                          ),

                          const SizedBox(height: 24),

                          const SectionHeader(
                            title: 'Что означает результат',
                            subtitle: 'Информация о вашем показателе',
                          ),

                          const SizedBox(height: 12),

                          _buildExplanation(
                            context,
                            bmi,
                            isChild,
                          ),

                          const SizedBox(height: 24),

                          const SectionHeader(
                            title: 'Динамика показателей',
                            subtitle: 'Изменения веса и ИМТ во времени',
                          ),

                          const SizedBox(height: 14),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: periods.map((period) {
                              return ChoiceChip(
                                label: Text(period),
                                selected: selectedPeriod == period,
                                onSelected: (_) {
                                  setState(() {
                                    selectedPeriod = period;
                                  });
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 16),

                          _buildChartCard(
                            context,
                            title: 'Динамика ИМТ',
                            unit: 'кг/м²',
                            values: measurements
                                .map((item) => item.bmi)
                                .toList(),
                          ),

                          const SizedBox(height: 12),

                          _buildChartCard(
                            context,
                            title: 'Изменение веса',
                            unit: 'кг',
                            values: measurements
                                .map((item) => item.weightKg)
                                .toList(),
                          ),

                          const SizedBox(height: 24),

                          const SectionHeader(
                            title: 'Рекомендации',
                            subtitle: 'Общие принципы заботы о здоровье',
                          ),

                          const SizedBox(height: 12),

                          _buildRecommendations(context, isChild),

                          const SizedBox(height: 24),

                          const SectionHeader(
                            title: 'История измерений',
                            subtitle: 'Сохранённые результаты',
                          ),

                          const SizedBox(height: 12),

                          _buildHistory(context),
                        ],
                      ),
          ),
        );
      },
    );
  }

  Widget _buildLoadError(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text(
              'Не удалось загрузить измерения',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _loadError ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _loadError = null;
                });
                _loadMeasurements();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarning(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      child: Row(
        children: [
          Icon(Icons.warning_amber_outlined, color: colors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onSurface),
            ),
          ),
          IconButton(
            onPressed: _loadMeasurements,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ОСНОВНАЯ КАРТОЧКА ИМТ
  // ============================================================

  Widget _buildMainCard(
    BuildContext context,
    double? bmi,
    int? age,
    bool isChild,
  ) {
    final colors = Theme.of(context).colorScheme;

    final statusColor = bmi == null
        ? colors.onSurfaceVariant
        : _getStatusColor(context, bmi);

    final user = AppUserData.instance.user;

    return AppCard(
      padding: const EdgeInsets.all(22),
      borderRadius: 22,
      backgroundColor: colors.primary,
      borderColor: colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.monitor_weight_outlined,
                color: Colors.white,
                size: 25,
              ),
              SizedBox(width: 9),
              Text(
                'Ваш текущий показатель',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bmi == null ? '—' : _formatNumber(bmi),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 9, left: 8),
                child: Text(
                  'кг/м²',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bmi != null && !isChild)
            StatusBadge(
              label: _getStatus(bmi),
              color: statusColor,
              backgroundColor: Colors.white,
            )
          else
            const StatusBadge(
              label: 'Недостаточно данных для оценки',
              color: Colors.white,
              backgroundColor: Color(0x33FFFFFF),
            ),
          const SizedBox(height: 18),
          if (bmi == null)
            const Text(
              'Добавьте рост и вес, чтобы рассчитать ИМТ.',
              style: TextStyle(
                color: Colors.white70,
                height: 1.5,
              ),
            )
          else if (isChild)
            const Text(
              'Для детей и подростков показатель оценивается '
              'по возрастным и половым нормативам.',
              style: TextStyle(
                color: Colors.white70,
                height: 1.5,
              ),
            )
          else if (age == null)
            const Text(
              'Укажите дату рождения в профиле для корректной '
              'интерпретации показателя.',
              style: TextStyle(
                color: Colors.white70,
                height: 1.5,
              ),
            )
          else
            Text(
              _getDescription(bmi),
              style: const TextStyle(
                color: Colors.white70,
                height: 1.5,
              ),
            ),
          const SizedBox(height: 18),
          const Divider(color: Color(0x55FFFFFF)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _whiteInfo(
                'Рост',
                user.heightCm == null
                    ? '—'
                    : '${user.heightCm!.toStringAsFixed(0)} см',
              ),
              _whiteInfo(
                'Вес',
                user.weightKg == null
                    ? '—'
                    : '${user.weightKg!.toStringAsFixed(1)} кг',
              ),
              _whiteInfo(
                'Возраст',
                age == null ? '—' : '$age лет',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _whiteInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ПОЯСНЕНИЕ РЕЗУЛЬТАТА
  // ============================================================

  Widget _buildExplanation(
    BuildContext context,
    double? bmi,
    bool isChild,
  ) {
    final colors = Theme.of(context).colorScheme;

    if (isChild) {
      return const AppCard(
        child: Text(
          'Для оценки ИМТ у детей и подростков используются '
          'специальные возрастно-половые таблицы. Взрослые '
          'границы ИМТ для этой группы не подходят. '
          'Интерпретацию следует проводить с педиатром.',
          style: TextStyle(height: 1.5),
        ),
      );
    }

    if (bmi == null) {
      return const AppCard(
        child: Text(
          'Чтобы получить подробную информацию, добавьте '
          'рост и вес в профиле или внесите новое измерение.',
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getStatus(bmi),
            style: TextStyle(
              color: _getStatusColor(context, bmi),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _getDescription(bmi),
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Ориентировочные категории ИМТ для взрослых:',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _rangeRow('Менее 18,5', 'Ниже диапазона'),
          _rangeRow('18,5–24,9', 'Стандартный диапазон'),
          _rangeRow('25,0–29,9', 'Выше диапазона'),
          _rangeRow('30 и более', 'Высокий показатель'),
          const SizedBox(height: 10),
          Text(
            'ИМТ не учитывает мышечную массу, распределение '
            'жировой ткани, беременность и ряд других факторов. '
            'Это ориентировочный показатель, а не диагноз.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rangeRow(String range, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              range,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(description)),
        ],
      ),
    );
  }

  // ============================================================
  // РЕКОМЕНДАЦИИ
  // ============================================================

  Widget _buildRecommendations(
    BuildContext context,
    bool isChild,
  ) {
    final user = AppUserData.instance.user;
    final latest = store.latest;
    final currentWeight = latest?.weightKg ?? user.weightKg;

    if (isChild) {
      return Column(
        children: [
          const AppCard(
            child: Text(
              'Для детей и подростков рекомендации по питанию, '
              'физической активности и оценке массы тела следует '
              'подбирать совместно с педиатром.',
              style: TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 10),
          _buildWaterRecommendation(
            context,
            currentWeight,
            true,
          ),
        ],
      );
    }

    return Column(
      children: [
        _recommendationCard(
          context,
          Icons.restaurant_outlined,
          'Сбалансированное питание',
          'Старайтесь придерживаться разнообразного рациона '
              'и регулярного режима питания.',
        ),
        const SizedBox(height: 10),
        _recommendationCard(
          context,
          Icons.directions_walk_outlined,
          'Регулярная активность',
          'Выбирайте подходящую физическую активность '
              'и увеличивайте нагрузку постепенно.',
        ),
        const SizedBox(height: 10),
        _buildWaterRecommendation(
          context,
          currentWeight,
          false,
        ),
        const SizedBox(height: 10),
        _recommendationCard(
          context,
          Icons.monitor_weight_outlined,
          'Наблюдайте за динамикой',
          'Измеряйте вес в сопоставимых условиях и '
              'смотрите на долгосрочные изменения.',
        ),
        const SizedBox(height: 10),
        _recommendationCard(
          context,
          Icons.medical_services_outlined,
          'Обсуждайте результаты со специалистом',
          'При заметных изменениях веса или сомнениях '
              'обратитесь к медицинскому специалисту.',
        ),
      ],
    );
  }

  // ============================================================
  // ВОДНЫЙ БАЛАНС
  // ============================================================

  Widget _buildWaterRecommendation(
    BuildContext context,
    double? weightKg,
    bool isChild,
  ) {
    final colors = Theme.of(context).colorScheme;
    final waterMl = _calculateDailyWater(weightKg);

    if (isChild) {
      return AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.water_drop_outlined,
              color: colors.primary,
              size: 28,
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Потребность детей и подростков в жидкости '
                'зависит от возраста и других факторов. '
                'Используйте возрастные рекомендации '
                'и при необходимости проконсультируйтесь '
                'с педиатром.',
                style: TextStyle(height: 1.5),
              ),
            ),
          ],
        ),
      );
    }

    if (waterMl == null) {
      return AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.water_drop_outlined,
              color: colors.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Добавьте свой вес, чтобы рассчитать '
                'ориентировочное количество жидкости на сутки.',
                style: TextStyle(height: 1.5),
              ),
            ),
          ],
        ),
      );
    }

    final liters = waterMl / 1000;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.water_drop_outlined,
                  color: colors.primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Водный баланс',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Ориентир на сутки',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '${_formatNumber(liters)} л',
            style: TextStyle(
              color: colors.primary,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${waterMl.round()} мл жидкости в сутки',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: colors.outlineVariant),
          const SizedBox(height: 10),
          const Text(
            'Как поддерживать водный баланс',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _waterTip(
            context,
            Icons.local_drink_outlined,
            'Пейте регулярно в течение дня',
          ),
          _waterTip(
            context,
            Icons.wb_sunny_outlined,
            'Учитывайте жару и физическую активность',
          ),
          _waterTip(
            context,
            Icons.restaurant_outlined,
            'Помните, что часть жидкости поступает с пищей',
          ),
          const SizedBox(height: 8),
          Text(
            'Расчёт выполнен по условному ориентиру '
            '30 мл на 1 кг веса. Это не индивидуальная '
            'медицинская норма. Потребность зависит от '
            'питания, активности, климата и состояния здоровья. '
            'При ограничениях жидкости следуйте рекомендациям врача.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _waterTip(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recommendationCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary, size: 25),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ГРАФИКИ
  // ============================================================

  Widget _buildChartCard(
    BuildContext context, {
    required String title,
    required String unit,
    required List<double> values,
  }) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 130,
            width: double.infinity,
            child: values.length < 2
                ? Center(
                    child: Text(
                      values.isEmpty
                          ? 'Пока нет измерений за этот период'
                          : 'Добавьте ещё одно измерение для графика',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : CustomPaint(
                    painter: _BmiChartPainter(
                      values: values,
                      lineColor: colors.primary,
                      gridColor: colors.outlineVariant,
                    ),
                  ),
          ),
          if (values.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Начало: ${_formatNumber(values.first)}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                Text(
                  'Последнее: ${_formatNumber(values.last)}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // ИСТОРИЯ ИЗМЕРЕНИЙ
  // ============================================================

  Widget _buildHistory(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final history = store.measurements.reversed.toList();

    if (history.isEmpty) {
      return AppCard(
        child: Column(
          children: [
            Icon(
              Icons.monitor_weight_outlined,
              size: 32,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            const Text('История пока пуста'),
            const SizedBox(height: 5),
            Text(
              'Добавьте первое измерение, чтобы начать отслеживать динамику.',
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

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: history.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.monitor_weight_outlined,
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
                        _formatDate(item.date),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${_formatNumber(item.weightKg)} кг · '
                        '${item.heightCm.toStringAsFixed(0)} см',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatNumber(item.bmi),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      'ИМТ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ============================================================
// МОДЕЛЬ РЕЗУЛЬТАТА ДИАЛОГА
// ============================================================

class _BmiMeasurementInput {
  final double weightKg;
  final double heightCm;

  const _BmiMeasurementInput({
    required this.weightKg,
    required this.heightCm,
  });
}

// ============================================================
// ДИАЛОГ ДОБАВЛЕНИЯ ИЗМЕРЕНИЯ
// ============================================================

class _AddBmiMeasurementDialog extends StatefulWidget {
  final double? initialWeight;
  final double? initialHeight;

  const _AddBmiMeasurementDialog({
    this.initialWeight,
    this.initialHeight,
  });

  @override
  State<_AddBmiMeasurementDialog> createState() =>
      _AddBmiMeasurementDialogState();
}

class _AddBmiMeasurementDialogState
    extends State<_AddBmiMeasurementDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _weightController;
  late final TextEditingController _heightController;

  @override
  void initState() {
    super.initState();

    _weightController = TextEditingController(
      text: widget.initialWeight?.toString() ?? '',
    );

    _heightController = TextEditingController(
      text: widget.initialHeight?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  double? _parseValue(String? value) {
    if (value == null) return null;

    return double.tryParse(
      value.trim().replaceAll(',', '.'),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final weight = _parseValue(_weightController.text);
    final height = _parseValue(_heightController.text);

    if (weight == null || height == null) return;

    Navigator.of(context).pop(
      _BmiMeasurementInput(
        weightKg: weight,
        heightCm: height,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Новое измерение'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Вес',
                suffixText: 'кг',
              ),
              validator: (value) {
                final number = _parseValue(value);

                if (number == null ||
                    !number.isFinite ||
                    number <= 0 ||
                    number > 500) {
                  return 'Введите корректный вес';
                }

                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _heightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Рост',
                suffixText: 'см',
              ),
              validator: (value) {
                final number = _parseValue(value);

                if (number == null ||
                    !number.isFinite ||
                    number < 50 ||
                    number > 250) {
                  return 'Введите корректный рост';
                }

                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

// ============================================================
// ОТРИСОВКА ГРАФИКА
// ============================================================

class _BmiChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;

  _BmiChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.isEmpty) return;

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

    final range = maxValue - minValue;
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);

      final normalized = range == 0
          ? 0.5
          : (values[i] - minValue) / range;

      final y =
          size.height - normalized * (size.height - 20) - 10;

      points.add(Offset(x, y));
    }

    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);

    final pointPaint = Paint()..color = lineColor;

    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BmiChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}
