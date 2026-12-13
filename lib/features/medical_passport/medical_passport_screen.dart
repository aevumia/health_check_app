
import 'package:flutter/material.dart';

import 'medical_passport_model.dart';

class MedicalPassportScreen extends StatelessWidget {
  final MedicalPassport? initialPassport;

  const MedicalPassportScreen({
    super.key,
    this.initialPassport,
  });

  @override
  Widget build(BuildContext context) {
    final passport = initialPassport ?? const MedicalPassport();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filledFields = [
      passport.bloodGroup,
      passport.rhFactor,
      passport.allergies,
      passport.chronicConditions,
      passport.medications,
      passport.emergencyContactName,
      passport.emergencyContactPhone,
      passport.additionalNotes,
    ].where((value) => value.trim().isNotEmpty).length;

    const totalFields = 8;
    final progress = filledFields / totalFields;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Медицинский паспорт',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _BloodCard(
            bloodGroup: passport.bloodGroup,
            rhFactor: passport.rhFactor,
          ),
          const SizedBox(height: 18),

          _buildProgressCard(
            context,
            filledFields: filledFields,
            totalFields: totalFields,
            progress: progress,
            isDark: isDark,
          ),
          const SizedBox(height: 22),

          _buildSectionTitle(
            context,
            'Медицинская информация',
            'Основные сведения о здоровье',
          ),
          const SizedBox(height: 12),

          _InfoCard(
            icon: Icons.warning_amber_rounded,
            title: 'Аллергии',
            value: passport.allergies,
            emptyText: 'Аллергии не указаны',
            accentColor: Colors.orange,
          ),
          const SizedBox(height: 12),

          _InfoCard(
            icon: Icons.medical_information_outlined,
            title: 'Хронические заболевания',
            value: passport.chronicConditions,
            emptyText: 'Заболевания не указаны',
            accentColor: Colors.blue,
          ),
          const SizedBox(height: 12),

          _InfoCard(
            icon: Icons.medication_outlined,
            title: 'Принимаемые препараты',
            value: passport.medications,
            emptyText: 'Препараты не указаны',
            accentColor: Colors.purple,
          ),
          const SizedBox(height: 24),

          _buildSectionTitle(
            context,
            'Экстренная информация',
            'Контакт для связи в экстренной ситуации',
          ),
          const SizedBox(height: 12),

          _EmergencyContactCard(
            name: passport.emergencyContactName,
            phone: passport.emergencyContactPhone,
          ),
          const SizedBox(height: 12),

          _InfoCard(
            icon: Icons.notes_rounded,
            title: 'Дополнительная информация',
            value: passport.additionalNotes,
            emptyText: 'Дополнительные сведения отсутствуют',
            accentColor: Colors.teal,
          ),
          const SizedBox(height: 20),

          _buildSafetyNotice(context, isDark),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context, {
    required int filledFields,
    required int totalFields,
    required double progress,
    required bool isDark,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: theme.colorScheme.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Заполненность паспорта',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Заполнено $filledFields из $totalFields полей',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyNotice(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: theme.colorScheme.primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Медицинский паспорт содержит важную информацию о вашем здоровье. '
              'Поддерживайте сведения в актуальном состоянии.',
              style: theme.textTheme.bodySmall?.copyWith(
                height: 1.5,
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BloodCard extends StatelessWidget {
  final String bloodGroup;
  final String rhFactor;

  const _BloodCard({
    required this.bloodGroup,
    required this.rhFactor,
  });

  @override
  Widget build(BuildContext context) {
    final hasBloodGroup = bloodGroup.trim().isNotEmpty;
    final hasRhFactor = rhFactor.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF173B75),
            Color(0xFF2459A6),
            Color(0xFF3977C9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2459A6).withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -35,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            right: 35,
            bottom: -65,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.bloodtype_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Группа крови',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.health_and_safety_outlined,
                    color: Colors.white.withValues(alpha: 0.75),
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _BloodValue(
                      label: 'ГРУППА',
                      value: hasBloodGroup ? bloodGroup : '—',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _BloodValue(
                      label: 'РЕЗУС-ФАКТОР',
                      value: hasRhFactor ? rhFactor : '—',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                hasBloodGroup && hasRhFactor
                    ? 'Данные группы крови заполнены'
                    : 'Группа крови или резус-фактор не указаны',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BloodValue extends StatelessWidget {
  final String label;
  final String value;

  const _BloodValue({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String emptyText;
  final Color accentColor;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.emptyText,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValue = value.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  hasValue ? value : emptyText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: hasValue
                        ? theme.textTheme.bodyMedium?.color
                        : theme.textTheme.bodySmall?.color?.withValues(
                            alpha: 0.55,
                          ),
                    fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  final String name;
  final String phone;

  const _EmergencyContactCard({
    required this.name,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasName = name.trim().isNotEmpty;
    final hasPhone = phone.trim().isNotEmpty;
    final hasContact = hasName || hasPhone;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.contact_phone_outlined,
              color: Colors.redAccent,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Экстренный контакт',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 9),
                if (hasContact) ...[
                  if (hasName)
                    Text(
                      name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (hasPhone) ...[
                    if (hasName) const SizedBox(height: 5),
                    Text(
                      phone,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ] else
                  Text(
                    'Контактное лицо не указано',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withValues(
                        alpha: 0.55,
                      ),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
