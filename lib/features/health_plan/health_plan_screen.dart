
import 'package:flutter/material.dart';

import '../../core/models/health_event.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'all_examinations_screen.dart';
import 'add_examination_screen.dart';
import '../reminders/reminders_calendar_screen.dart';
import '../vaccinations/vaccination_calendar_screen.dart';

class HealthPlanScreen extends StatefulWidget {
  const HealthPlanScreen({super.key});

  @override
  State<HealthPlanScreen> createState() => _HealthPlanScreenState();
}

class _HealthPlanScreenState extends State<HealthPlanScreen> {
  final HealthEventStore _store = HealthEventStore.instance;

  String selectedFilter = 'Все';

  List<HealthEvent> get filteredEvents {
    final events = _store.getSortedEvents();

    switch (selectedFilter) {
      case 'Предстоящие':
        return events
            .where((event) => event.status == EventStatus.upcoming)
            .toList();
      case 'Просроченные':
        return events
            .where((event) => event.status == EventStatus.overdue)
            .toList();
      case 'Выполненные':
        return events
            .where((event) => event.status == EventStatus.completed)
            .toList();
      default:
        return events;
    }
  }

  int get upcomingCount => _store.events
      .where((event) => event.status == EventStatus.upcoming)
      .length;

  int get overdueCount => _store.events
      .where((event) => event.status == EventStatus.overdue)
      .length;

  int get completedCount => _store.events
      .where((event) => event.status == EventStatus.completed)
      .length;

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

  Future<void> _openAddExamination() async {
    final result = await Navigator.push<AddExaminationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExaminationScreen(),
      ),
    );

    if (!mounted || result == null) return;

    _store.addEvent(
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

    setState(() {
      selectedFilter = 'Все';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('«${result.title}» добавлено в план'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openRemindersCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RemindersCalendarScreen(),
      ),
    );
  }

  void _openVaccinationCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const VaccinationCalendarScreen(),
      ),
    );
  }

  void _openAllExaminations() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AllExaminationsScreen(),
      ),
    );
  }

  Future<void> _deleteEvent(HealthEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить обследование?'),
          content: Text(
            '«${event.title}» будет удалено из вашего плана и календаря.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    _store.removeEvent(event);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Обследование удалено из плана'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, child) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'План здоровья',
                  subtitle:
                      'Все важные обследования и забота о себе в одном месте',
                ),

                const SizedBox(height: 24),

                _buildOverviewCard(context),

                const SizedBox(height: 28),

                SectionHeader(
                  title: 'Мой календарь',
                  subtitle: 'Запланированные и выполненные события',
                  trailing: IconButton(
                    onPressed: _openRemindersCalendar,
                    icon: const Icon(Icons.calendar_month_outlined),
                    tooltip: 'Открыть календарь здоровья',
                  ),
                ),

                const SizedBox(height: 16),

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
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: _openAllExaminations,
                    icon: const Icon(Icons.grid_view_rounded),
                    label: const Text('Все обследования'),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: _openVaccinationCalendar,
                    icon: const Icon(Icons.vaccines_outlined),
                    label: const Text('Календарь прививок'),
                  ),
                ),

                const SizedBox(height: 28),

                _buildRecommendation(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = _store.events.length;

    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      backgroundColor: colors.primary,
      borderColor: colors.primary,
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
              Expanded(
                child: _overviewItem('$upcomingCount', 'Предстоит'),
              ),
              Expanded(
                child: _overviewItem('$overdueCount', 'Просрочено'),
              ),
              Expanded(
                child: _overviewItem('$completedCount', 'Выполнено'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : completedCount / total,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 9),

          Text(
            'Выполнено $completedCount из $total запланированных событий',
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
    const filters = [
      'Все',
      'Предстоящие',
      'Просроченные',
      'Выполненные',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selectedFilter == filter,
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

    final statusLabel = switch (event.status) {
      EventStatus.upcoming => 'Предстоит',
      EventStatus.overdue => 'Просрочено',
      EventStatus.completed => 'Выполнено',
    };

    final statusColor = switch (event.status) {
      EventStatus.upcoming => const Color(0xFF6594C7),
      EventStatus.overdue => const Color(0xFFD96B6B),
      EventStatus.completed => const Color(0xFF247C69),
    };

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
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
                    const SizedBox(height: 7),
                    StatusBadge(
                      label: event.category,
                      color: colors.primary,
                      backgroundColor: colors.primaryContainer,
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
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
                        Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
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

          Divider(
            color: colors.outlineVariant,
            height: 1,
          ),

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
                  _formatDate(event.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              StatusBadge(
                label: statusLabel,
                color: statusColor,
                backgroundColor: statusColor.withValues(alpha: 0.12),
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

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(28),
      borderRadius: 18,
      child: Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 42,
            color: colors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Здесь пока пусто',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Для выбранного фильтра нет обследований',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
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
      borderRadius: 18,
      backgroundColor: colors.secondaryContainer.withValues(alpha: 0.55),
      borderColor: colors.secondaryContainer,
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
