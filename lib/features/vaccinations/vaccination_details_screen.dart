
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'vaccination_model.dart';
import 'vaccination_service.dart';

class VaccinationDetailsScreen extends StatefulWidget {
  final Vaccination vaccination;

  const VaccinationDetailsScreen({
    super.key,
    required this.vaccination,
  });

  @override
  State<VaccinationDetailsScreen> createState() =>
      _VaccinationDetailsScreenState();
}

class _VaccinationDetailsScreenState
    extends State<VaccinationDetailsScreen> {
  late Vaccination _vaccination;

  bool _isDeleting = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _vaccination = widget.vaccination;
  }

  String get formattedDate {
    final date = _vaccination.date;
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'planned':
        return 'Запланирована';
      case 'completed':
        return 'Выполнена';
      case 'overdue':
        return 'Просрочена';
      default:
        return status;
    }
  }

  Future<void> _editVaccination() async {
    if (_isEditing || _isDeleting) return;

    final editedVaccination = await showDialog<Vaccination>(
      context: context,
      builder: (_) {
        return _VaccinationEditDialog(
          vaccination: _vaccination,
        );
      },
    );

    if (!mounted || editedVaccination == null) return;

    setState(() => _isEditing = true);

    try {
      final updated = await VaccinationService.instance
          .updateVaccination(editedVaccination);

      if (!mounted) return;

      setState(() {
        _vaccination = updated;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Прививка успешно обновлена'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isEditing = false);

      _showError('Не удалось обновить прививку', error);
    }
  }

  Future<void> _deleteVaccination() async {
    if (_isDeleting || _isEditing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить прививку?'),
          content: Text(
            'Запись «${_vaccination.name}» будет удалена. '
            'Это действие нельзя отменить.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    if (_vaccination.profileId.trim().isEmpty ||
        _vaccination.id.trim().isEmpty) {
      _showError(
        'Не удалось удалить прививку',
        'Отсутствует идентификатор записи или профиля.',
      );
      return;
    }

    setState(() => _isDeleting = true);

    try {
      await VaccinationService.instance.deleteVaccination(
        _vaccination.profileId,
        _vaccination.id,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isDeleting = false);

      _showError('Не удалось удалить прививку', error);
    }
  }

  void _showError(String title, Object error) {
    final message = error
        .toString()
        .replaceFirst('Exception: ', '');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Информация о прививке'),
        actions: [
          IconButton(
            tooltip: 'Редактировать',
            onPressed: _isEditing || _isDeleting
                ? null
                : _editVaccination,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Удалить',
            onPressed: _isEditing || _isDeleting
                ? null
                : _deleteVaccination,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          Icons.vaccines_outlined,
                          color: colors.primary,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _vaccination.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _vaccination.disease,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      StatusBadge(
                        label: _statusLabel(_vaccination.status),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Сведения'),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    children: [
                      _detailRow(context, 'Дата', formattedDate),
                      _detailRow(
                        context,
                        'Заболевание',
                        _vaccination.disease,
                      ),
                      _detailRow(
                        context,
                        'Доза / этап',
                        _vaccination.dose.isEmpty
                            ? 'Не указано'
                            : _vaccination.dose,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Примечания'),
                const SizedBox(height: 12),
                AppCard(
                  child: Text(
                    _vaccination.notes.isEmpty
                        ? 'Дополнительная информация не добавлена.'
                        : _vaccination.notes,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AppCard(
                  backgroundColor: colors.surfaceContainerHighest,
                  borderColor: colors.surfaceContainerHighest,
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
                          'Сроки и необходимость вакцинации '
                          'определяются индивидуально медицинским '
                          'специалистом. Информация в приложении '
                          'не заменяет консультацию врача.',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_isEditing || _isDeleting)
              Positioned.fill(
                child: ColoredBox(
                  color: colors.scrim.withValues(alpha: 0.15),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String title,
    String value,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VaccinationEditDialog extends StatefulWidget {
  final Vaccination vaccination;

  const _VaccinationEditDialog({
    required this.vaccination,
  });

  @override
  State<_VaccinationEditDialog> createState() =>
      _VaccinationEditDialogState();
}

class _VaccinationEditDialogState
    extends State<_VaccinationEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _diseaseController;
  late final TextEditingController _doseController;
  late final TextEditingController _notesController;

  final _formKey = GlobalKey<FormState>();

  late DateTime _selectedDate;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();

    final vaccination = widget.vaccination;

    _nameController = TextEditingController(
      text: vaccination.name,
    );

    _diseaseController = TextEditingController(
      text: vaccination.disease,
    );

    _doseController = TextEditingController(
      text: vaccination.dose,
    );

    _notesController = TextEditingController(
      text: vaccination.notes,
    );

    _selectedDate = vaccination.date;
    _selectedStatus = _statusLabel(vaccination.status);
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Выполнена';
      case 'overdue':
        return 'Просрочена';
      case 'planned':
      default:
        return 'Запланирована';
    }
  }

  String _apiStatus(String label) {
    switch (label) {
      case 'Выполнена':
        return 'completed';
      case 'Просрочена':
        return 'overdue';
      default:
        return 'planned';
    }
  }

  String get _formattedDate {
    return '${_selectedDate.day.toString().padLeft(2, '0')}.'
        '${_selectedDate.month.toString().padLeft(2, '0')}.'
        '${_selectedDate.year}';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final result = widget.vaccination.copyWith(
      name: _nameController.text.trim(),
      disease: _diseaseController.text.trim(),
      dose: _doseController.text.trim(),
      notes: _notesController.text.trim(),
      date: _selectedDate,
      status: _apiStatus(_selectedStatus),
    );

    FocusScope.of(context).unfocus();

    Navigator.of(context).pop(result);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _selectedDate = picked;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _diseaseController.dispose();
    _doseController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Редактировать прививку'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название прививки',
                prefixIcon: Icon(Icons.vaccines_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите название прививки';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _diseaseController,
              decoration: const InputDecoration(
                labelText: 'Заболевание',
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
            const SizedBox(height: 14),
            TextFormField(
              controller: _doseController,
              decoration: const InputDecoration(
                labelText: 'Доза или этап',
                prefixIcon: Icon(
                  Icons.format_list_numbered,
                ),
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.calendar_month_outlined,
              ),
              title: const Text('Дата вакцинации'),
              subtitle: Text(_formattedDate),
              trailing: const Icon(Icons.chevron_right),
              onTap: _selectDate,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Статус',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Запланирована',
                  child: Text('Запланирована'),
                ),
                DropdownMenuItem(
                  value: 'Выполнена',
                  child: Text('Выполнена'),
                ),
                DropdownMenuItem(
                  value: 'Просрочена',
                  child: Text('Просрочена'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedStatus = value;
                });
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Примечания',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pop();
          },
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
