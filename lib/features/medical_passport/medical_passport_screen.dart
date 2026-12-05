import 'package:flutter/material.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import 'medical_passport_model.dart';

class MedicalPassportScreen extends StatefulWidget {
  final MedicalPassport? initialPassport;

  const MedicalPassportScreen({
    super.key,
    this.initialPassport,
  });

  @override
  State<MedicalPassportScreen> createState() =>
      _MedicalPassportScreenState();
}

class _MedicalPassportScreenState
    extends State<MedicalPassportScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _allergiesController;
  late final TextEditingController _conditionsController;
  late final TextEditingController _medicationsController;
  late final TextEditingController _contactNameController;
  late final TextEditingController _contactPhoneController;
  late final TextEditingController _notesController;

  String _bloodGroup = '';
  String _rhFactor = '';

  bool _isEditing = false;

  final List<String> _bloodGroups = [
  'I (O)',
  'II (A)',
  'III (B)',
  'IV (AB)',
];

  @override
  void initState() {
    super.initState();

    final passport = widget.initialPassport ?? const MedicalPassport();

    _bloodGroup = _normalizeBloodGroup(passport.bloodGroup);
    _rhFactor = passport.rhFactor;

    _allergiesController =
        TextEditingController(text: passport.allergies);
    _conditionsController =
        TextEditingController(text: passport.chronicConditions);
    _medicationsController =
        TextEditingController(text: passport.medications);
    _contactNameController =
        TextEditingController(text: passport.emergencyContactName);
    _contactPhoneController =
        TextEditingController(text: passport.emergencyContactPhone);
    _notesController =
        TextEditingController(text: passport.additionalNotes);

    _isEditing = widget.initialPassport == null;
  }

  @override
  void dispose() {
    _allergiesController.dispose();
    _conditionsController.dispose();
    _medicationsController.dispose();
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: maxLines > 1,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBloodGroupFields() {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: _bloodGroup.isEmpty ? null : _bloodGroup,
          decoration: const InputDecoration(
            labelText: 'Группа крови',
            border: OutlineInputBorder(),
          ),
          hint: const Text('Выберите группу крови'),
          items: _bloodGroups.map((group) {
            return DropdownMenuItem(
              value: group,
              child: Text(group),
            );
          }).toList(),
          onChanged: _isEditing
              ? (value) {
                  setState(() {
                    _bloodGroup = value ?? '';
                  });
                }
              : null,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _rhFactor.isEmpty ? null : _rhFactor,
          decoration: const InputDecoration(
            labelText: 'Резус-фактор',
            border: OutlineInputBorder(),
          ),
          hint: const Text('Выберите резус-фактор'),
          items: const [
            DropdownMenuItem(
              value: 'Положительный (+)',
              child: Text('Положительный (+)'),
            ),
            DropdownMenuItem(
              value: 'Отрицательный (-)',
              child: Text('Отрицательный (-)'),
            ),
          ],
          onChanged: _isEditing
              ? (value) {
                  setState(() {
                    _rhFactor = value ?? '';
                  });
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildViewField(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? 'Не указано' : value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(title, icon),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passport = widget.initialPassport;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Медицинский паспорт'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    size: 38,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ваши медицинские данные',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Важная информация о здоровье в одном месте',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            SectionHeader(
              title: 'Основная информация',
              subtitle: 'Данные о группе крови и резус-факторе',
            ),
            const SizedBox(height: 12),
            AppCard(
              child: _isEditing
                  ? _buildBloodGroupFields()
                  : Column(
                      children: [
                        _buildViewField(
                          'Группа крови',
                          passport?.bloodGroup ?? '',
                        ),
                        _buildViewField(
                          'Резус-фактор',
                          passport?.rhFactor ?? '',
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 24),
            SectionHeader(title: 'Сведения о здоровье'),
            const SizedBox(height: 12),
            _buildContentCard(
              title: 'Аллергии',
              icon: Icons.warning_amber_outlined,
              children: [
                if (_isEditing)
                  _buildTextField(
                    label: 'Аллергические реакции',
                    controller: _allergiesController,
                    hint: 'Например: пыльца, лекарства, продукты',
                    maxLines: 3,
                  )
                else
                  _buildViewField(
                    'Аллергии',
                    passport?.allergies ?? '',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildContentCard(
              title: 'Хронические заболевания',
              icon: Icons.medical_information_outlined,
              children: [
                if (_isEditing)
                  _buildTextField(
                    label: 'Заболевания',
                    controller: _conditionsController,
                    hint: 'Укажите известные диагнозы',
                    maxLines: 3,
                  )
                else
                  _buildViewField(
                    'Заболевания',
                    passport?.chronicConditions ?? '',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildContentCard(
              title: 'Принимаемые препараты',
              icon: Icons.medication_outlined,
              children: [
                if (_isEditing)
                  _buildTextField(
                    label: 'Лекарства',
                    controller: _medicationsController,
                    hint: 'Название, дозировка и режим приёма',
                    maxLines: 3,
                  )
                else
                  _buildViewField(
                    'Препараты',
                    passport?.medications ?? '',
                  ),
              ],
            ),

            const SizedBox(height: 24),
            SectionHeader(
              title: 'Экстренный контакт',
              subtitle: 'Человек, с которым можно связаться в экстренной ситуации',
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  if (_isEditing) ...[
                    _buildTextField(
                      label: 'Имя контактного лица',
                      controller: _contactNameController,
                      hint: 'Например: Иван Иванов',
                    ),
                    _buildTextField(
                      label: 'Номер телефона',
                      controller: _contactPhoneController,
                      hint: '+7 (999) 000-00-00',
                      keyboardType: TextInputType.phone,
                    ),
                  ] else ...[
                    _buildViewField(
                      'Имя',
                      passport?.emergencyContactName ?? '',
                    ),
                    _buildViewField(
                      'Телефон',
                      passport?.emergencyContactPhone ?? '',
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
            SectionHeader(title: 'Дополнительная информация'),
            const SizedBox(height: 12),
            AppCard(
              child: _isEditing
                  ? _buildTextField(
                      label: 'Примечания',
                      controller: _notesController,
                      hint: 'Дополнительные сведения, которые важно знать врачу',
                      maxLines: 4,
                    )
                  : _buildViewField(
                      'Примечания',
                      passport?.additionalNotes ?? '',
                    ),
            ),

            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Указывайте только подтверждённые сведения. '
                    'Медицинский паспорт не заменяет медицинские документы '
                    'и консультацию врача.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _normalizeBloodGroup(String value) {
  final normalized = value.trim().toUpperCase();

  switch (normalized) {
    case 'I (0)':
    case 'I (O)':
    case '0':
    case 'O':
      return 'I (O)';

    case 'II (A)':
    case 'A':
      return 'II (A)';

    case 'III (B)':
    case 'B':
      return 'III (B)';

    case 'IV (AB)':
    case 'AB':
      return 'IV (AB)';

    default:
      return '';
  }
  }
}