
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import 'medical_passport_model.dart';

class EmergencyCardScreen extends StatelessWidget {
  final MedicalPassport passport;
  final String fullName;

  const EmergencyCardScreen({
    super.key,
    required this.passport,
    this.fullName = '',
  });

  void _copyMedicalInfo(BuildContext context) {
    final text = '''
ЭКСТРЕННАЯ МЕДИЦИНСКАЯ КАРТОЧКА

ФИО: ${fullName.isEmpty ? 'Не указано' : fullName}
Группа крови: ${_value(passport.bloodGroup)}
Резус-фактор: ${_value(passport.rhFactor)}
Аллергии: ${_value(passport.allergies)}
Хронические заболевания: ${_value(passport.chronicConditions)}
Принимаемые препараты: ${_value(passport.medications)}
Экстренный контакт: ${_value(passport.emergencyContactName)}
Телефон: ${_value(passport.emergencyContactPhone)}
Дополнительная информация: ${_value(passport.additionalNotes)}
''';

    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Медицинская информация скопирована'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _value(String value) {
    return value.trim().isEmpty ? 'Не указано' : value.trim();
  }

  Widget _medicalInfo(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    Color? color,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isEmpty = value.trim().isEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (color ?? colors.primary).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: color ?? colors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _value(value),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: isEmpty ? colors.onSurfaceVariant : null,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Экстренная карточка'),
        actions: [
          IconButton(
            onPressed: () => _copyMedicalInfo(context),
            icon: const Icon(Icons.copy_outlined),
            tooltip: 'Скопировать данные',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            backgroundColor: colors.errorContainer,
            borderColor: colors.error.withValues(alpha: 0.25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.emergency_outlined,
                      color: colors.error,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Медицинская информация',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onErrorContainer,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  fullName.isEmpty ? 'Имя не указано' : fullName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onErrorContainer,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Карточка содержит сведения, которые могут быть '
                  'полезны медицинским работникам.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onErrorContainer,
                        height: 1.4,
                      ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const SectionHeader(
            title: 'Группа крови',
            subtitle: 'Основные сведения',
          ),
          const SizedBox(height: 12),

          AppCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.bloodtype,
                  color: colors.error,
                  size: 38,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _value(passport.bloodGroup),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Группа крови',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _value(passport.rhFactor),
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const SectionHeader(
            title: 'Важные медицинские сведения',
          ),
          const SizedBox(height: 12),

          _medicalInfo(
            context,
            icon: Icons.warning_amber_outlined,
            title: 'Аллергии',
            value: passport.allergies,
            color: colors.error,
          ),

          _medicalInfo(
            context,
            icon: Icons.medical_information_outlined,
            title: 'Хронические заболевания',
            value: passport.chronicConditions,
          ),

          _medicalInfo(
            context,
            icon: Icons.medication_outlined,
            title: 'Принимаемые препараты',
            value: passport.medications,
          ),

          _medicalInfo(
            context,
            icon: Icons.notes_outlined,
            title: 'Дополнительная информация',
            value: passport.additionalNotes,
          ),

          const SizedBox(height: 12),

          const SectionHeader(
            title: 'Экстренный контакт',
            subtitle: 'Близкий человек для связи',
          ),
          const SizedBox(height: 12),

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.contact_phone_outlined,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Контактное лицо',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  _value(passport.emergencyContactName),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  _value(passport.emergencyContactPhone),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: () => _copyMedicalInfo(context),
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Скопировать медицинские данные'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Важно: эта карточка носит информационный характер. '
            'Указанная группа крови и другие сведения не заменяют '
            'проверку медицинскими работниками перед оказанием помощи.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}
