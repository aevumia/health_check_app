
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/network/api_client.dart';
import '../../core/navigation/main_navigation.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _diseasesController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _emergencyController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  DateTime? birthDate;

  String gender = '';
  String bloodGroup = '';
  String rhesusFactor = '';

  bool isSaving = false;

  static const List<String> _bloodGroups = [
    'Не знаю',
    'I (0)',
    'II (A)',
    'III (B)',
    'IV (AB)',
  ];

  static const List<String> _genders = [
    'Мужской',
    'Женский',
  ];

  static const List<String> _rhesusFactors = [
    'Не знаю',
    'Положительный',
    'Отрицательный',
  ];

  @override
  void initState() {
    super.initState();

    final user = AppUserData.instance.user;

    _nameController.text = user.fullName;
    _phoneController.text = user.phone;
    _allergiesController.text = user.allergies;
    _diseasesController.text = user.chronicDiseases;
    _medicationsController.text = user.medications;
    _emergencyController.text = user.emergencyContact;

    _heightController.text = user.heightCm?.toString() ?? '';
    _weightController.text = user.weightKg?.toString() ?? '';

    birthDate = user.birthDate;
    gender = user.gender;

    bloodGroup = _bloodGroups.contains(user.bloodGroup)
        ? user.bloodGroup
        : '';

    rhesusFactor = _rhesusFactors.contains(user.rhesusFactor)
        ? user.rhesusFactor
        : '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _allergiesController.dispose();
    _diseasesController.dispose();
    _medicationsController.dispose();
    _emergencyController.dispose();
    _heightController.dispose();
    _weightController.dispose();

    super.dispose();
  }

  double? _parseMeasurement(String value) {
    final normalized = value.trim().replaceAll(',', '.');

    if (normalized.isEmpty) return null;

    return double.tryParse(normalized);
  }

  Future<bool> _shouldCreateBmiMeasurement({
    required String profileId,
    required double height,
    required double weight,
  }) async {
    final response = await ApiClient.instance.get<dynamic>(
      '/api/v1/profiles/$profileId/bmi',
    );

    final data = response.data;
    if (data is! List) {
      throw const FormatException(
        'Сервер вернул некорректную историю измерений ИМТ',
      );
    }

    if (data.isEmpty) return true;

    final records = data
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    // Находим последнее измерение по дате, не полагаясь на порядок API.
    final latestRecord = records.reduce((a, b) {
      final dateA = DateTime.parse(a['measured_at'].toString());
      final dateB = DateTime.parse(b['measured_at'].toString());
      return dateA.isAfter(dateB) ? a : b;
    });

    final previousHeight = double.tryParse(
      latestRecord['height_cm']?.toString() ?? '',
    );
    final previousWeight = double.tryParse(
      latestRecord['weight_kg']?.toString() ?? '',
    );

    // Если в старой записи нет одного из значений, создаём корректную запись.
    if (previousHeight == null || previousWeight == null) {
      return true;
    }

    // В БД значения хранятся с точностью до двух знаков.
    const precisionTolerance = 0.005;

    final heightChanged =
        (previousHeight - height).abs() >= precisionTolerance;
    final weightChanged =
        (previousWeight - weight).abs() >= precisionTolerance;

    return heightChanged || weightChanged;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  String _formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  int? get _age {
    if (birthDate == null) return null;

    final now = DateTime.now();

    var age = now.year - birthDate!.year;

    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month &&
            now.day < birthDate!.day)) {
      age--;
    }

    return age;
  }

  double? get _bmi {
    final height = _parseMeasurement(_heightController.text);
    final weight = _parseMeasurement(_weightController.text);

    if (height == null || weight == null || height <= 0) {
      return null;
    }

    final heightInMeters = height / 100;

    return weight / (heightInMeters * heightInMeters);
  }

  String get _bmiDescription {
    final value = _bmi;

    if (value == null) return '';

    if (_age != null && _age! < 18) {
      return 'Для несовершеннолетних используются отдельные нормы ИМТ.';
    }

    if (value < 18.5) return 'Недостаточная масса тела';
    if (value < 25) return 'Нормальная масса тела';
    if (value < 30) return 'Избыточная масса тела';

    return 'Ожирение по классификации ИМТ';
  }

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Выберите дату рождения',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      setState(() {
        birthDate = selectedDate;
      });
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите имя';
    }

    if (value.trim().length < 2) {
      return 'Имя должно содержать минимум 2 символа';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (value.trim().length > 32) {
      return 'Слишком длинный номер телефона';
    }

    return null;
  }

  String? _validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final height = _parseMeasurement(value);

    if (height == null || height < 30 || height > 250) {
      return 'Введите рост от 30 до 250 см';
    }

    return null;
  }

  String? _validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final weight = _parseMeasurement(value);

    if (weight == null || weight < 1 || weight > 500) {
      return 'Введите вес от 1 до 500 кг';
    }

    return null;
  }

  
