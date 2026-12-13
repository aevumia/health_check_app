
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/network/api_client.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import 'health_metric_model.dart';
import 'health_metric_service.dart';

class AddResultScreen extends StatefulWidget {
  final String? initialMetricName;
  final String? initialUnit;

  const AddResultScreen({
    super.key,
    this.initialMetricName,
    this.initialUnit,
  });

  @override
  State<AddResultScreen> createState() => _AddResultScreenState();
}

class _AddResultScreenState extends State<AddResultScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _unitController;

  final _valueController = TextEditingController();
  final _referenceRangeController = TextEditingController();
  final _laboratoryController = TextEditingController();
  final _notesController = TextEditingController();

  final HealthMetricService _metricService = HealthMetricService();

  DateTime _selectedDate = DateTime.now();

  bool _isSaving = false;
  bool _didPop = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.initialMetricName ?? '',
    );

    _unitController = TextEditingController(
      text: widget.initialUnit ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _valueController.dispose();
    _referenceRangeController.dispose();
    _laboratoryController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // ============================================================
  // ВЫБОР ДАТЫ
  // ============================================================

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Дата исследования',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );

    if (!mounted || date == null) return;

    setState(() {
      _selectedDate = date;
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  // ============================================================
  // ОБРАБОТКА ОШИБОК
  // ============================================================

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map && data['detail'] != null) {
        return data['detail'].toString();
      }

      if (error.response?.statusCode == 401) {
        return 'Сессия истекла. Войди в аккаунт заново.';
      }

      if (error.response?.statusCode == 403) {
        return 'Недостаточно прав для изменения профиля.';
      }

      if (error.response?.statusCode == 409) {
        return 'Такой показатель уже существует.';
      }

      if (error.response?.statusCode == 422) {
        return 'Сервер отклонил данные. Проверь введённые значения.';
      }

      return 'Не удалось сохранить результат. Проверь подключение.';
    }

    return error.toString();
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
  // ПОЛУЧЕНИЕ ЛИЧНОГО ПРОФИЛЯ
  // ============================================================

  Future<String> _getSelfProfileId() async {
    return _metricService.getSelfProfileId();
  }

  // ============================================================
  // ПАРСИНГ ЧИСЕЛ
  // ============================================================

  double? _parseDouble(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.'));
    }

    return null;
  }

  // ============================================================
  // ПОЛУЧЕНИЕ ИСТОРИИ ИМТ
  // ============================================================

  Future<List<Map<String, dynamic>>> _getBmiRecords(
    String profileId,
  ) async {
    final response = await ApiClient.instance.get<dynamic>(
      '/profiles/$profileId/bmi',
    );

    if (response.data is! List) {
      throw Exception('Некорректный формат истории ИМТ.');
    }

    final records = (response.data as List)
        .map(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();

    records.sort((a, b) {
      final dateA = DateTime.tryParse(
        a['measured_at']?.toString() ?? '',
      );

      final dateB = DateTime.tryParse(
        b['measured_at']?.toString() ?? '',
      );

      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateB.compareTo(dateA);
    });

    return records;
  }

  // ============================================================
  // ПОЛУЧЕНИЕ ПОСЛЕДНЕГО РОСТА
  // ============================================================

  Future<double> _getLatestHeight(String profileId) async {
    final records = await _getBmiRecords(profileId);

    if (records.isNotEmpty) {
      final height = _parseDouble(
        records.first['height_cm'],
      );

      if (height != null && height > 0) {
        return height;
      }
    }

    final localHeight = AppUserData.instance.user.heightCm;

    if (localHeight != null && localHeight > 0) {
      return localHeight;
    }

    throw Exception(
      'Сначала укажи рост в профиле, чтобы сохранить вес или ИМТ.',
    );
  }

  // ============================================================
  // СИНХРОНИЗАЦИЯ ПОСЛЕДНЕГО ИЗМЕРЕНИЯ С ПРОФИЛЕМ
  // ============================================================

  Future<void> _syncLatestBmiToUser(String profileId) async {
    final records = await _getBmiRecords(profileId);

    if (records.isEmpty) return;

    final latest = records.first;

    final height = _parseDouble(latest['height_cm']);
    final weight = _parseDouble(latest['weight_kg']);

    if (height == null ||
        weight == null ||
        height <= 0 ||
        weight <= 0) {
      throw Exception(
        'Не удалось получить последнее измерение ИМТ.',
      );
    }

    final user = AppUserData.instance.user;

    user.heightCm = height;
    user.weightKg = weight;

    AppUserData.instance.updateUser(user);
  }

  // ============================================================
  // СОХРАНЕНИЕ ИЗМЕРЕНИЯ ИМТ
  // ============================================================

  Future<void> _saveBmiMeasurement({
    required double enteredValue,
    required bool isBmi,
  }) async {
    final profileId = await _getSelfProfileId();

    final height = await _getLatestHeight(profileId);

    final weight = isBmi
        ? enteredValue * (height / 100) * (height / 100)
        : enteredValue;

    if (weight <= 0 || !weight.isFinite || weight > 500) {
      throw Exception('Получилось некорректное значение веса.');
    }

    final measuredAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      12,
    ).toUtc();

    await ApiClient.instance.post<dynamic>(
      '/profiles/$profileId/bmi',
      data: {
        'weight_kg': double.parse(weight.toStringAsFixed(2)),
        'height_cm': height,
        'measured_at': measuredAt.toIso8601String(),
      },
    );

    // Обновляем локальный профиль по последней записи backend.
    await _syncLatestBmiToUser(profileId);
  }

  // ============================================================
  // СОХРАНЕНИЕ ОБЫЧНОГО ЛАБОРАТОРНОГО ПОКАЗАТЕЛЯ
  // ============================================================

  Future<MetricResult> _saveLaboratoryResult({
    required String name,
    required String unit,
    required double value,
  }) async {
    final profileId = await _getSelfProfileId();

    final metric = await _metricService.getOrCreateMetric(
      profileId: profileId,
      name: name,
      unit: unit,
    );

    final savedResult = await _metricService.addMetricResult(
      profileId: profileId,
      metricId: metric.id,
      value: value,
      measuredAt: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        12,
      ),
      referenceRange: _referenceRangeController.text.trim(),
      laboratory: _laboratoryController.text.trim(),
      notes: _notesController.text.trim(),
    );

    return savedResult.copyWith(
      metricName: name,
      unit: unit,
    );
  }

  // ============================================================
  // СОХРАНЕНИЕ РЕЗУЛЬТАТА
  // ============================================================

  Future<void> _saveResult() async {
    if (_isSaving || _didPop) return;

    if (!_formKey.currentState!.validate()) return;

    final value = double.tryParse(
      _valueController.text.trim().replaceAll(',', '.'),
    );

    if (value == null || !value.isFinite) return;

    final name = _nameController.text.trim();
    final unit = _unitController.text.trim();
    final normalizedName = name.toLowerCase();

    final isWeight = normalizedName == 'вес';

    final isBmi = normalizedName == 'имт' ||
        normalizedName == 'индекс массы тела';

    if ((isWeight || isBmi) && value <= 0) {
      _showMessage('Значение должно быть больше нуля.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      late final MetricResult result;

      if (isWeight || isBmi) {
        await _saveBmiMeasurement(
          enteredValue: value,
          isBmi: isBmi,
        );

        final user = AppUserData.instance.user;

        final calculatedBmi = user.bmi;

        result = MetricResult(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          metricName: isBmi ? 'ИМТ' : name,
          unit: isBmi ? 'кг/м²' : unit,
          value: isBmi ? (calculatedBmi ?? value) : value,
          date: _selectedDate,
          referenceRange: _referenceRangeController.text.trim(),
          laboratory: _laboratoryController.text.trim(),
          notes: _notesController.text.trim(),
        );
      } else {
        result = await _saveLaboratoryResult(
          name: name,
          unit: unit,
          value: value,
        );
      }

      if (!mounted) return;

      _didPop = true;

      Navigator.pop<MetricResult>(context, result);
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
    } finally {
      if (mounted && !_didPop) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // ИНТЕРФЕЙС
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавить результат'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              const SectionHeader(
                title: 'Новый результат',
                subtitle:
                    'Внесите данные из лабораторного исследования '
                    'или медицинского документа',
              ),

              const SizedBox(height: 22),

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Название показателя'),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _nameController,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Например, гемоглобин',
                        prefixIcon: Icon(Icons.science_outlined),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().length < 2) {
                          return 'Введите название показателя';
                        }

                        if (value.trim().length > 255) {
                          return 'Максимум 255 символов';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Значение'),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _valueController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Например, 135',
                        prefixIcon:
                            Icon(Icons.monitor_heart_outlined),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Введите значение';
                        }

                        final parsed = double.tryParse(
                          value.trim().replaceAll(',', '.'),
                        );

                        if (parsed == null || !parsed.isFinite) {
                          return 'Введите корректное число';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Единица измерения'),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _unitController,
                      decoration: const InputDecoration(
                        hintText: 'Например, г/л, ммоль/л, %',
                        prefixIcon:
                            Icon(Icons.straighten_outlined),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Укажите единицу измерения';
                        }

                        if (value.trim().length > 50) {
                          return 'Максимум 50 символов';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Дата исследования'),

                    const SizedBox(height: 8),

                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _isSaving ? null : _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          prefixIcon:
                              Icon(Icons.calendar_today_outlined),
                          suffixIcon:
                              Icon(Icons.keyboard_arrow_down),
                        ),
                        child: Text(_formatDate(_selectedDate)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Дополнительная информация',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Референсный диапазон'),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _referenceRangeController,
                      decoration: const InputDecoration(
                        hintText: 'Например, 120–150',
                        prefixIcon: Icon(Icons.rule_outlined),
                      ),
                      validator: (value) {
                        if (value != null &&
                            value.trim().length > 100) {
                          return 'Максимум 100 символов';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Лаборатория или клиника'),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _laboratoryController,
                      decoration: const InputDecoration(
                        hintText: 'Например, ИНВИТРО',
                        prefixIcon:
                            Icon(Icons.local_hospital_outlined),
                      ),
                      validator: (value) {
                        if (value != null &&
                            value.trim().length > 255) {
                          return 'Максимум 255 символов';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Комментарий'),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _notesController,
                      minLines: 3,
                      maxLines: 5,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Дополнительные заметки...',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              AppCard(
                backgroundColor:
                    colors.secondaryContainer.withValues(alpha: 0.45),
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
                        'Переносите значения и единицы измерения '
                        'точно из лабораторного бланка. Референсные '
                        'интервалы могут отличаться в разных лабораториях. '
                        'Запись в приложении не заменяет консультацию врача.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed:
                      _isSaving || _didPop ? null : _saveResult,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _isSaving
                        ? 'Сохранение...'
                        : 'Сохранить результат',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ПОДПИСИ ПОЛЕЙ
  // ============================================================

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }
}
