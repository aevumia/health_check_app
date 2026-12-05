
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/models/health_event.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../health_plan/add_examination_screen.dart';

class RemindersCalendarScreen extends StatefulWidget {
  const RemindersCalendarScreen({super.key});

  @override
  State<RemindersCalendarScreen> createState() =>
      _RemindersCalendarScreenState();
}

class _RemindersCalendarScreenState
    extends State<RemindersCalendarScreen> {
  final HealthEventStore _store = HealthEventStore.instance;

  late DateTime _selectedDate;
  late DateTime _visibleMonth;

  static const List<String> _weekdays = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Вс',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(DateTime.now());
    _visibleMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month,
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy').format(date);
  }

  String _monthTitle(DateTime date) {
  const months = [
    'январь',
    'февраль',
    'март',
    'апрель',
    'май',
    'июнь',
    'июль',
    'август',
    'сентябрь',
    'октябрь',
    'ноябрь',
    'декабрь',
  ];

  return '${months[date.month - 1]} ${date.year}';
}

  void _changeMonth(int offset) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + offset,
      );
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('ru', 'RU'),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _selectedDate = DateUtils.dateOnly(picked);
      _visibleMonth = DateTime(picked.year, picked.month);
    });
  }

  Future<void> _addExamination() async {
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
      _selectedDate = DateUtils.dateOnly(result.date);
      _visibleMonth = DateTime(
        result.date.year,
        result.date.month,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('«${result.title}» добавлено в календарь'),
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

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
    });
  }

  List<Widget> _buildCalendarDays(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final firstDay = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    );

    // Понедельник — первый день недели.
    final leadingDays = firstDay.weekday - 1;
    final daysInMonth = DateUtils.getDaysInMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );

    final totalCells = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;

    return List.generate(totalCells, (index) {
      final dayNumber = index - leadingDays + 1;

      if (dayNumber < 1 || dayNumber > daysInMonth) {
        return const SizedBox.shrink();
      }

      final date = DateTime(
        _visibleMonth.year,
        _visibleMonth.month,
        dayNumber,
      );

      final isSelected = DateUtils.isSameDay(date, _selectedDate);
      final isToday = DateUtils.isSameDay(date, DateTime.now());
      final hasEvents = _store.eventsForDate(date).isNotEmpty;

      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _selectDate(date),
        child: Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : null,
            borderRadius: BorderRadius.circular(14),
            border: isToday && !isSelected
                ? Border.all(color: colors.primary, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$dayNumber',
                style: TextStyle(
                  fontWeight: isSelected || isToday
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: isSelected ? colors.onPrimary : null,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasEvents
                      ? (isSelected ? colors.onPrimary : colors.primary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCalendar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Предыдущий месяц',
              ),
              Expanded(
                child: Text(
                  _monthTitle(_visibleMonth),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Следующий месяц',
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: _weekdays.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),

          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.9,
            children: _buildCalendarDays(context),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'Есть события',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedDate = DateUtils.dateOnly(DateTime.now());
                    _visibleMonth = DateTime(
                      _selectedDate.year,
                      _selectedDate.month,
                    );
                  });
                },
                icon: const Icon(Icons.today_outlined, size: 16),
                label: const Text('Сегодня'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedEvents(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final events = _store.eventsForDate(_selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'События на ${_formatDate(_selectedDate)}',
          trailing: StatusBadge(
            label: '${events.length}',
            icon: Icons.event_note_outlined,
          ),
        ),

        const SizedBox(height: 12),

        if (events.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 42,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 10),
                const Text(
                  'На эту дату событий нет',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  'Выберите другой день или добавьте обследование.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          )
        else
          ...events.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildEventCard(context, event),
            ),
          ),
      ],
    );
  }

  Widget _buildEventCard(BuildContext context, HealthEvent event) {
    final colors = Theme.of(context).colorScheme;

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
      padding: const EdgeInsets.all(15),
      borderRadius: 18,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              event.icon,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.subtitle,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                StatusBadge(
                  label: statusLabel,
                  color: statusColor,
                  backgroundColor: statusColor.withValues(alpha: 0.12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingEvents(BuildContext context) {
    final now = DateUtils.dateOnly(DateTime.now());

    final upcoming = _store.getSortedEvents().where((event) {
      return !event.date.isBefore(now) &&
          event.status == EventStatus.upcoming;
    }).take(5).toList();

    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Ближайшие события',
          subtitle: 'Следующие запланированные обследования',
        ),
        const SizedBox(height: 12),

        if (upcoming.isEmpty)
          AppCard(
            child: Text(
              'Предстоящих событий пока нет',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...upcoming.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(event.icon, color: colors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        event.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      DateFormat('dd.MM').format(event.date),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Календарь здоровья'),
            actions: [
              IconButton(
                onPressed: _pickDate,
                icon: const Icon(Icons.edit_calendar_outlined),
                tooltip: 'Выбрать дату',
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                const SectionHeader(
                  title: 'Мой календарь',
                  subtitle: 'Обследования и важные события здоровья',
                ),
                const SizedBox(height: 16),

                _buildCalendar(context),

                const SizedBox(height: 24),

                _buildSelectedEvents(context),

                const SizedBox(height: 24),

                _buildUpcomingEvents(context),

                const SizedBox(height: 18),

                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _addExamination,
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить обследование'),
                  ),
                ),

                const SizedBox(height: 16),

                AppCard(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'События календаря синхронизированы с планом '
                          'здоровья в рамках текущего сеанса приложения. '
                          'Постоянное сохранение будет добавлено позже.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontSize: 12,
                            height: 1.5,
                          ),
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
}
