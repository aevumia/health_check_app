
import 'package:flutter/material.dart';

import '../../core/settings/app_settings.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final colors = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: settings,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Настройки'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                const SectionHeader(
                  title: 'Внешний вид',
                  subtitle: 'Настройте оформление приложения',
                ),

                const SizedBox(height: 12),

                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.palette_outlined),
                        title: Text(
                          'Тема приложения',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text('Выберите удобное оформление'),
                      ),

                      const SizedBox(height: 12),

                      SegmentedButton<ThemeMode>(
                        expandedInsets: EdgeInsets.zero,
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto),
                            label: Text('Авто'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Светлая'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Тёмная'),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) {
                          settings.setThemeMode(selection.first);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const SectionHeader(
                  title: 'Уведомления',
                  subtitle: 'Управляйте напоминаниями о здоровье',
                ),

                const SizedBox(height: 12),

                AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: Icon(
                          Icons.notifications_active_outlined,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Все уведомления',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Включить или отключить все напоминания',
                        ),
                        value: settings.notificationsEnabled,
                        onChanged: settings.setNotificationsEnabled,
                      ),

                      Divider(
                        color: colors.outlineVariant,
                        height: 1,
                      ),

                      _notificationTile(
                        icon: Icons.medical_services_outlined,
                        title: 'Обследования',
                        subtitle: 'Напоминания о чек-апах и анализах',
                        value: settings.examinationNotifications,
                        enabled: settings.notificationsEnabled,
                        onChanged: settings.setExaminationNotifications,
                      ),

                      _notificationTile(
                        icon: Icons.vaccines_outlined,
                        title: 'Прививки',
                        subtitle: 'Напоминания о вакцинации',
                        value: settings.vaccinationNotifications,
                        enabled: settings.notificationsEnabled,
                        onChanged: settings.setVaccinationNotifications,
                      ),

                      _notificationTile(
                        icon: Icons.event_outlined,
                        title: 'Приёмы',
                        subtitle: 'Напоминания о визитах к врачу',
                        value: settings.appointmentNotifications,
                        enabled: settings.notificationsEnabled,
                        onChanged: settings.setAppointmentNotifications,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const SectionHeader(
                  title: 'Безопасность',
                  subtitle: 'Защита личной информации',
                ),

                const SizedBox(height: 12),

                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.lock_outline,
                          color: colors.primary,
                        ),
                        title: const Text('Защита данных'),
                        subtitle: const Text(
                          'Медицинская информация является конфиденциальной',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          _showInfo(
                            context,
                            'Защита данных',
                            'Защита медицинских данных и биометрическая '
                                'авторизация будут подключены отдельным этапом.',
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const SectionHeader(
                  title: 'О приложении',
                ),

                const SizedBox(height: 12),

                AppCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.health_and_safety_outlined,
                        size: 42,
                        color: colors.primary,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Чек-ап здоровья',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Версия 1.0.0',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Ваш помощник в заботе о здоровье',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _notificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: enabled ? onChanged : null,
    );
  }

  void _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Понятно'),
            ),
          ],
        );
      },
    );
  }
}
