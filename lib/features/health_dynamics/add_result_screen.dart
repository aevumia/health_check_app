import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import 'health_metric_model.dart';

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
  final _laboratoryController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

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
    _laboratoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Дата сдачи анализа',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );

    if (date == null || !mounted) return;

    setState(() {
      _selectedDate = date;
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  void _saveResult() {
    if (!_formKey.currentState!.validate()) return;

    final value = double.tryParse(
      _valueController.text.trim().replaceAll(',', '.'),
    );

    if (value == null) return;

    setState(() {
      _isSaving = true;
    });

    final result = MetricResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      metricName: _nameController.text.trim(),
      unit: _unitController.text.trim(),
      value: value,
      date: _selectedDate,
      laboratory: _laboratoryController.text.trim(),
      notes: _notesController.text.trim(),
    );

    Navigator.pop(context, result);
  }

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
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Например, гемоглобин',
                        prefixIcon: Icon(Icons.science_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Введите название показателя';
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
                        prefixIcon: Icon(Icons.monitor_heart_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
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
                        prefixIcon: Icon(Icons.straighten_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Укажите единицу измерения';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Дата исследования'),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                          suffixIcon: Icon(Icons.keyboard_arrow_down),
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

                    _fieldLabel('Лаборатория или клиника'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _laboratoryController,
                      decoration: const InputDecoration(
                        hintText: 'Например, ИНВИТРО',
                        prefixIcon: Icon(Icons.local_hospital_outlined),
                      ),
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Комментарий'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      minLines: 3,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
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
                backgroundColor: colors.secondaryContainer.withValues(
                  alpha: 0.45,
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
                  onPressed: _isSaving ? null : _saveResult,
                  icon: const Icon(Icons.check),
                  label: const Text('Сохранить результат'),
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