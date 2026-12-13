
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import 'epidemic_risk_model.dart';
import 'epidemic_risk_options.dart';
import 'epidemic_risk_service.dart';

class EpidemicRiskScreen extends StatefulWidget {
  final String profileId;

  const EpidemicRiskScreen({
    super.key,
    required this.profileId,
  });

  @override
  State<EpidemicRiskScreen> createState() =>
      _EpidemicRiskScreenState();
}

class _EpidemicRiskScreenState extends State<EpidemicRiskScreen> {
  final _formKey = GlobalKey<FormState>();

  final _regionController = TextEditingController();
  final _countryCodeController = TextEditingController();
  final _destinationRegionController = TextEditingController();
  final _departureDateController = TextEditingController();
  final _returnDateController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _travelPlanned = false;
  bool _exposureConfirmed = false;
  bool _vaccinationHistoryUnknown = false;

  final Set<String> _professions = {};
  final Set<String> _activities = {};
  final Set<String> _outdoorActivities = {};
  final Set<String> _animalContacts = {};
  final Set<String> _contactDiseases = {};
  final Set<String> _medicalRiskFactors = {};
  final Set<String> _pastInfections = {};
  final Set<String> _knownVaccinations = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _regionController.dispose();
    _countryCodeController.dispose();
    _destinationRegionController.dispose();
    _departureDateController.dispose();
    _returnDateController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is! Map) return {};

    return Map<String, dynamic>.from(value);
  }

  List<String> _asStringList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<String>()
        .toList();
  }

  Future<void> _loadProfile() async {
    try {
      final profile =
          await EpidemicRiskService.instance.getProfile(
        widget.profileId,
      );

      if (!mounted) return;

      final answers = profile.answers;

      final occupational = _asMap(answers['occupational']);
      final travel = _asMap(answers['travel']);
      final regional = _asMap(answers['regional_exposure']);
      final contacts = _asMap(answers['contacts']);
      final history = _asMap(answers['history']);

      final destinations = travel['destinations'];

      if (destinations is List && destinations.isNotEmpty) {
        final destination = _asMap(destinations.first);

        _countryCodeController.text =
            destination['country_code']?.toString() ?? '';
        _destinationRegionController.text =
            destination['region']?.toString() ?? '';
        _departureDateController.text =
            destination['departure_date']?.toString() ?? '';
        _returnDateController.text =
            destination['return_date']?.toString() ?? '';
      }

      setState(() {
        _regionController.text = profile.region ?? '';

        _professions.addAll(
          _asStringList(occupational['professions']),
        );
        _activities.addAll(
          _asStringList(occupational['activities']),
        );
        _outdoorActivities.addAll(
          _asStringList(regional['outdoor_activities']),
        );
        _animalContacts.addAll(
          _asStringList(regional['animal_contacts']),
        );
        _contactDiseases.addAll(
          _asStringList(contacts['diseases']),
        );
        _medicalRiskFactors.addAll(
          _asStringList(answers['medical_risk_factors']),
        );
        _pastInfections.addAll(
          _asStringList(history['past_infections']),
        );
        _knownVaccinations.addAll(
          _asStringList(history['known_vaccinations']),
        );

        _travelPlanned = travel['planned'] == true;
        _exposureConfirmed =
            contacts['exposure_confirmed'] == true;
        _vaccinationHistoryUnknown =
            history['vaccination_history_unknown'] == true;

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Map<String, dynamic> _buildAnswers() {
    final destinations = <Map<String, dynamic>>[];

    final countryCode =
        _countryCodeController.text.trim().toUpperCase();

    final destinationRegion =
        _destinationRegionController.text.trim();

    final departureDate =
        _departureDateController.text.trim();

    final returnDate =
        _returnDateController.text.trim();

    if (countryCode.isNotEmpty) {
      destinations.add({
        'country_code': countryCode,
        'region': destinationRegion.isEmpty
            ? null
            : destinationRegion,
        'departure_date':
            departureDate.isEmpty ? null : departureDate,
        'return_date':
            returnDate.isEmpty ? null : returnDate,
      });
    }

    return {
      'occupational': {
        'professions': _professions.toList(),
        'activities': _activities.toList(),
      },
      'travel': {
        'planned': _travelPlanned,
        'destinations': destinations,
      },
      'regional_exposure': {
        'outdoor_activities': _outdoorActivities.toList(),
        'animal_contacts': _animalContacts.toList(),
      },
      'contacts': {
        'diseases': _contactDiseases.toList(),
        'exposure_confirmed': _exposureConfirmed,
      },
      'medical_risk_factors': _medicalRiskFactors.toList(),
      'history': {
        'past_infections': _pastInfections.toList(),
        'known_vaccinations': _knownVaccinations.toList(),
        'vaccination_history_unknown':
            _vaccinationHistoryUnknown,
      },
    };
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final profile = EpidemicRiskProfile(
        id: '',
        profileId: widget.profileId,
        region: _regionController.text.trim().isEmpty
            ? null
            : _regionController.text.trim(),
        answers: _buildAnswers(),
      );

      await EpidemicRiskService.instance.saveProfile(profile);

      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Анкета успешно сохранена.'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: colors.onPrimaryContainer,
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
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget _buildMultiSelect({
    required String title,
    required List<EpidemicRiskOption> options,
    required Set<String> selected,
    required ValueChanged<Set<String>> onChanged,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected.contains(option.value);

            return FilterChip(
              label: Text(option.label),
              selected: isSelected,
              onSelected: (value) {
                final updated = Set<String>.from(selected);

                if (value) {
                  updated.add(option.value);
                } else {
                  updated.remove(option.value);
                }

                onChanged(updated);
              },
              selectedColor: colors.primaryContainer,
              checkmarkColor: colors.onPrimaryContainer,
              labelStyle: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? colors.onPrimaryContainer
                    : colors.onSurface,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization =
        TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12),
      ),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildTravelSection() {
    final colors = Theme.of(context).colorScheme;

    return _buildSection(
      title: 'Путешествия',
      subtitle: 'Планируемые поездки',
      icon: Icons.flight_takeoff_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSwitch(
            title: 'Планируется поездка',
            subtitle: 'Укажите, если планируете путешествие',
            value: _travelPlanned,
            onChanged: (value) {
              setState(() => _travelPlanned = value);
            },
          ),
          if (_travelPlanned) ...[
            const SizedBox(height: 12),
            _buildTextField(
              controller: _countryCodeController,
              label: 'Код страны',
              hint: 'Например, DE',
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Укажите двухбуквенный код страны';
                }

                if (!RegExp(r'^[A-Za-z]{2}$')
                    .hasMatch(value.trim())) {
                  return 'Введите две латинские буквы';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _destinationRegionController,
              label: 'Регион или город',
              hint: 'Например, Bavaria',
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _departureDateController,
              label: 'Дата отправления',
              hint: 'ГГГГ-ММ-ДД',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }

                if (DateTime.tryParse(value.trim()) == null) {
                  return 'Используйте формат ГГГГ-ММ-ДД';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _returnDateController,
              label: 'Дата возвращения',
              hint: 'ГГГГ-ММ-ДД',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }

                final date = DateTime.tryParse(value.trim());

                if (date == null) {
                  return 'Используйте формат ГГГГ-ММ-ДД';
                }

                final departure = DateTime.tryParse(
                  _departureDateController.text.trim(),
                );

                if (departure != null && date.isBefore(departure)) {
                  return 'Возвращение не может быть раньше отправления';
                }

                return null;
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Код страны должен состоять из двух латинских букв. '
              'Например, DE, RU, FR.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return _buildSection(
      title: 'Контакты с инфекциями',
      subtitle: 'Известные контакты с заболевшими',
      icon: Icons.coronavirus_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMultiSelect(
            title: 'Инфекции',
            options: EpidemicRiskOptions.contactDiseases,
            selected: _contactDiseases,
            onChanged: (value) {
              setState(() {
                _contactDiseases
                  ..clear()
                  ..addAll(value);
              });
            },
          ),
          const SizedBox(height: 12),
          _buildSwitch(
            title: 'Контакт подтверждён',
            subtitle: 'Был известен контакт с заболевшим человеком',
            value: _exposureConfirmed,
            onChanged: (value) {
              setState(() => _exposureConfirmed = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return _buildSection(
      title: 'История здоровья',
      subtitle: 'Перенесённые инфекции и вакцинация',
      icon: Icons.history_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMultiSelect(
            title: 'Перенесённые инфекции',
            options: EpidemicRiskOptions.pastInfections,
            selected: _pastInfections,
            onChanged: (value) {
              setState(() {
                _pastInfections
                  ..clear()
                  ..addAll(value);
              });
            },
          ),
          const SizedBox(height: 18),
          _buildMultiSelect(
            title: 'Известные прививки',
            options: EpidemicRiskOptions.knownVaccinations,
            selected: _knownVaccinations,
            onChanged: (value) {
              setState(() {
                _knownVaccinations
                  ..clear()
                  ..addAll(value);
              });
            },
          ),
          const SizedBox(height: 12),
          _buildSwitch(
            title: 'История прививок неизвестна',
            subtitle: 'Не располагаю достоверными сведениями о вакцинации',
            value: _vaccinationHistoryUnknown,
            onChanged: (value) {
              setState(() {
                _vaccinationHistoryUnknown = value;
              });
            },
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
        title: const Text('Анкета факторов риска'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Информация для оценки рисков',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Заполните известные сведения о работе, '
                          'путешествиях, контактах и состоянии здоровья. '
                          'Необязательные поля можно оставить пустыми.',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildSection(
                    title: 'Регион проживания',
                    subtitle: 'Место постоянного проживания',
                    icon: Icons.location_on_outlined,
                    child: _buildTextField(
                      controller: _regionController,
                      label: 'Регион проживания',
                      hint: 'Например, Московская область',
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildSection(
                    title: 'Профессия и работа',
                    subtitle: 'Профессиональные факторы риска',
                    icon: Icons.work_outline,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMultiSelect(
                          title: 'Профессия',
                          options: EpidemicRiskOptions.professions,
                          selected: _professions,
                          onChanged: (value) {
                            setState(() {
                              _professions
                                ..clear()
                                ..addAll(value);
                            });
                          },
                        ),
                        const SizedBox(height: 18),
                        _buildMultiSelect(
                          title: 'Виды деятельности',
                          options:
                              EpidemicRiskOptions.occupationalActivities,
                          selected: _activities,
                          onChanged: (value) {
                            setState(() {
                              _activities
                                ..clear()
                                ..addAll(value);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildTravelSection(),
                  const SizedBox(height: 14),

                  _buildSection(
                    title: 'Окружающая среда',
                    subtitle: 'Природные условия и контакты с животными',
                    icon: Icons.forest_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMultiSelect(
                          title: 'Активности на открытом воздухе',
                          options:
                              EpidemicRiskOptions.outdoorActivities,
                          selected: _outdoorActivities,
                          onChanged: (value) {
                            setState(() {
                              _outdoorActivities
                                ..clear()
                                ..addAll(value);
                            });
                          },
                        ),
                        const SizedBox(height: 18),
                        _buildMultiSelect(
                          title: 'Контакты с животными и переносчиками',
                          options: EpidemicRiskOptions.animalContacts,
                          selected: _animalContacts,
                          onChanged: (value) {
                            setState(() {
                              _animalContacts
                                ..clear()
                                ..addAll(value);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildContactSection(),
                  const SizedBox(height: 14),

                  _buildSection(
                    title: 'Медицинские факторы',
                    subtitle: 'Сведения о состоянии здоровья',
                    icon: Icons.medical_information_outlined,
                    child: _buildMultiSelect(
                      title: 'Факторы риска',
                      options: EpidemicRiskOptions.medicalRiskFactors,
                      selected: _medicalRiskFactors,
                      onChanged: (value) {
                        setState(() {
                          _medicalRiskFactors
                            ..clear()
                            ..addAll(value);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildHistorySection(),
                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: _isSaving ? null : _saveProfile,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _isSaving ? 'Сохранение...' : 'Сохранить анкету',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Анкета собирает информацию для оценки '
                    'эпидемиологических факторов. Она не является '
                    'медицинским заключением или назначением.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
