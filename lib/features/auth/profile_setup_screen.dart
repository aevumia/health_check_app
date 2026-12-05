
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/navigation/main_navigation.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController allergiesController;
  late final TextEditingController diseasesController;
  late final TextEditingController medicationsController;
  late final TextEditingController emergencyController;
  late final TextEditingController heightController;
  late final TextEditingController weightController;

  DateTime? birthDate;
  String gender = '';
  String bloodGroup = '';
  String rhesusFactor = '';

  @override
  void initState() {
    super.initState();

    final user = AppUserData.instance.user;

    nameController = TextEditingController(text: user.fullName);
    phoneController = TextEditingController(text: user.phone);
    allergiesController = TextEditingController(text: user.allergies);
    diseasesController = TextEditingController(text: user.chronicDiseases);
    medicationsController = TextEditingController(text: user.medications);
    emergencyController =
        TextEditingController(text: user.emergencyContact);

    heightController = TextEditingController(
      text: user.heightCm?.toString() ?? '',
    );

    weightController = TextEditingController(
      text: user.weightKg?.toString() ?? '',
    );

    birthDate = user.birthDate;
    gender = user.gender;
    bloodGroup = user.bloodGroup;
    rhesusFactor = user.rhesusFactor;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    allergiesController.dispose();
    diseasesController.dispose();
    medicationsController.dispose();
    emergencyController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  double? _parseMeasurement(String value) {
    final normalized = value.trim().replaceAll(',', '.');

    if (normalized.isEmpty) return null;

    return double.tryParse(normalized);
  }

  String? _validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final height = _parseMeasurement(value);

    if (height == null) {
      return 'Введите корректное значение';
    }

    if (height < 30 || height > 250) {
      return 'Укажите рост от 30 до 250 см';
    }

    return null;
  }

  String? _validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final weight = _parseMeasurement(value);

    if (weight == null) {
      return 'Введите корректное значение';
    }

    if (weight < 1 || weight > 500) {
      return 'Укажите вес от 1 до 500 кг';
    }

    return null;
  }

  Future<void> _selectBirthDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Выберите дату рождения',
    );

    if (selected != null) {
      setState(() => birthDate = selected);
    }
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    if (birthDate == null || gender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Укажите дату рождения и пол'),
        ),
      );
      return;
    }

    final oldUser = AppUserData.instance.user;

    final height = _parseMeasurement(heightController.text);
    final weight = _parseMeasurement(weightController.text);

    AppUserData.instance.updateUser(
      AppUser(
        fullName: nameController.text.trim(),
        email: oldUser.email,
        phone: phoneController.text.trim(),
        birthDate: birthDate,
        gender: gender,
        bloodGroup: bloodGroup,
        rhesusFactor: rhesusFactor,
        allergies: allergiesController.text.trim(),
        chronicDiseases: diseasesController.text.trim(),
        medications: medicationsController.text.trim(),
        emergencyContact: emergencyController.text.trim(),
        heightCm: height,
        weightKg: weight,
      ),
    );

    AppUserData.instance.isAuthenticated = true;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const MainNavigation(),
      ),
      (route) => false,
    );
  }

  String _dateText() {
    if (birthDate == null) {
      return 'Выберите дату рождения';
    }

    final date = birthDate!;

    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _buildBmiPreview() {
    final colors = Theme.of(context).colorScheme;

    final height = _parseMeasurement(heightController.text);
    final weight = _parseMeasurement(weightController.text);

    if (height == null || weight == null || height <= 0 || weight <= 0) {
      return const SizedBox.shrink();
    }

    if (birthDate == null) {
      return const SizedBox.shrink();
    }


    // Возраст рассчитываем непосредственно по выбранной дате,
    // поскольку профиль ещё не сохранён.
    final now = DateTime.now();
    var age = now.year - birthDate!.year;

    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }

    if (age < 18) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: colors.onSecondaryContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Для пользователей младше 18 лет ИМТ оценивается '
                'по возрастно-половым показателям. '
                'Взрослые нормы здесь не применяются.',
                style: TextStyle(
                  color: colors.onSecondaryContainer,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final heightInMeters = height / 100;
    final bmi = weight / (heightInMeters * heightInMeters);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.monitor_weight_outlined,
            size: 30,
            color: colors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ваш ИМТ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  bmi.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Расчётный показатель. Сам по себе не является диагнозом.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Медицинский профиль'),
        automaticallyImplyLeading: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    color: colors.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Расскажите немного о себе. '
                      'Эти данные помогут организовать ваш медицинский профиль.',
                      style: TextStyle(
                        color: colors.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            _sectionTitle('Личная информация'),

            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'ФИО',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите ваше имя';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Номер телефона',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),

            const SizedBox(height: 14),

            InkWell(
              onTap: _selectBirthDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Дата рождения',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(_dateText()),
              ),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: gender.isEmpty ? null : gender,
              decoration: const InputDecoration(
                labelText: 'Пол',
                prefixIcon: Icon(Icons.wc_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Женский',
                  child: Text('Женский'),
                ),
                DropdownMenuItem(
                  value: 'Мужской',
                  child: Text('Мужской'),
                ),
                DropdownMenuItem(
                  value: 'Не указывать',
                  child: Text('Не указывать'),
                ),
              ],
              onChanged: (value) {
                setState(() => gender = value ?? '');
              },
            ),

            const SizedBox(height: 28),

            _sectionTitle('Показатели тела'),

            TextFormField(
              controller: heightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Рост',
                hintText: 'Например, 172',
                suffixText: 'см',
                prefixIcon: Icon(Icons.height),
              ),
              validator: _validateHeight,
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Вес',
                hintText: 'Например, 65,5',
                suffixText: 'кг',
                prefixIcon: Icon(Icons.monitor_weight_outlined),
              ),
              validator: _validateWeight,
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 14),

            _buildBmiPreview(),

            const SizedBox(height: 28),

            _sectionTitle('Медицинская информация'),

            DropdownButtonFormField<String>(
              initialValue: bloodGroup.isEmpty ? null : bloodGroup,
              decoration: const InputDecoration(
                labelText: 'Группа крови',
                prefixIcon: Icon(Icons.bloodtype_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'I (O)',
                  child: Text('I (O)'),
                ),
                DropdownMenuItem(
                  value: 'II (A)',
                  child: Text('II (A)'),
                ),
                DropdownMenuItem(
                  value: 'III (B)',
                  child: Text('III (B)'),
                ),
                DropdownMenuItem(
                  value: 'IV (AB)',
                  child: Text('IV (AB)'),
                ),
                DropdownMenuItem(
                  value: 'Не знаю',
                  child: Text('Не знаю'),
                ),
              ],
              onChanged: (value) {
                setState(() => bloodGroup = value ?? '');
              },
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: rhesusFactor.isEmpty ? null : rhesusFactor,
              decoration: const InputDecoration(
                labelText: 'Резус-фактор',
                prefixIcon: Icon(Icons.water_drop_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Положительный',
                  child: Text('Положительный'),
                ),
                DropdownMenuItem(
                  value: 'Отрицательный',
                  child: Text('Отрицательный'),
                ),
                DropdownMenuItem(
                  value: 'Не знаю',
                  child: Text('Не знаю'),
                ),
              ],
              onChanged: (value) {
                setState(() => rhesusFactor = value ?? '');
              },
            ),

            const SizedBox(height: 14),

            TextField(
              controller: allergiesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Аллергии',
                hintText: 'Например, пыльца, лекарства...',
                prefixIcon: Icon(Icons.warning_amber_outlined),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: diseasesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Хронические заболевания',
                hintText: 'Если есть',
                prefixIcon: Icon(Icons.medical_information_outlined),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: medicationsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Постоянные лекарства',
                hintText: 'Название и дозировка, если применимо',
                prefixIcon: Icon(Icons.medication_outlined),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle('Экстренная информация'),

            TextField(
              controller: emergencyController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Контакт близкого человека',
                hintText: 'Номер телефона',
                prefixIcon: Icon(Icons.contact_emergency_outlined),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Медицинские сведения заполняются добровольно. '
              'Указывайте только достоверную информацию. '
              'При необходимости её можно будет изменить в профиле.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _saveProfile,
                child: const Text('Сохранить и продолжить'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
