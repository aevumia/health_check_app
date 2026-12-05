
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/models/health_event.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../bmi/bmi_screen.dart';
import '../health_plan/add_examination_screen.dart';
import '../health_dynamics/add_result_screen.dart';
import '../reminders/reminders_calendar_screen.dart';
import '../vaccinations/vaccination_calendar_screen.dart';
import '../family/family_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _openReminders(BuildContext context) {
    _openScreen(context, const RemindersCalendarScreen());
  }

  void _openVaccinations(BuildContext context) {
    _openScreen(context, const VaccinationCalendarScreen());
  }

  void _openFamily(BuildContext context) {
    _openScreen(context, const FamilyScreen());
  }

  void _openProfile(BuildContext context) {
    _openScreen(context, const ProfileScreen());
  }

  void _openBmi(BuildContext context) {
    _openScreen(context, const BmiScreen());
  }

  Future<void> _addExamination(BuildContext context) async {
    final result = await Navigator.push<AddExaminationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExaminationScreen(),
      ),
    );

    if (!context.mounted || result == null) return;

    HealthEventStore.instance.addEvent(
      HealthEvent(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: result.title,
        category: result.category,
        date: DateUtils.dateOnly(result.date),
        subtitle: _buildSubtitle(result),
        status: _convertStatus(result.status),
        icon: _getCategoryIcon(result.category),
        doctor: result.doctor,
        clinic: result.clinic,
        notes: result.notes,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('«${result.title}» добавлено в план'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _buildSubtitle(AddExaminationResult result) {
    final parts = <String>[];

    if (result.doctor.trim().isNotEmpty) {
      parts.add(result.doctor.trim());
    }

    if (result.clinic.trim().isNotEmpty) {
      parts.add(result.clinic.trim());
    }

    return parts.isEmpty ? result.category : parts.join(' • ');
  }

  EventStatus _convertStatus(String status) {
    switch (status) {
      case 'Выполнено':
        return EventStatus.completed;
      case 'Просрочено':
        return EventStatus.overdue;
      default:
        return EventStatus.upcoming;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Анализы':
        return Icons.science_outlined;
      case 'Врачи':
        return Icons.medical_services_outlined;
      case 'Инструментальная диагностика':
        return Icons.monitor_heart_outlined;
      case 'Профилактические осмотры':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.event_note_outlined;
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Доброе утро ☀️';
    if (hour < 18) return 'Добрый день 👋';

    return 'Добрый вечер 🌙';
  }

  String _formatDate(DateTime date) {
    const months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final store = HealthEventStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        final user = AppUserData.instance.user;
        final firstName = user.firstName;

        final events = store.events;

        final upcomingCount = events
            .where((event) => event.status == EventStatus.upcoming)
            .length;

        final overdueCount = events
            .where((event) => event.status == EventStatus.overdue)
            .length;

        final completedCount = events
            .where((event) => event.status == EventStatus.completed)
            .length;

        final today = DateUtils.dateOnly(DateTime.now());

        final upcomingEvents = store.getSortedEvents()
            .where((event) {
              return event.status == EventStatus.upcoming &&
                  !event.date.isBefore(today);
            })
            .take(3)
            .toList();

        final colors = Theme.of(context).colorScheme;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              _buildGreeting(context, firstName),

              const SizedBox(height: 24),

              _buildHealthCard(context, firstName),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _OverviewTile(
                      icon: Icons.event_note_outlined,
                      value: '$upcomingCount',
                      label: 'Предстоит',
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _OverviewTile(
                      icon: Icons.warning_amber_outlined,
                      value: '$overdueCount',
                      label: 'Просрочено',
                      color: colors.error,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _OverviewTile(
                      icon: Icons.check_circle_outline,
                      value: '$completedCount',
                      label: 'Выполнено',
                      color: colors.tertiary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              SectionHeader(
                title: 'Ближайшие события',
                actionText: 'Все',
                onAction: () => _openReminders(context),
              ),

              const SizedBox(height: 12),

              if (upcomingEvents.isEmpty)
                _buildEmptyEvents(context)
              else
                ...upcomingEvents.map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReminderCard(
                      icon: event.icon,
                      title: event.title,
                      subtitle: _formatDate(event.date),
                      category: event.category,
                      onTap: () => _openReminders(context),
                    ),
                  ),
                ),

              const SizedBox(height: 26),

              _buildBmiCard(context, user),

              const SizedBox(height: 26),

              const SectionHeader(
                title: 'Быстрые действия',
                subtitle: 'Основные функции приложения',
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.add_chart_outlined,
                      title: 'Добавить анализ',
                      subtitle: 'Внести результат',
                      onTap: () {
                        _openScreen(
                          context,
                          const AddResultScreen(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.calendar_month_outlined,
                      title: 'Обследование',
                      subtitle: 'Добавить в план',
                      onTap: () => _addExamination(context),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              const SectionHeader(
                title: 'Семейный профиль',
                subtitle: 'Здоровье близких в одном месте',
              ),

              const SizedBox(height: 12),

              _NavigationCard(
                icon: Icons.family_restroom_outlined,
                title: 'Моя семья',
                subtitle: 'Управление профилями близких',
                onTap: () => _openFamily(context),
              ),

              const SizedBox(height: 12),

              _NavigationCard(
                icon: Icons.vaccines_outlined,
                title: 'Календарь прививок',
                subtitle: 'Планирование и история вакцинации',
                onTap: () => _openVaccinations(context),
              ),

              const SizedBox(height: 12),

              _NavigationCard(
                icon: Icons.person_outline,
                title: 'Мой профиль',
                subtitle: 'Личные данные и медицинский паспорт',
                onTap: () => _openProfile(context),
              ),

              const SizedBox(height: 24),

              _buildRecommendation(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGreeting(BuildContext context, String firstName) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                firstName == 'Пользователь'
                    ? 'Ваше здоровье'
                    : 'Здравствуйте, $firstName!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => _openProfile(context),
          child: CircleAvatar(
            radius: 25,
            backgroundColor: colors.primaryContainer,
            child: Icon(
              Icons.person_outline,
              color: colors.primary,
              size: 28,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthCard(
    BuildContext context,
    String firstName,
  ) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      backgroundColor: colors.primary,
      borderColor: colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.favorite_outline,
                color: Colors.white,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Мой медицинский профиль',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Всё важное о здоровье — в одном месте',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            firstName == 'Пользователь'
                ? 'Заполните профиль, чтобы хранить важную информацию '
                    'о своём здоровье.'
                : '$firstName, следите за обследованиями и '
                    'не забывайте о профилактике.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: () => _openProfile(context),
            child: const Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  color: Colors.white,
                  size: 19,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Открыть медицинский профиль',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 15,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyEvents(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(
            Icons.event_available_outlined,
            color: colors.primary,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Предстоящих событий нет',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Добавьте обследование в план здоровья.',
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
    );
  }

  Widget _buildBmiCard(BuildContext context, AppUser user) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final bmi = user.bmi;
    final age = user.age;

    String status;
    Color statusColor;

    if (bmi == null) {
      status = 'Нет данных';
      statusColor = colors.onSurfaceVariant;
    } else if (age == null) {
      status = 'Укажите дату рождения';
      statusColor = colors.onSurfaceVariant;
    } else if (age < 18) {
      status = 'Нужна оценка по возрасту';
      statusColor = colors.tertiary;
    } else if (bmi < 18.5) {
      status = 'Ниже рекомендуемого диапазона';
      statusColor = colors.tertiary;
    } else if (bmi < 25) {
      status = 'В пределах нормы';
      statusColor = colors.primary;
    } else if (bmi < 30) {
      status = 'Выше рекомендуемого диапазона';
      statusColor = colors.error;
    } else {
      status = 'Требуется индивидуальная оценка';
      statusColor = colors.error;
    }

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 20,
      onTap: () => _openBmi(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.monitor_weight_outlined,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Индекс массы тела',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Расчёт по росту и весу',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bmi == null ? '—' : bmi.toStringAsFixed(1),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  'кг/м²',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
              const Spacer(),
              StatusBadge(
                label: status,
                color: statusColor,
                backgroundColor: statusColor.withValues(alpha: 0.12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bmi == null)
            Text(
              'Добавьте рост и вес в профиле, чтобы рассчитать ИМТ.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            )
          else if (age == null)
            Text(
              'Для интерпретации результата укажите дату рождения.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            )
          else if (age < 18)
            Text(
              'Для детей и подростков ИМТ оценивается с учётом возраста '
              'и пола. Взрослые границы здесь не применяются.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            )
          else
            Text(
              'ИМТ — ориентировочный показатель, а не диагноз. '
              'Он не учитывает состав тела и индивидуальные особенности.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Рост: ${user.heightCm == null ? 'не указан' : '${user.heightCm!.toStringAsFixed(0)} см'}'
            '  •  '
            'Вес: ${user.weightKg == null ? 'не указан' : '${user.weightKg!.toStringAsFixed(1)} кг'}',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: colors.secondaryContainer.withValues(alpha: 0.55),
      borderColor: colors.secondaryContainer.withValues(alpha: 0.2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline,
            color: colors.primary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Забота о себе начинается с профилактики',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Вносите результаты обследований и следите за изменениями '
                  'показателей. Индивидуальный график профилактики лучше '
                  'согласовывать с врачом.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.5,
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

class _OverviewTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _OverviewTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 15,
      ),
      borderRadius: 17,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 2,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String category;
  final VoidCallback onTap;

  const _ReminderCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(15),
      borderRadius: 18,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: colors.primary),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 7),
                StatusBadge(
                  label: category,
                  color: colors.primary,
                  backgroundColor: colors.primaryContainer,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary, size: 26),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavigationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Icon(icon, color: colors.primary),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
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
          Icon(
            Icons.chevron_right,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
