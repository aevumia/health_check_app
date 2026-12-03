
import 'package:flutter/material.dart';
import 'all_examinations_screen.dart';
import 'add_examination_screen.dart';

class HealthPlanScreen extends StatefulWidget {
  const HealthPlanScreen({super.key});

  @override
  State<HealthPlanScreen> createState() => _HealthPlanScreenState();
}

class _HealthPlanScreenState extends State<HealthPlanScreen> {
  String selectedFilter = 'Все';

  final List<HealthEvent> events = [
    HealthEvent(
      title: 'Общий анализ крови',
      category: 'Анализы',
      date: '12 декабря 2026',
      subtitle: 'Плановое обследование',
      status: EventStatus.upcoming,
      icon: Icons.water_drop_outlined,
    ),
    HealthEvent(
      title: 'Приём терапевта',
      category: 'Врачи',
      date: '15 декабря 2026',
      subtitle: 'Профилактический осмотр',
      status: EventStatus.upcoming,
      icon: Icons.medical_services_outlined,
    ),
    HealthEvent(
      title: 'Стоматолог',
      category: 'Врачи',
      date: '20 ноября 2026',
      subtitle: 'Плановый осмотр',
      status: EventStatus.completed,
      icon: Icons.health_and_safety_outlined,
    ),
    HealthEvent(
      title: 'Витамин D',
      category: 'Анализы',
      date: '25 ноября 2026',
      subtitle: 'Контроль уровня витамина',
      status: EventStatus.overdue,
      icon: Icons.science_outlined,
    ),
    HealthEvent(
      title: 'Общий анализ мочи',
      category: 'Анализы',
      date: '18 декабря 2026',
      subtitle: 'Плановое обследование',
      status: EventStatus.upcoming,
      icon: Icons.biotech_outlined,
    ),
  ];

  List<HealthEvent> get filteredEvents {
    if (selectedFilter == 'Все') return events;

    return events.where((event) {
      switch (selectedFilter) {
        case 'Предстоящие':
          return event.status == EventStatus.upcoming;
        case 'Просроченные':
          return event.status == EventStatus.overdue;
        case 'Выполненные':
          return event.status == EventStatus.completed;
        default:
          return true;
      }
    }).toList();
  }

  int get upcomingCount =>
      events.where((e) => e.status == EventStatus.upcoming).length;

  int get overdueCount =>
      events.where((e) => e.status == EventStatus.overdue).length;

  int get completedCount =>
      events.where((e) => e.status == EventStatus.completed).length;

  Future<void> _openAddExamination() async {
    final result = await Navigator.push<AddExaminationResult>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExaminationScreen(),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      events.insert(
        0,
        HealthEvent(
          title: result.title,
          category: result.category,
          date: _formatDate(result.date),
          subtitle: _buildSubtitle(result),
          status: _convertStatus(result.status),
          icon: _getCategoryIcon(result.category),
          doctor: result.doctor,
          clinic: result.clinic,
          notes: result.notes,
        ),
      );

      selectedFilter = 'Все';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('«${result.title}» добавлено в план'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

  String _buildSubtitle(AddExaminationResult result) {
    final parts = <String>[];

    if (result.doctor.trim().isNotEmpty) {
      parts.add(result.doctor.trim());
    }

    if (result.clinic.trim().isNotEmpty) {
      parts.add(result.clinic.trim());
    }

    if (parts.isEmpty) {
      return result.category;
    }

    return parts.join(' • ');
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'План здоровья',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Все важные обследования и забота о себе в одном месте',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            _buildOverviewCard(context),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Мой календарь',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Календарь появится в следующей версии',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ],
            ),

            const SizedBox(height: 12),

            _buildFilters(context),

            const SizedBox(height: 18),

            if (filteredEvents.isEmpty)
              _buildEmptyState(context)
            else
              ...filteredEvents.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildEventCard(context, event),
                ),
              ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _openAddExamination,
                icon: const Icon(Icons.add),
                label: const Text('Добавить обследование'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AllExaminationsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.grid_view_rounded),
                label: const Text('Все обследования'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            _buildRecommendation(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_outline,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ваше здоровье под контролем',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _overviewItem('$upcomingCount', 'Предстоит'),
              const SizedBox(width: 28),
              _overviewItem('$overdueCount', 'Просрочено'),
              const SizedBox(width: 28),
              _overviewItem('$completedCount', 'Выполнено'),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: events.isEmpty
                  ? 0
                  : completedCount / events.length,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Выполнено $completedCount из ${events.length} запланированных событий',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context) {
    final filters = [
      'Все',
      'Предстоящие',
      'Просроченные',
      'Выполненные',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  selectedFilter = filter;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEventCard(
    BuildContext context,
    HealthEvent event,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final Color statusColor;
    final String statusText;

    switch (event.status) {
      case EventStatus.upcoming:
        statusColor = const Color(0xFF6594C7);
        statusText = 'Предстоит';
      case EventStatus.overdue:
        statusColor = const Color(0xFFD96B6B);
        statusText = 'Просрочено';
      case EventStatus.completed:
        statusColor = const Color(0xFF247C69);
        statusText = 'Выполнено';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  event.icon,
                  color: colors.primary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      event.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_horiz,
                  color: colors.onSurfaceVariant,
                ),
                onSelected: (value) {
                  if (value == 'delete') {
                    _deleteEvent(event);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Удалить'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: colors.outlineVariant, height: 1),
          const SizedBox(height: 13),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  event.date,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (event.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              event.notes,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _deleteEvent(HealthEvent event) {
    setState(() {
      events.remove(event);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Обследование удалено из плана'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 42,
            color: colors.primary,
          ),
          const SizedBox(height: 12),
          const Text(
            'Здесь пока пусто',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Для выбранного фильтра нет обследований',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
      ),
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
                  'Полезная рекомендация',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Не забывайте учитывать индивидуальные рекомендации врача. '
                  'График обследований зависит от возраста, состояния здоровья '
                  'и факторов риска.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.45,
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

enum EventStatus {
  upcoming,
  overdue,
  completed,
}

class HealthEvent {
  final String title;
  final String category;
  final String date;
  final String subtitle;
  final EventStatus status;
  final IconData icon;
  final String doctor;
  final String clinic;
  final String notes;

  const HealthEvent({
    required this.title,
    required this.category,
    required this.date,
    required this.subtitle,
    required this.status,
    required this.icon,
    this.doctor = '',
    this.clinic = '',
    this.notes = '',
  });
}
