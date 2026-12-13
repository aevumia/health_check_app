
import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import 'age_recommendation_model.dart';
import 'age_recommendation_service.dart';

class AgeRecommendationsScreen extends StatefulWidget {
  const AgeRecommendationsScreen({super.key});

  @override
  State<AgeRecommendationsScreen> createState() =>
      _AgeRecommendationsScreenState();
}

class _AgeRecommendationsScreenState
    extends State<AgeRecommendationsScreen> {
  late Future<AgeRecommendationResponse> _future;

  String _selectedCategory = 'Все';

  final List<String> _categories = [
    'Все',
    'Анализы',
    'Инструментальная диагностика',
  ];

  @override
  void initState() {
    super.initState();
    _future = _loadRecommendations();
  }

  Future<AgeRecommendationResponse> _loadRecommendations() async {
    final profilesResponse =
        await ApiClient.instance.get<dynamic>('/profiles');

    final profiles = profilesResponse.data;

    if (profiles is! List) {
      throw Exception('Не удалось получить список профилей.');
    }

    final selfProfiles = profiles.where((profile) {
      return profile is Map &&
          profile['profile_type'] == 'self';
    }).toList();

    if (selfProfiles.isEmpty) {
      throw Exception('Основной медицинский профиль не найден.');
    }

    final profileId = selfProfiles.first['id']?.toString();

    if (profileId == null || profileId.isEmpty) {
      throw Exception('Не удалось определить ID профиля.');
    }

    return AgeRecommendationService.instance
        .getRecommendations(profileId);
  }

  void _reload() {
    setState(() {
      _future = _loadRecommendations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Обследования по возрасту'),
      ),
      body: FutureBuilder<AgeRecommendationResponse>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final response = snapshot.data!;

          if (response.status != 'ok') {
            return _buildUnavailable(response);
          }

          final recommendations = response.recommendations;

          final filteredRecommendations =
              _selectedCategory == 'Все'
                  ? recommendations
                  : recommendations
                      .where(
                        (item) =>
                            item.category == _selectedCategory,
                      )
                      .toList();

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                _buildAgeCard(response),

                const SizedBox(height: 24),

                const SectionHeader(
                  title: 'Рекомендуемые обследования',
                  subtitle:
                      'Расширенный каталог с учётом возрастной группы',
                ),

                const SizedBox(height: 16),

                if (response.genderInformationRequired)
                  _buildGenderWarning(),

                _buildCategoryFilters(),

                const SizedBox(height: 18),

                if (filteredRecommendations.isEmpty)
                  _buildEmptyState()
                else
                  ...filteredRecommendations.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildRecommendationCard(item),
                    ),
                  ),

                const SizedBox(height: 12),

                AppCard(
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  backgroundColor:
                      colors.secondaryContainer.withValues(alpha: 0.4),
                  borderColor: colors.secondaryContainer,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          response.disclaimer ??
                              'Необходимость и периодичность обследований '
                                  'определяются индивидуально совместно с врачом.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAgeCard(AgeRecommendationResponse response) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final age = response.age ?? 0;

    final ageLabel = age >= 40
        ? '40 лет и старше'
        : '20–39 лет';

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
                Icons.health_and_safety_outlined,
                color: Colors.white,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ваша возрастная группа',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '$age лет',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ageLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Доступно рекомендаций: '
              '${response.recommendationsCount}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: _selectedCategory == category,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecommendationCard(AgeRecommendation item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final status = _statusInfo(item.completionStatus);

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            item.category == 'Анализы'
                ? Icons.science_outlined
                : Icons.monitor_heart_outlined,
            color: colors.primary,
          ),
        ),
        title: Text(
          item.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _smallBadge(item.category),
              _smallBadge(status.$1, color: status.$2),
            ],
          ),
        ),
        children: [
          if (item.description.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                item.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (item.components.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Что входит в обследование:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            ...item.components.map(
              (component) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 17,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        component,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (item.existingExaminations.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Связанные записи в плане:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            ...item.existingExaminations.map(
              (examination) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(examination.title),
                subtitle: Text(
                  _existingStatusLabel(examination.status),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context, item);
              },
              icon: const Icon(Icons.add),
              label: const Text('Выбрать для плана'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallBadge(String label, {Color? color}) {
    final colors = Theme.of(context).colorScheme;
    final badgeColor = color ?? colors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
    );
  }

  (String, Color) _statusInfo(String status) {
    switch (status) {
      case 'completed':
        return ('Выполнено', const Color(0xFF247C69));
      case 'planned':
        return ('Запланировано', const Color(0xFF6594C7));
      case 'overdue':
        return ('Просрочено', const Color(0xFFD96B6B));
      case 'mixed':
        return ('Несколько записей', Colors.deepPurple);
      default:
        return ('Не добавлено', Colors.grey);
    }
  }

  String _existingStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Выполнено';
      case 'planned':
        return 'Запланировано';
      case 'overdue':
        return 'Просрочено';
      default:
        return status;
    }
  }

  Widget _buildGenderWarning() {
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 14,
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.orange),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Пол не указан в профиле. Некоторые рекомендации, '
              'зависящие от пола, могут не отображаться.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const AppCard(
      padding: EdgeInsets.all(24),
      borderRadius: 18,
      child: Center(
        child: Text(
          'В этой категории пока нет рекомендаций.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildUnavailable(AgeRecommendationResponse response) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline,
              size: 42,
            ),
            const SizedBox(height: 14),
            Text(
              response.message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _reload,
              child: const Text('Обновить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 42,
              color: Colors.red,
            ),
            const SizedBox(height: 14),
            const Text(
              'Не удалось загрузить рекомендации',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _reload,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}
