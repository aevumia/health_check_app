
import 'package:flutter/material.dart';

import '../../core/models/health_event.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'all_examinations_screen.dart';
import 'add_examination_screen.dart';
import 'examination_service.dart';
import '../reminders/reminders_calendar_screen.dart';
import '../vaccinations/vaccination_calendar_screen.dart';
import '../age_recommendations/age_recommendations_screen.dart';
import '../age_recommendations/age_recommendation_model.dart';

class HealthPlanScreen extends StatefulWidget {
  const HealthPlanScreen({super.key});

  @override
  State<HealthPlanScreen> createState() => _HealthPlanScreenState();
}

class _HealthPlanScreenState extends State<HealthPlanScreen> {
  final HealthEventStore _store = HealthEventStore.instance;

  String selectedFilter = 'Все';

  bool isLoading = true;
  String? loadError;

  @override
  void initState() {
    super.initState();
    _loadExaminations();
  }

  // ============================================================
  // ЗАГРУЗКА ОБСЛЕДОВАНИЙ С BACKEND
  // ============================================================

  Future<void> _loadExaminations({
    bool showLoading = true,
  }) async {
    if (showLoading && mounted) {
      setState(() {
        isLoading = true;
        loadError = null;
      });
    }

    try {
      final data =
          await ExaminationService.instance.getExaminations();

      final events = data.map(_eventFromJson).toList();

      if (!mounted) return;

      _store.replaceEvents(events);

      setState(() {
        isLoading = false;
        loadError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
      });
    }
  }

  HealthEvent _eventFromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString() ?? 'Обследование';
    final category = json['category']?.toString() ?? 'Другое';

    final dateValue = json['scheduled_date']?.toString();

    final date = dateValue != null
        ? DateUtils.dateOnly(DateTime.parse(dateValue))
        : DateUtils.dateOnly(DateTime.now());

    final doctor = json['doctor']?.toString() ?? '';
    final clinic = json['clinic']?.toString() ?? '';
    final notes = json['notes']?.toString() ?? '';

    final subtitleParts = <String>[];

    if (doctor.trim().isNotEmpty) {
      subtitleParts.add(doctor.trim());
    }

    if (clinic.trim().isNotEmpty) {
      subtitleParts.add(clinic.trim());
    }

    return HealthEvent(
      id: json['id'].toString(),
      title: title,
      category: category,
      date: date,
      subtitle: subtitleParts.isEmpty
          ? category
          : subtitleParts.join(' • '),
      status: _convertBackendStatus(
        json['status']?.toString() ?? 'planned',
      ),
      icon: _getCategoryIcon(category),
      doctor: doctor,
      clinic: clinic,
      notes: notes,
    );
  }

  EventStatus _convertBackendStatus(String status) {
    switch (status) {
      case 'completed':
        return EventStatus.completed;
      case 'overdue':
        return EventStatus.overdue;
      default:
        return EventStatus.upcoming;
    }
  }

  // ============================================================
  // ФИЛЬТРАЦИЯ И СТАТИСТИКА
  // ============================================================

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

  // ============================================================
  // ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ
  // ============================================================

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

  String _mapRecommendationCategory(String category) {
    final normalized = category.toLowerCase();

    if (normalized.contains('анализ') ||
        normalized.contains('лаборатор')) {
      return 'Анализы';
    }

    if (normalized.contains('узи') ||
        normalized.contains('инструмент') ||
        normalized.contains('диагностик') ||
        normalized.contains('эндоскоп')) {
      return 'Инструментальная диагностика';
    }

    if (normalized.contains('врач')) {
      return 'Врачи';
    }

    return 'Профилактические осмотры';
  }

  // ============================================================
  // СОХРАНЕНИЕ ОБСЛЕДОВАНИЙ
  // ============================================================

  void _addEventToStore(
    AddExaminationResult result,
    String backendId,
  ) {
    _store.addEvent(
      HealthEvent(
        id: backendId,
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
  }

  Future<void> _saveExamination(
    AddExaminationResult result,
  ) async {
    try {
      final savedExamination =
          await ExaminationService.instance.createExamination(result);

      if (!mounted) return;

      final backendId = savedExamination['id']?.toString();

      if (backendId == null || backendId.isEmpty) {
        throw Exception(
          'Сервер не вернул ID сохранённого обследования.',
        );
      }

      _addEventToStore(result, backendId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('«${result.title}» сохранено в плане'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst(
            'Exception: ',
            '',
          );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  // ============================================================
  // НАВИГАЦИЯ
  // ============================================================

  Future<void> _openAddExamination() async {
    final result = await Navigator.push<AddExaminationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExaminationScreen(),
      ),
    );

    if (!mounted || result == null) return;

    await _saveExamination(result);
  }

  Future<void> _openAgeRecommendations() async {
    final selected = await Navigator.push<AgeRecommendation>(
      context,
      MaterialPageRoute(
        builder: (_) => const AgeRecommendationsScreen(),
      ),
    );

    if (!mounted || selected == null) return;

    final result = await Navigator.push<AddExaminationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => AddExaminationScreen(
          initialTitle: selected.title,
          initialCategory: _mapRecommendationCategory(
            selected.category,
          ),
        ),
      ),
    );

    if (!mounted || result == null) return;

    await _saveExamination(result);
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

  // ============================================================
  // РЕДАКТИРОВАНИЕ ОБСЛЕДОВАНИЯ
  // ============================================================

  Future<void> _editEvent(HealthEvent event) async {
    final updated = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return _ExaminationEditDialog(event: event);
      },
    );

    if (!mounted || updated == null) return;

    final updatedEvent = _eventFromJson(updated);

    _store.updateEvent(updatedEvent);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Обследование обновлено'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // УДАЛЕНИЕ ОБСЛЕДОВАНИЯ
  // ============================================================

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

    try {
      await ExaminationService.instance.deleteExamination(event.id);

      if (!mounted) return;

      _store.removeEvent(event);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Обследование удалено'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // ОСНОВНОЙ ИНТЕРФЕЙС
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, child) {
        return SafeArea(
          child: RefreshIndicator(
            onRefresh: () => _loadExaminations(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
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

                  _buildEventsSection(context),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _openAgeRecommendations,
                      icon: const Icon(Icons.health_and_safety_outlined),
                      label: const Text('Обследования по возрасту'),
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
          ),
        );
      },
    );
  }

  // ============================================================
  // СОСТОЯНИЯ ЗАГРУЗКИ И СПИСОК СОБЫТИЙ
  // ============================================================

  Widget _buildEventsSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (loadError != null) {
      return AppCard(
        padding: const EdgeInsets.all(24),
        borderRadius: 18,
        child: Column(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: colors.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'Не удалось загрузить обследования',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              loadError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _loadExaminations(),
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (filteredEvents.isEmpty) {
      return _buildEmptyState(context);
    }

    return Column(
      children: filteredEvents.map(
        (event) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildEventCard(context, event),
        ),
      ).toList(),
    );
  }

  // ============================================================
  // КАРТОЧКА ОБЗОРА
  // ============================================================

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

  // ============================================================
  // ФИЛЬТРЫ
  // ============================================================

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

  // ============================================================
  // КАРТОЧКА ОБСЛЕДОВАНИЯ
  // ============================================================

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
                  if (value == 'edit') {
                    _editEvent(event);
                  } else if (value == 'delete') {
                    _deleteEvent(event);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 8),
                        Text('Редактировать'),
                      ],
                    ),
                  ),
                  PopupMenuDivider(),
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

  // ============================================================
  // ПУСТОЕ СОСТОЯНИЕ
  // ============================================================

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

  // ============================================================
  // РЕКОМЕНДАЦИЯ
  // ============================================================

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

