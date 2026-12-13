
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'vaccination_model.dart';
import 'vaccination_service.dart';
import 'vaccination_details_screen.dart';
import 'add_vaccination_screen.dart';
import 'vaccination_recommendation_model.dart';
import 'vaccination_recommendation_service.dart';
import 'epidemic_vaccination_screen.dart';
import 'epidemic_risk_screen.dart';

class VaccinationCalendarScreen extends StatefulWidget {
  const VaccinationCalendarScreen({super.key});

  @override
  State<VaccinationCalendarScreen> createState() =>
      _VaccinationCalendarScreenState();
}

class _VaccinationCalendarScreenState
    extends State<VaccinationCalendarScreen> {
  final List<Vaccination> vaccinations = [];

  String selectedFilter = 'Все';

  bool isLoadingVaccinations = false;
  String? vaccinationError;

  bool isLoadingRecommendations = false;
  String? recommendationError;

  List<VaccinationRecommendation> recommendations = [];

  @override
  void initState() {
    super.initState();
    _loadVaccinations();
    _loadRecommendations();
  }

  // Фильтрация фактических записей о прививках.
  List<Vaccination> get filteredVaccinations {
    if (selectedFilter == 'Все') return vaccinations;

    final statusByFilter = {
      'Запланирована': 'planned',
      'Выполнена': 'completed',
      'Просрочена': 'overdue',
    };

    final backendStatus = statusByFilter[selectedFilter];

    return vaccinations
        .where((item) => item.status == backendStatus)
        .toList();
  }

  // Рекомендации, не требующие отдельной проверки истории
  // или медицинской оценки.
  List<VaccinationRecommendation> get plannedRecommendations {
    return recommendations.where((item) {
      final needsHistory =
          item.requiresHistory || item.status == 'history_required';

      final needsReview = item.requiresClinicalReview ||
          item.status == 'requires_review';

      return !needsHistory && !needsReview;
    }).toList();
  }

  // Рекомендации, для которых нужно уточнить историю вакцинации.
  List<VaccinationRecommendation> get historyRequiredRecommendations {
    return recommendations.where((item) {
      final needsHistory =
          item.requiresHistory || item.status == 'history_required';

      final needsReview = item.requiresClinicalReview ||
          item.status == 'requires_review';

      return needsHistory && !needsReview;
    }).toList();
  }

  // Рекомендации, требующие индивидуальной медицинской оценки.
  List<VaccinationRecommendation> get medicalReviewRecommendations {
    return recommendations.where((item) {
      return item.requiresClinicalReview ||
          item.status == 'requires_review';
    }).toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String _formatRecommendationWindow(
    VaccinationRecommendation recommendation,
  ) {
    final start = recommendation.windowStart;
    final end = recommendation.windowEnd;

    if (start == null && end == null) {
      return 'Дата не определена';
    }

    if (start != null && end != null) {
      return '${_formatDate(start)} — ${_formatDate(end)}';
    }

    if (start != null) {
      return 'С ${_formatDate(start)}';
    }

    return 'До ${_formatDate(end!)}';
  }

  // Загрузка фактических прививок из backend.
  Future<void> _loadVaccinations() async {
    final profileId = AppUserData.instance.user.profileId;

    if (profileId.isEmpty) {
      if (!mounted) return;

      setState(() {
        vaccinationError = 'Не найден медицинский профиль. '
            'Повторно войдите в приложение.';
      });
      return;
    }

    setState(() {
      isLoadingVaccinations = true;
      vaccinationError = null;
    });

    try {
      final result = await VaccinationService.instance
          .getVaccinations(profileId);

      if (!mounted) return;

      setState(() {
        vaccinations
          ..clear()
          ..addAll(result);
        isLoadingVaccinations = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        vaccinationError = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
        isLoadingVaccinations = false;
      });
    }
  }

  // Загрузка рекомендаций по вакцинации.
  Future<void> _loadRecommendations() async {
    final profileId = AppUserData.instance.user.profileId;

    if (profileId.isEmpty) {
      if (!mounted) return;

      setState(() {
        recommendationError = 'Не найден медицинский профиль. '
            'Повторно войдите в приложение.';
      });
      return;
    }

    setState(() {
      isLoadingRecommendations = true;
      recommendationError = null;
    });

    try {
      final result =
          await VaccinationRecommendationService.instance
              .getRecommendations(profileId);

      if (!mounted) return;

      setState(() {
        recommendations = result;
        isLoadingRecommendations = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        recommendationError = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
        isLoadingRecommendations = false;
      });
    }
  }

  // Открытие формы добавления прививки.
  Future<void> _addVaccination() async {
    await Navigator.push<Vaccination>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddVaccinationScreen(),
      ),
    );

    if (!mounted) return;

    await _loadVaccinations();
  }

  // Открытие подробной информации о прививке.
  Future<void> _openDetails(Vaccination vaccination) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => VaccinationDetailsScreen(
          vaccination: vaccination,
        ),
      ),
    );

    if (!mounted) return;

    await _loadVaccinations();
  }

  // Открытие эпидемиологических показаний.
  void _openEpidemicIndications() {
    final profileId = AppUserData.instance.user.profileId;

    if (profileId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не найден медицинский профиль.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EpidemicVaccinationScreen(
          profileId: profileId,
        ),
      ),
    );
  }

  // Открытие анкеты факторов риска.
  Future<void> _openEpidemicRiskProfile() async {
    final profileId = AppUserData.instance.user.profileId;

    if (profileId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не найден медицинский профиль.'),
        ),
      );
      return;
    }

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EpidemicRiskScreen(
          profileId: profileId,
        ),
      ),
    );

    if (!mounted || saved != true) return;

    _openEpidemicIndications();
  }

  // Цвет статуса прививки или рекомендации.
  Color _statusColor(BuildContext context, String status) {
    final colors = Theme.of(context).colorScheme;

    switch (status) {
      case 'Выполнена':
      case 'completed':
        return colors.primary;

      case 'Просрочена':
      case 'overdue':
        return colors.error;

      case 'planned':
      case 'Запланирована':
        return const Color(0xFFE7A84B);

      case 'history_required':
      case 'requires_review':
        return const Color(0xFFE7A84B);

      case 'upcoming':
        return colors.secondary;

      default:
        return colors.onSurfaceVariant;
    }
  }

  // Карточка анкеты факторов риска.
  Widget _buildEpidemicRiskCard() {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: _openEpidemicRiskProfile,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.assignment_outlined,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Анкета факторов риска',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Профессия, путешествия, контакты '
                  'и медицинские факторы',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Заполнить или изменить анкету',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  // Карточка эпидемиологических показаний.
  Widget _buildEpidemicIndicationsCard() {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: _openEpidemicIndications,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.travel_explore_outlined,
              color: colors.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Эпидемиологические показания',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Вакцинация с учётом профессии, '
                  'условий проживания и факторов риска',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Открыть результаты оценки',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  // Универсальная карточка группы рекомендаций.
  Widget _buildRecommendationGroup({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<VaccinationRecommendation> items,
  }) {
    final colors = Theme.of(context).colorScheme;

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...items.map(_buildRecommendationCard),
        const SizedBox(height: 10),
      ],
    );
  }

  // Карточка отдельной рекомендации.
  Widget _buildRecommendationCard(
    VaccinationRecommendation recommendation,
  ) {
    final colors = Theme.of(context).colorScheme;

    final statusColor = _statusColor(
      context,
      recommendation.status,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.vaccines_outlined,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recommendation.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recommendation.disease,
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
            const SizedBox(height: 12),

            StatusBadge(
              label: recommendation.statusLabel,
              color: statusColor,
            ),

            const SizedBox(height: 12),

            Text(
              recommendation.message,
              style: const TextStyle(fontSize: 13),
            ),

            const SizedBox(height: 12),

            _RecommendationInfoRow(
              icon: Icons.event_outlined,
              label: 'Период',
              value: _formatRecommendationWindow(
                recommendation,
              ),
            ),

            const SizedBox(height: 8),

            _RecommendationInfoRow(
              icon: Icons.medical_services_outlined,
              label: 'Доза',
              value: recommendation.dose.isEmpty
                  ? 'Не указана'
                  : recommendation.dose,
            ),

            if (recommendation.conditions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Условия',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              ...recommendation.conditions.map(
                (condition) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(
                        child: Text(
                          condition,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (recommendation.notes != null &&
                recommendation.notes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                recommendation.notes!,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],

            if (recommendation.source != null &&
                recommendation.source!.isNotEmpty) ...[
              const SizedBox(height: 10),
              _RecommendationInfoRow(
                icon: Icons.menu_book_outlined,
                label: 'Источник',
                value: recommendation.source!,
              ),
            ],

            if (recommendation.requiresHistory ||
                recommendation.status == 'history_required') ...[
              const SizedBox(height: 12),
              _buildRecommendationNotice(
                icon: Icons.history,
                text: 'Необходимо уточнить историю предыдущих '
                    'прививок. Не отмечайте вакцинацию выполненной '
                    'без подтверждения данных.',
              ),
            ],

            if (recommendation.requiresClinicalReview ||
                recommendation.status == 'requires_review') ...[
              const SizedBox(height: 12),
              _buildRecommendationNotice(
                icon: Icons.medical_information_outlined,
                text: 'Рекомендация требует индивидуальной '
                    'оценки медицинским специалистом. '
                    'Она не является назначением.',
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Предупреждение внутри карточки рекомендации.
  Widget _buildRecommendationNotice({
    required IconData icon,
    required String text,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: colors.onSecondaryContainer,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Секция рекомендаций по вакцинации.
  Widget _buildRecommendationsSection() {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'Рекомендации по вакцинации',
                subtitle: 'Рассчитаны на основе данных профиля',
              ),
            ),
            IconButton(
              onPressed: isLoadingRecommendations
                  ? null
                  : _loadRecommendations,
              tooltip: 'Обновить рекомендации',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (isLoadingRecommendations)
          const AppCard(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          )
        else if (recommendationError != null)
          AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 38,
                  color: colors.error,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Не удалось загрузить рекомендации',
                  style: TextStyle(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  recommendationError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _loadRecommendations,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                ),
              ],
            ),
          )
        else if (recommendations.isEmpty)
          const AppCard(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'На данный момент рекомендаций нет.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.health_and_safety_outlined,
                      size: 30,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Результаты расчёта',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Всего рекомендаций: ${recommendations.length}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _RecommendationCountChip(
                      label: 'Плановые',
                      count: plannedRecommendations.length,
                      color: colors.primary,
                    ),
                    _RecommendationCountChip(
                      label: 'История',
                      count: historyRequiredRecommendations.length,
                      color: const Color(0xFFE7A84B),
                    ),
                    _RecommendationCountChip(
                      label: 'Оценка врача',
                      count: medicalReviewRecommendations.length,
                      color: colors.secondary,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          _buildRecommendationGroup(
            title: 'Плановая вакцинация',
            subtitle: 'Предстоящие и остальные рекомендации',
            icon: Icons.calendar_month_outlined,
            color: colors.primary,
            items: plannedRecommendations,
          ),

          _buildRecommendationGroup(
            title: 'Требуется уточнить историю',
            subtitle: 'Нужно проверить ранее выполненные прививки',
            icon: Icons.history,
            color: const Color(0xFFE7A84B),
            items: historyRequiredRecommendations,
          ),

          _buildRecommendationGroup(
            title: 'Требуется медицинская оценка',
            subtitle: 'Необходима индивидуальная консультация',
            icon: Icons.medical_information_outlined,
            color: colors.secondary,
            items: medicalReviewRecommendations,
          ),
        ],
      ],
    );
  }

  // Секция фактических записей о прививках.
  Widget _buildVaccinationsList() {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'Список прививок',
              ),
            ),
            IconButton(
              onPressed:
                  isLoadingVaccinations ? null : _loadVaccinations,
              tooltip: 'Обновить список',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          children: [
            'Все',
            'Запланирована',
            'Выполнена',
            'Просрочена',
          ].map((filter) {
            return ChoiceChip(
              label: Text(filter),
              selected: selectedFilter == filter,
              onSelected: (_) {
                setState(() => selectedFilter = filter);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        if (isLoadingVaccinations)
          const AppCard(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          )
        else if (vaccinationError != null)
          AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 40,
                  color: colors.error,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Не удалось загрузить прививки',
                  style: TextStyle(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  vaccinationError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _loadVaccinations,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                ),
              ],
            ),
          )
        else if (filteredVaccinations.isEmpty)
          AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 42,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Прививок пока нет',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  selectedFilter == 'Все'
                      ? 'Добавьте запись, чтобы вести историю вакцинации.'
                      : 'Нет прививок с выбранным статусом.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          ...filteredVaccinations.map((vaccination) {
            final statusColor = _statusColor(
              context,
              vaccination.status,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: () => _openDetails(vaccination),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.vaccines_outlined,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vaccination.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            vaccination.disease.isEmpty
                                ? _formatDate(vaccination.date)
                                : '${vaccination.disease} · '
                                    '${_formatDate(vaccination.date)}',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          StatusBadge(
                            label: vaccination.statusLabel,
                            color: statusColor,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь прививок'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addVaccination,
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            const SectionHeader(
              title: 'Мои прививки',
              subtitle: 'История и запланированная вакцинация',
            ),
            const SizedBox(height: 18),

            AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.vaccines_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Контролируйте вакцинацию',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Добавляйте прививки и сохраняйте даты',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            _buildRecommendationsSection(),

            const SizedBox(height: 12),

            _buildEpidemicRiskCard(),

            const SizedBox(height: 12),

            _buildEpidemicIndicationsCard(),

            const SizedBox(height: 22),

            _buildVaccinationsList(),
          ],
        ),
      ),
    );
  }
}

// Строка дополнительной информации рекомендации.
class _RecommendationInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _RecommendationInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 55,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

// Счётчик рекомендаций.
class _RecommendationCountChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _RecommendationCountChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
