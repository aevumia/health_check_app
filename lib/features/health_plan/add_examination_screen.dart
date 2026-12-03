
import 'package:flutter/material.dart';

class AddExaminationScreen extends StatefulWidget {
  final String? initialTitle;
  final String? initialCategory;

  const AddExaminationScreen({
    super.key,
    this.initialTitle,
    this.initialCategory,
  });

  @override
  State<AddExaminationScreen> createState() =>
      _AddExaminationScreenState();
}

class _AddExaminationScreenState
    extends State<AddExaminationScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  final TextEditingController _doctorController =
      TextEditingController();
  final TextEditingController _clinicController =
      TextEditingController();
  final TextEditingController _notesController =
      TextEditingController();

  final List<String> _categories = [
    'Анализы',
    'Врачи',
    'Инструментальная диагностика',
    'Профилактические осмотры',
  ];

  final List<String> _statuses = [
    'Запланировано',
    'Выполнено',
    'Просрочено',
  ];

  late String _selectedCategory;
  String _selectedStatus = 'Запланировано';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.initialTitle ?? '',
    );

    _selectedCategory =
        _categories.contains(widget.initialCategory)
            ? widget.initialCategory!
            : _categories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _clinicController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Выберите дату обследования',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _saveExamination() {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите дату обследования'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final result = AddExaminationResult(
      title: _titleController.text.trim(),
      category: _selectedCategory,
      date: _selectedDate!,
      status: _selectedStatus,
      doctor: _doctorController.text.trim(),
      clinic: _clinicController.text.trim(),
      notes: _notesController.text.trim(),
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text(
          'Новое обследование',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 19,
          ),
        ),
        backgroundColor: colors.surface,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIntro(theme),
                const SizedBox(height: 26),

                _buildSectionTitle(
                  theme,
                  'Основная информация',
                  'Обязательные поля',
                ),
                const SizedBox(height: 16),

                _buildLabel(theme, 'Название обследования *'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _inputDecoration(
                    theme,
                    hint: 'Например, общий анализ крови',
                    icon: Icons.medical_information_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Введите название обследования';
                    }
                    if (value.trim().length < 2) {
                      return 'Название слишком короткое';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),
                _buildLabel(theme, 'Категория *'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  isExpanded: true,
                  decoration: _inputDecoration(
                    theme,
                    hint: 'Выберите категорию',
                    icon: Icons.category_outlined,
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(
                        category,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 26),
                _buildSectionTitle(
                  theme,
                  'Дата и статус',
                  'Когда планируется обследование',
                ),
                const SizedBox(height: 16),

                _buildLabel(theme, 'Дата обследования *'),
                const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: _inputDecoration(
                      theme,
                      hint: 'Выберите дату',
                      icon: Icons.calendar_month_outlined,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedDate == null
                                ? 'Выберите дату'
                                : _formatDate(_selectedDate!),
                            style: TextStyle(
                              fontSize: 14,
                              color: _selectedDate == null
                                  ? colors.onSurfaceVariant
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),
                _buildLabel(theme, 'Статус *'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  isExpanded: true,
                  decoration: _inputDecoration(
                    theme,
                    hint: 'Выберите статус',
                    icon: Icons.flag_outlined,
                  ),
                  items: _statuses.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 26),
                _buildSectionTitle(
                  theme,
                  'Дополнительная информация',
                  'Можно заполнить позже',
                ),
                const SizedBox(height: 16),

                _buildLabel(theme, 'Врач или специалист'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _doctorController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    theme,
                    hint: 'ФИО врача',
                    icon: Icons.person_outline,
                  ),
                ),

                const SizedBox(height: 18),
                _buildLabel(theme, 'Медицинское учреждение'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _clinicController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _inputDecoration(
                    theme,
                    hint: 'Название клиники или лаборатории',
                    icon: Icons.local_hospital_outlined,
                  ),
                ),

                const SizedBox(height: 18),
                _buildLabel(theme, 'Заметки'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notesController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 4,
                  maxLines: 6,
                  decoration: _inputDecoration(
                    theme,
                    hint: 'Дополнительная информация...',
                    icon: Icons.notes_outlined,
                  ).copyWith(
                    alignLabelWithHint: true,
                  ),
                ),

                const SizedBox(height: 24),
                _buildHint(theme),
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _saveExamination,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Сохранить обследование'),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Отмена'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Добавьте обследование',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Заполните информацию, чтобы сохранить '
          'обследование в своём плане здоровья.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(
    ThemeData theme,
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(ThemeData theme, String text) {
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration(
    ThemeData theme, {
    required String hint,
    required IconData icon,
  }) {
    final colors = theme.colorScheme;

    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        size: 20,
        color: colors.onSurfaceVariant,
      ),
      filled: true,
      fillColor: colors.surfaceContainerHighest.withValues(
        alpha: 0.35,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: colors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: colors.error,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: colors.error,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildHint(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFDDF0E9).withValues(
          alpha: theme.brightness == Brightness.dark ? 0.12 : 0.8,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: Color(0xFF247C69),
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Вы сможете дополнить информацию об обследовании '
              'позже. Не указывайте здесь пароли, данные '
              'банковских карт или другую лишнюю конфиденциальную информацию.',
              style: theme.textTheme.bodySmall?.copyWith(
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddExaminationResult {
  final String title;
  final String category;
  final DateTime date;
  final String status;
  final String doctor;
  final String clinic;
  final String notes;

  const AddExaminationResult({
    required this.title,
    required this.category,
    required this.date,
    required this.status,
    required this.doctor,
    required this.clinic,
    required this.notes,
  });
}
