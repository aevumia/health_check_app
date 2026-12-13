
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import 'vaccination_model.dart';
import 'vaccination_service.dart';

class AddVaccinationScreen extends StatefulWidget {
  const AddVaccinationScreen({super.key});

  @override
  State<AddVaccinationScreen> createState() =>
      _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends State<AddVaccinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  String selectedStatus = 'Запланирована';

  bool _isSaving = false;

  final statuses = [
    'Запланирована',
    'Выполнена',
    'Просрочена',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _diseaseController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get formattedDate {
    return '${selectedDate.day.toString().padLeft(2, '0')}.'
        '${selectedDate.month.toString().padLeft(2, '0')}.'
        '${selectedDate.year}';
  }

  String get apiStatus {
    switch (selectedStatus) {
      case 'Выполнена':
        return 'completed';
      case 'Просрочена':
        return 'overdue';
      case 'Запланирована':
      default:
        return 'planned';
    }
  }

  Future<void> _selectDate() async {
    if (_isSaving) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (!mounted || picked == null) return;

    setState(() => selectedDate = picked);
  }

  Future<void> _save() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    final profileId = AppUserData.instance.user.profileId;

    if (profileId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Не удалось определить профиль пользователя. '
            'Попробуйте войти в аккаунт повторно.',
          ),
        ),
      );
      return;
    }

    final vaccination = Vaccination(
      id: '',
      profileId: profileId,
      name: _nameController.text.trim(),
      disease: _diseaseController.text.trim(),
      date: selectedDate,
      status: apiStatus,
      dose: _doseController.text.trim(),
      notes: _notesController.text.trim(),
    );

    setState(() => _isSaving = true);

    try {
      final createdVaccination =
          await VaccinationService.instance.createVaccination(
        vaccination,
      );

      if (!mounted) return;

      setState(() => _isSaving = false);

      Navigator.pop(context, createdVaccination);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      final message = error
          .toString()
          .replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось сохранить прививку: $message'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Новая прививка'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SectionHeader(
                title: 'Информация о вакцинации',
                subtitle: 'Заполните сведения о прививке',
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      enabled: !_isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Название прививки',
                        hintText: 'Например, вакцинация от гриппа',
                        prefixIcon: Icon(Icons.vaccines_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Введите название прививки';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _diseaseController,
                      enabled: !_isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Заболевание',
                        hintText: 'От какого заболевания',
                        prefixIcon: Icon(
                          Icons.medical_information_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Укажите заболевание';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _doseController,
                      enabled: !_isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Доза или этап',
                        hintText: 'Например, первая доза',
                        prefixIcon: Icon(
                          Icons.format_list_numbered,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Дата и статус',
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.calendar_month_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Дата вакцинации'),
                      subtitle: Text(formattedDate),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _selectDate,
                    ),
                    const Divider(),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Статус',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: statuses.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(
                                  () => selectedStatus = value,
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Дополнительная информация',
              ),
              const SizedBox(height: 12),
              AppCard(
                child: TextFormField(
                  controller: _notesController,
                  enabled: !_isSaving,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Производитель, медицинская организация, '
                        'реакция на вакцину и другие заметки',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.check),
                label: Text(
                  _isSaving
                      ? 'Сохранение...'
                      : 'Сохранить прививку',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