// ============================================================
// ДИАЛОГ РЕДАКТИРОВАНИЯ ОБСЛЕДОВАНИЯ
// ============================================================

class _ExaminationEditDialog extends StatefulWidget {
  final HealthEvent event;

  const _ExaminationEditDialog({
    required this.event,
  });

  @override
  State<_ExaminationEditDialog> createState() =>
      _ExaminationEditDialogState();
}

class _ExaminationEditDialogState
    extends State<_ExaminationEditDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _doctorController;
  late final TextEditingController _clinicController;
  late final TextEditingController _notesController;

  final _formKey = GlobalKey<FormState>();

  late DateTime _selectedDate;
  late String _selectedCategory;
  late String _selectedStatus;

  bool _isSaving = false;

  static const List<String> _categories = [
    'Анализы',
    'Врачи',
    'Инструментальная диагностика',
    'Профилактические осмотры',
  ];

  static const List<String> _statuses = [
    'Предстоит',
    'Просрочено',
    'Выполнено',
  ];

  @override
  void initState() {
    super.initState();

    final event = widget.event;

    _titleController = TextEditingController(
      text: event.title,
    );

    _doctorController = TextEditingController(
      text: event.doctor,
    );

    _clinicController = TextEditingController(
      text: event.clinic,
    );

    _notesController = TextEditingController(
      text: event.notes,
    );

    _selectedDate = event.date;
    _selectedCategory = event.category;

    _selectedStatus = switch (event.status) {
      EventStatus.upcoming => 'Предстоит',
      EventStatus.overdue => 'Просрочено',
      EventStatus.completed => 'Выполнено',
    };
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  // ============================================================
  // ВЫБОР ДАТЫ
  // ============================================================

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'Дата обследования',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );

    if (!mounted || picked == null) return;

    setState(() {
      _selectedDate = DateUtils.dateOnly(picked);
    });
  }

  // ============================================================
  // СОХРАНЕНИЕ
  // ============================================================

  Future<void> _save() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final result =
          await ExaminationService.instance.updateExamination(
        examinationId: widget.event.id,
        title: _titleController.text.trim(),
        category: _selectedCategory,
        date: _selectedDate,
        status: _selectedStatus,
        doctor: _doctorController.text.trim(),
        clinic: _clinicController.text.trim(),
        notes: _notesController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      final message = error.toString().replaceFirst(
            'Exception: ',
            '',
          );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // ОСВОБОЖДЕНИЕ КОНТРОЛЛЕРОВ
  // ============================================================

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _clinicController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // ============================================================
  // ИНТЕРФЕЙС ДИАЛОГА
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final availableCategories = {
      ..._categories,
      widget.event.category,
    }.toList();

    return AlertDialog(
      title: const Text('Редактировать обследование'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Название',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().length < 2) {
                      return 'Введите название (минимум 2 символа)';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Категория',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: availableCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(
                        category,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value == null) return;

                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                ),

                const SizedBox(height: 16),

                InkWell(
                  onTap: _isSaving ? null : _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Дата обследования',
                      prefixIcon: Icon(
                        Icons.calendar_today_outlined,
                      ),
                    ),
                    child: Text(_formatDate(_selectedDate)),
                  ),
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Статус',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                  items: _statuses.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value == null) return;

                          setState(() {
                            _selectedStatus = value;
                          });
                        },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _doctorController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Врач',
                    prefixIcon: Icon(
                      Icons.medical_services_outlined,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _clinicController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Клиника',
                    prefixIcon: Icon(
                      Icons.local_hospital_outlined,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  enabled: !_isSaving,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Заметки',
                    prefixIcon: Icon(Icons.notes_outlined),
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () {
                  FocusScope.of(context).unfocus();
                  Navigator.of(context).pop();
                },
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Сохранить'),
        ),
      ],
    );
  }
}
