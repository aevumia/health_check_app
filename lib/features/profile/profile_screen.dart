
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../auth/auth_screen.dart';
import '../auth/profile_setup_screen.dart';
import '../medical_passport/medical_passport_model.dart';
import '../medical_passport/medical_passport_screen.dart';
import '../medical_passport/emergency_card_screen.dart';
import '../documents/my_documents_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser get user => AppUserData.instance.user;

  late MedicalPassport _medicalPassport;

  @override
  void initState() {
    super.initState();

    _medicalPassport = MedicalPassport(
      bloodGroup: user.bloodGroup,
      rhFactor: user.rhesusFactor,
      allergies: user.allergies,
      chronicConditions: user.chronicDiseases,
      medications: user.medications,
    );
  }

  String get birthDate {
    final date = user.birthDate;

    if (date == null) {
      return 'Не указана';
    }

    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  void _syncPassportToUser(MedicalPassport passport) {
    final currentUser = AppUserData.instance.user;

    currentUser.bloodGroup = passport.bloodGroup;
    currentUser.rhesusFactor = passport.rhFactor;
    currentUser.allergies = passport.allergies;
    currentUser.chronicDiseases = passport.chronicConditions;
    currentUser.medications = passport.medications;

    AppUserData.instance.updateUser(currentUser);
  }

  Future<void> _editProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileSetupScreen(),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openMedicalPassport() async {
    final result = await Navigator.push<MedicalPassport>(
      context,
      MaterialPageRoute(
        builder: (_) => MedicalPassportScreen(
          initialPassport: _medicalPassport,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _medicalPassport = result;
      });

      _syncPassportToUser(result);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Медицинский паспорт обновлён'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openEmergencyCard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmergencyCardScreen(
          passport: _medicalPassport,
          fullName: user.fullName,
        ),
      ),
    );
  }

  void _openDocuments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyDocumentsScreen(),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        content: const Text(
          'Вы уверены, что хотите завершить текущий сеанс?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              AppUserData.instance.logout();

              Navigator.pop(dialogContext);

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const AuthScreen(),
                ),
                (route) => false,
              );
            },
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const SectionHeader(
            title: 'Профиль',
            subtitle: 'Личные данные и управление аккаунтом',
          ),

          const SizedBox(height: 24),

          _buildProfileHeader(context),

          const SizedBox(height: 26),

          const SectionHeader(
            title: 'Личная информация',
            subtitle: 'Основные сведения о вас',
          ),

          const SizedBox(height: 12),

          _infoCard(
            context,
            [
              _InfoItem(
                Icons.person_outline,
                'ФИО',
                user.fullName,
              ),
              _InfoItem(
                Icons.calendar_today_outlined,
                'Дата рождения',
                birthDate,
              ),
              _InfoItem(
                Icons.wc_outlined,
                'Пол',
                user.gender,
              ),
              _InfoItem(
                Icons.phone_outlined,
                'Телефон',
                user.phone,
              ),
            ],
          ),

          const SizedBox(height: 24),

          const SectionHeader(
            title: 'Медицинская информация',
            subtitle: 'Сведения, важные для вашего здоровья',
          ),

          const SizedBox(height: 12),

          _infoCard(
            context,
            [
              _InfoItem(
                Icons.bloodtype_outlined,
                'Группа крови',
                _medicalPassport.bloodGroup,
              ),
              _InfoItem(
                Icons.water_drop_outlined,
                'Резус-фактор',
                _medicalPassport.rhFactor,
              ),
              _InfoItem(
                Icons.warning_amber_outlined,
                'Аллергии',
                _medicalPassport.allergies,
              ),
              _InfoItem(
                Icons.medical_information_outlined,
                'Хронические заболевания',
                _medicalPassport.chronicConditions,
              ),
              _InfoItem(
                Icons.medication_outlined,
                'Лекарства',
                _medicalPassport.medications,
              ),
            ],
          ),

          const SizedBox(height: 24),

          const SectionHeader(
            title: 'Аккаунт',
            subtitle: 'Дополнительные разделы приложения',
          ),

          const SizedBox(height: 12),

          _menuTile(
            context,
            Icons.description_outlined,
            'Медицинский паспорт',
            'Основные сведения о здоровье',
            _openMedicalPassport,
          ),

          _menuTile(
            context,
            Icons.emergency_outlined,
            'Экстренная карточка',
            'Важные сведения для экстренных ситуаций',
            _openEmergencyCard,
          ),

          _menuTile(
            context,
            Icons.folder_outlined,
            'Мои документы',
            'Анализы и медицинские справки',
            _openDocuments,
          ),

          _menuTile(
            context,
            Icons.settings_outlined,
            'Настройки',
            'Уведомления, тема и безопасность',
            _openSettings,
          ),

          const SizedBox(height: 16),

          AppCard(
            padding: const EdgeInsets.all(4),
            borderRadius: 16,
            borderColor: colors.error.withValues(alpha: 0.3),
            child: ListTile(
              onTap: _logout,
              leading: Icon(
                Icons.logout,
                color: colors.error,
              ),
              title: Text(
                'Выйти из аккаунта',
                style: TextStyle(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: colors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final hasName = user.fullName.trim().isNotEmpty;
    final hasEmail = user.email.trim().isNotEmpty;

    return AppCard(
      padding: const EdgeInsets.all(22),
      borderRadius: 22,
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: colors.primaryContainer,
            child: Icon(
              Icons.person_outline,
              size: 44,
              color: colors.primary,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            hasName ? user.fullName : 'Ваш профиль',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 5),

          Text(
            hasEmail ? user.email : 'Почта не указана',
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 14),

          const StatusBadge(
            label: 'Личный профиль',
            icon: Icons.verified_user_outlined,
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _editProfile,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Редактировать профиль'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    BuildContext context,
    List<_InfoItem> items,
  ) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      borderRadius: 18,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            item.value.trim().isEmpty
                                ? 'Не указано'
                                : item.value,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (index != items.length - 1)
                Divider(
                  height: 1,
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.6),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _menuTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        borderRadius: 16,
        onTap: onTap,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: colors.primary,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(subtitle),
          trailing: Icon(
            Icons.chevron_right,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String title;
  final String value;

  const _InfoItem(
    this.icon,
    this.title,
    this.value,
  );
}
