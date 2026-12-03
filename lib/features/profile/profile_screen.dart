
import 'package:flutter/material.dart';
import '../../core/models/app_user.dart';
import '../auth/auth_screen.dart';
import '../auth/profile_setup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser get user => AppUserData.instance.user;

  String get birthDate {
    final date = user.birthDate;
    if (date == null) return 'Не указана';

    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Future<void> _editProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileSetupScreen(),
      ),
    );

    if (mounted) setState(() {});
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
          Text(
            'Профиль',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outlineVariant),
            ),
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
                  user.fullName.isEmpty ? 'Ваш профиль' : user.fullName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                Text(
                  user.email.isEmpty ? 'Почта не указана' : user.email,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _editProfile,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Редактировать профиль'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),
          _sectionTitle(context, 'Личная информация'),

          _infoCard(
            context,
            [
              _InfoItem(Icons.person_outline, 'ФИО', user.fullName),
              _InfoItem(Icons.calendar_today_outlined, 'Дата рождения', birthDate),
              _InfoItem(Icons.wc_outlined, 'Пол', user.gender),
              _InfoItem(Icons.phone_outlined, 'Телефон', user.phone),
            ],
          ),

          const SizedBox(height: 24),
          _sectionTitle(context, 'Медицинская информация'),

          _infoCard(
            context,
            [
              _InfoItem(
                Icons.bloodtype_outlined,
                'Группа крови',
                user.bloodGroup,
              ),
              _InfoItem(
                Icons.water_drop_outlined,
                'Резус-фактор',
                user.rhesusFactor,
              ),
              _InfoItem(
                Icons.warning_amber_outlined,
                'Аллергии',
                user.allergies,
              ),
              _InfoItem(
                Icons.medical_information_outlined,
                'Хронические заболевания',
                user.chronicDiseases,
              ),
              _InfoItem(
                Icons.medication_outlined,
                'Лекарства',
                user.medications,
              ),
            ],
          ),

          const SizedBox(height: 24),
          _sectionTitle(context, 'Аккаунт'),

          _menuTile(
            context,
            Icons.description_outlined,
            'Медицинский паспорт',
            'Основные сведения о здоровье',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Медицинский паспорт будет подключён позже'),
                ),
              );
            },
          ),
          _menuTile(
            context,
            Icons.folder_outlined,
            'Мои документы',
            'Анализы и медицинские справки',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Раздел документов появится позже'),
                ),
              );
            },
          ),
          _menuTile(
            context,
            Icons.settings_outlined,
            'Настройки',
            'Уведомления и оформление',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Настройки появятся позже'),
                ),
              );
            },
          ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text(
              'Выйти из аккаунта',
              style: TextStyle(color: Colors.red),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _infoCard(BuildContext context, List<_InfoItem> items) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.icon, color: colors.primary, size: 21),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.value.isEmpty ? 'Не указано' : item.value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: colors.primary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String title;
  final String value;

  const _InfoItem(this.icon, this.title, this.value);
}