Future<void> _saveProfile() async {
  if (isSaving) return;

  if (!_formKey.currentState!.validate()) return;

  if (birthDate == null || gender.isEmpty) {
    _showMessage('Укажите дату рождения и пол');
    return;
  }

  final height = _parseMeasurement(_heightController.text);
  final weight = _parseMeasurement(_weightController.text);

  if ((height == null) != (weight == null)) {
    _showMessage(
      'Для сохранения ИМТ необходимо указать и рост, и вес',
    );
    return;
  }

  setState(() {
    isSaving = true;
  });

  try {
    final api = ApiClient.instance;
    final oldUser = AppUserData.instance.user;

    final fullName = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    // Получаем доступные профили.
    final profilesResponse = await api.get<dynamic>(
      '/api/v1/profiles',
    );

    final profiles = (profilesResponse.data as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    final existingProfiles = profiles.where(
      (profile) => profile['profile_type'] == 'self',
    );

    String profileId;

    if (existingProfiles.isNotEmpty) {
      final existingProfile = existingProfiles.first;

      profileId = existingProfile['id']?.toString() ?? '';

      if (profileId.isEmpty) {
        throw Exception(
          'Не удалось получить ID существующего профиля',
        );
      }
    } else {
      // Создаём профиль, если его ещё нет.
      final profileResponse = await api.post<dynamic>(
        '/api/v1/profiles',
        data: {
          'full_name': fullName,
          'phone': phone.isEmpty ? null : phone,
          'birth_date': _formatApiDate(birthDate!),
          'gender': gender,
          'relation_type': null,
          'profile_type': 'self',
        },
      );

      final profile = Map<String, dynamic>.from(
        profileResponse.data as Map,
      );

      profileId = profile['id']?.toString() ?? '';

      if (profileId.isEmpty) {
        throw Exception(
          'Сервер не вернул ID созданного профиля',
        );
      }
    }

    // Сохраняем личные данные профиля.
    await api.patch<dynamic>(
      '/api/v1/profiles/$profileId',
      data: {
        'full_name': fullName,
        'phone': phone.isEmpty ? null : phone,
        'birth_date': _formatApiDate(birthDate!),
        'gender': gender,
      },
    );

    // Проверяем, нужно ли создавать новое измерение ИМТ.
    final shouldCreateBmiRecord =
        height != null && weight != null
            ? await _shouldCreateBmiMeasurement(
                profileId: profileId,
                height: height,
                weight: weight,
              )
            : false;

    final normalizedRh = switch (rhesusFactor) {
      'Положительный' => '+',
      'Отрицательный' => '-',
      _ => null,
    };

    // Сохраняем медицинскую карточку.
    await api.patch<dynamic>(
      '/api/v1/profiles/$profileId/medical',
      data: {
        'blood_group':
            bloodGroup.isEmpty || bloodGroup == 'Не знаю'
                ? null
                : bloodGroup,
        'rh_factor': normalizedRh,
        'allergies': _allergiesController.text.trim(),
        'chronic_conditions': _diseasesController.text.trim(),
        'medications': _medicationsController.text.trim(),
        'emergency_contact_phone':
            _emergencyController.text.trim().isEmpty
                ? null
                : _emergencyController.text.trim(),
      },
    );

    // Создаём BMI-запись, если значения изменились.
    if (shouldCreateBmiRecord) {
      await api.post<dynamic>(
        '/api/v1/profiles/$profileId/bmi',
        data: {
          'weight_kg': weight,
          'height_cm': height,
          'measured_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
    }

    // Обновляем локальную модель.
    final updatedUser = AppUser(
      profileId: profileId,
      fullName: fullName,
      email: oldUser.email,
      phone: phone,
      birthDate: birthDate,
      gender: gender,
      bloodGroup: bloodGroup == 'Не знаю' ? '' : bloodGroup,
      rhesusFactor: rhesusFactor,
      allergies: _allergiesController.text.trim(),
      chronicDiseases: _diseasesController.text.trim(),
      medications: _medicationsController.text.trim(),
      emergencyContact: _emergencyController.text.trim(),
      heightCm: height ?? oldUser.heightCm,
      weightKg: weight ?? oldUser.weightKg,
    );

    AppUserData.instance.updateUser(updatedUser);
    AppUserData.instance.isAuthenticated = true;

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const MainNavigation(),
      ),
      (route) => false,
    );
  } on DioException catch (error) {
    if (!mounted) return;

    final responseData = error.response?.data;

    String message =
        'Не удалось сохранить данные. Проверьте соединение с сервером';

    if (responseData is Map && responseData['detail'] != null) {
      final detail = responseData['detail'];

      message = detail is String ? detail : detail.toString();
    }

    _showMessage(message);
  } catch (error) {
    if (!mounted) return;

    _showMessage('Ошибка сохранения профиля: $error');
  } finally {
    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }
  }
}


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest
          .withValues(alpha: 0.35),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(title, subtitle: subtitle),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? suffixText,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _inputDecoration(
        label: label,
        hint: hint,
      ).copyWith(
        suffixText: suffixText,
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value.isEmpty ? null : value,
      isExpanded: true,
      decoration: _inputDecoration(label: label),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _selectBirthDate,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: _inputDecoration(
          label: 'Дата рождения',
          suffixIcon: const Icon(Icons.calendar_month_rounded),
        ),
        child: Text(
          birthDate == null
              ? 'Выберите дату'
              : _formatDate(birthDate!),
          style: TextStyle(
            color: birthDate == null
                ? Theme.of(context).hintColor
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildBmiPreview() {
    final value = _bmi;

    if (value == null) return const SizedBox.shrink();

    final isMinor = _age != null && _age! < 18;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.monitor_heart_outlined,
            color: Theme.of(context).colorScheme.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Индекс массы тела',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isMinor
                      ? value.toStringAsFixed(1)
                      : '${value.toStringAsFixed(1)} — $_bmiDescription',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Медицинский профиль'),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Text(
                'Расскажите о себе',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Заполните основные данные, чтобы приложение могло '
                'помогать вам следить за здоровьем.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 26),

              _buildSection(
                title: 'Личные данные',
                subtitle: 'Основная информация о владельце профиля',
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'ФИО',
                    hint: 'Например, Иван Иванов',
                    validator: _validateName,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Номер телефона',
                    hint: '+7 900 000-00-00',
                    keyboardType: TextInputType.phone,
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 14),
                  _buildDateField(),
                  const SizedBox(height: 14),
                  _buildDropdown(
                    label: 'Пол',
                    value: gender,
                    items: _genders,
                    onChanged: (value) {
                      setState(() => gender = value);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 18),

              _buildSection(
                title: 'Физические показатели',
                subtitle: 'Эти данные можно будет обновлять со временем',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _heightController,
                          label: 'Рост',
                          suffixText: 'см',
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _validateHeight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _weightController,
                          label: 'Вес',
                          suffixText: 'кг',
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _validateWeight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildBmiPreview(),
                ],
              ),

              const SizedBox(height: 18),

              _buildSection(
                title: 'Медицинские данные',
                subtitle: 'Информация, которая может быть важна врачу',
                children: [
                  _buildDropdown(
                    label: 'Группа крови',
                    value: bloodGroup,
                    items: _bloodGroups,
                    onChanged: (value) {
                      setState(() => bloodGroup = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildDropdown(
                    label: 'Резус-фактор',
                    value: rhesusFactor,
                    items: _rhesusFactors,
                    onChanged: (value) {
                      setState(() => rhesusFactor = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _allergiesController,
                    label: 'Аллергии',
                    hint: 'Укажите известные аллергии',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _diseasesController,
                    label: 'Хронические заболевания',
                    hint: 'Укажите заболевания, если есть',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _medicationsController,
                    label: 'Принимаемые препараты',
                    hint: 'Название и дозировка',
                    maxLines: 3,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              _buildSection(
                title: 'Экстренный контакт',
                subtitle: 'Номер человека, с которым можно связаться',
                children: [
                  _buildTextField(
                    controller: _emergencyController,
                    label: 'Телефон экстренного контакта',
                    hint: '+7 900 000-00-00',
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),

              const SizedBox(height: 26),

              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: isSaving ? null : _saveProfile,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Сохранить и продолжить',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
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
}
