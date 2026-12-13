
import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../age_recommendations/age_recommendation_service.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'examination_details_screen.dart';

class AllExaminationsScreen extends StatefulWidget {
  const AllExaminationsScreen({super.key});

  @override
  State<AllExaminationsScreen> createState() =>
      _AllExaminationsScreenState();
}

class _AllExaminationsScreenState
    extends State<AllExaminationsScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedCategory = 'Все';
  String _searchQuery = '';

  bool _isLoading = true;
  String? _errorMessage;
  String? _recommendationWarning;

  List<Examination> _examinations = [];

  final List<ExaminationCategory> _categories = [
    ExaminationCategory(
      title: 'Анализы',
      subtitle: 'Кровь, моча, гормоны',
      icon: Icons.biotech_outlined,
      color: const Color(0xFF247C69),
      background: const Color(0xFFDDF0E9),
    ),
    ExaminationCategory(
      title: 'Врачи',
      subtitle: 'Консультации специалистов',
      icon: Icons.medical_services_outlined,
      color: const Color(0xFF6594C7),
      background: const Color(0xFFE7EFFA),
    ),
    ExaminationCategory(
      title: 'Инструментальная диагностика',
      subtitle: 'УЗИ, ЭКГ, МРТ и другое',
      icon: Icons.monitor_heart_outlined,
      color: const Color(0xFFC58B45),
      background: const Color(0xFFF8EDE0),
    ),
    ExaminationCategory(
      title: 'Профилактические осмотры',
      subtitle: 'Регулярная проверка здоровья',
      icon: Icons.health_and_safety_outlined,
      color: const Color(0xFF9674B8),
      background: const Color(0xFFF1EAF8),
    ),
  ];

  List<Examination> get _filteredExaminations {
    final query = _searchQuery.toLowerCase().trim();

    return _examinations.where((examination) {
      final matchesCategory = _selectedCategory == 'Все' ||
          examination.category == _selectedCategory;

      final matchesSearch = query.isEmpty ||
          examination.title.toLowerCase().contains(query) ||
          examination.description.toLowerCase().contains(query) ||
          examination.category.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  String _mapCategory(String category) {
    switch (category) {
      case 'Анализы':
        return 'Анализы';
      case 'Врачи':
        return 'Врачи';
      case 'Инструментальная диагностика':
        return 'Инструментальная диагностика';
      case 'Профилактические осмотры':
        return 'Профилактические осмотры';
      default:
        return 'Анализы';
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Анализы':
        return Icons.biotech_outlined;
      case 'Врачи':
        return Icons.medical_services_outlined;
      case 'Инструментальная диагностика':
        return Icons.monitor_heart_outlined;
      case 'Профилактические осмотры':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.medical_information_outlined;
    }
  }

  String _frequencyFor(String recommendationType) {
    switch (recommendationType) {
      case 'preventive':
        return 'Профилактическая рекомендация';
      case 'by_indications':
        return 'По показаниям или после обсуждения с врачом';
      case 'doctor_ordered':
        return 'По назначению врача';
      default:
        return 'Необходимость определяется индивидуально';
    }
  }

  String _normalizeTitle(String title) {
    return title
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Examination _mapDirectoryItem(Map<String, dynamic> item) {
    final category = _mapCategory(
      item['category']?.toString() ?? 'Анализы',
    );

    final title = item['title']?.toString() ?? 'Обследование';

    return Examination(
      title: title,
      category: category,
      description: item['description']?.toString() ??
          'Обследование для оценки состояния здоровья.',
      icon: _categoryIcon(category),
      frequency: _frequencyFor(
        item['recommendation_type']?.toString() ?? '',
      ),
    );
  }

  Examination _mapRecommendation(dynamic item) {
    final category = _mapCategory(item.category.toString());

    final description = item.description.toString().trim().isNotEmpty
        ? item.description.toString()
        : item.components.isNotEmpty
            ? item.components.join(', ')
            : 'Обследование для оценки состояния здоровья.';

    return Examination(
      title: item.title.toString(),
      category: category,
      description: description,
      icon: _categoryIcon(category),
      frequency: _frequencyFor(
        item.recommendationType.toString(),
      ),
    );
  }

  Future<String> _getSelfProfileId() async {
    final response = await ApiClient.instance.get<dynamic>(
      '/profiles',
    );

    final data = response.data;

    if (data is! List) {
      throw Exception('Не удалось получить список профилей.');
    }

    final profiles = data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final selfProfile = profiles.firstWhere(
      (profile) => profile['profile_type'] == 'self',
      orElse: () => <String, dynamic>{},
    );

    final profileId = selfProfile['id']?.toString();

    if (profileId == null || profileId.isEmpty) {
      throw Exception('Личный профиль не найден.');
    }

    return profileId;
  }

  Future<void> _loadExaminations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _recommendationWarning = null;
    });

    try {
      // Загружаем общий каталог.
      final catalogResponse =
          await ApiClient.instance.get<dynamic>(
        '/examination-catalog/',
      );

      final catalogData = catalogResponse.data;

      if (catalogData is! Map ||
          catalogData['items'] is! List) {
        throw Exception(
          'Сервер вернул некорректный каталог обследований.',
        );
      }

      final catalogItems = (catalogData['items'] as List)
          .whereType<Map>()
          .map(
            (item) => _mapDirectoryItem(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();

      // Объединяем общий каталог и персональные рекомендации.
      final Map<String, Examination> combined = {};

      for (final item in catalogItems) {
        final key =
            '${item.category}_${_normalizeTitle(item.title)}';

        combined[key] = item;
      }

      // Загружаем возрастные рекомендации отдельно.
      try {
        final profileId = await _getSelfProfileId();

        final recommendations =
            await AgeRecommendationService.instance
                .getRecommendations(profileId);

        if (recommendations.status == 'success' ||
            recommendations.status == 'ok') {
          for (final item in recommendations.recommendations) {
            final examination = _mapRecommendation(item);

            final key =
                '${examination.category}_${_normalizeTitle(examination.title)}';

            // Персональная рекомендация имеет приоритет.
            combined[key] = examination;
          }
        } else {
          _recommendationWarning =
              'Возрастные рекомендации пока недоступны.';
        }
      } catch (_) {
        _recommendationWarning =
            'Не удалось загрузить персональные рекомендации. '
            'Общий каталог доступен.';
      }

      if (!mounted) return;

      setState(() {
        _examinations = combined.values.toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  int _categoryCount(String category) {
    return _examinations
        .where((item) => item.category == category)
        .length;
  }

  @override
  void initState() {
    super.initState();
    _loadExaminations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory =
          _selectedCategory == category ? 'Все' : category;
    });
  }

  void _resetFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedCategory = 'Все';
    });
  }

  void _showExaminationInfo(Examination examination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExaminationDetailsScreen(
          examination: examination,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Все обследования'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadExaminations,
            tooltip: 'Обновить',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingState(theme)
            : _errorMessage != null
                ? _buildErrorState(theme)
                : _buildCatalog(theme),
      ),
    );
  }

  Widget _buildCatalog(ThemeData theme) {
    final examinations = _filteredExaminations;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildIntro(theme),
              const SizedBox(height: 22),
              _buildSearchField(theme),
              const SizedBox(height: 28),
              SectionHeader(
                title: 'Категории',
                subtitle: 'Выберите направление',
              ),
              const SizedBox(height: 16),
              _buildCategoryGrid(theme),
              const SizedBox(height: 28),
              SectionHeader(
                title: 'Каталог обследований',
                subtitle: '${examinations.length} вариантов',
              ),
              const SizedBox(height: 14),
              _buildFilters(theme),
              const SizedBox(height: 16),
            ]),
          ),
        ),
        if (examinations.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(theme),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildExaminationCard(
                      theme,
                      examinations[index],
                    ),
                  );
                },
                childCount: examinations.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 18),
          Text(
            'Загружаем каталог обследований...',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 18),
            Text(
              'Не удалось загрузить каталог',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage ?? 'Попробуйте повторить запрос.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _loadExaminations,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Заботьтесь о здоровье системно',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 25,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Основные обследования и консультации '
          'собраны в одном месте, чтобы вам было проще '
          'планировать заботу о себе.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 17,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Каталог носит ознакомительный характер. '
                'Необходимость и периодичность обследований '
                'определяются индивидуально.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        if (_recommendationWarning != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer
                  .withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _recommendationWarning!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSearchField(ThemeData theme) {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Найти обследование...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: theme.colorScheme.outlineVariant
                .withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(ThemeData theme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 142,
      ),
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = _selectedCategory == category.title;
        final count = _categoryCount(category.title);

        return AppCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 18,
          backgroundColor: category.background.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.16 : 1,
          ),
          borderColor: isSelected
              ? category.color
              : category.color.withValues(alpha: 0.15),
          onTap: () => _selectCategory(category.title),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    category.icon,
                    color: category.color,
                    size: 25,
                  ),
                  Text(
                    '$count',
                    style: TextStyle(
                      color: category.color,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                category.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                category.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilters(ThemeData theme) {
    final filters = [
      'Все',
      ..._categories.map((category) => category.title),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = _selectedCategory == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = filter;
                });
              },
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: selected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              backgroundColor:
                  theme.colorScheme.surfaceContainerHighest,
              side: BorderSide.none,
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExaminationCard(
    ThemeData theme,
    Examination examination,
  ) {
    final category = _categories.firstWhere(
      (item) => item.title == examination.category,
      orElse: () => _categories.first,
    );

    return AppCard(
      padding: const EdgeInsets.all(15),
      borderRadius: 18,
      borderColor: theme.colorScheme.outlineVariant
          .withValues(alpha: 0.65),
      onTap: () => _showExaminationInfo(examination),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: category.background.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.2 : 1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              examination.icon,
              color: category.color,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  examination.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  examination.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 9),
                StatusBadge(
                  label: examination.category,
                  color: category.color,
                  backgroundColor: category.background.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.2 : 1,
                  ),
                  icon: category.icon,
                ),
                const SizedBox(height: 7),
                Text(
                  examination.frequency,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final hasSearch = _searchQuery.isNotEmpty ||
        _selectedCategory != 'Все';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 54,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              hasSearch
                  ? 'Ничего не найдено'
                  : 'Каталог пока пуст',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasSearch
                  ? 'Попробуйте изменить запрос или выбрать другую категорию.'
                  : 'В каталоге пока нет доступных обследований.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            if (hasSearch)
              TextButton(
                onPressed: _resetFilters,
                child: const Text('Сбросить фильтры'),
              ),
          ],
        ),
      ),
    );
  }
}

class ExaminationCategory {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;

  const ExaminationCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
  });
}

class Examination {
  final String title;
  final String category;
  final String description;
  final IconData icon;
  final String frequency;

  const Examination({
    required this.title,
    required this.category,
    required this.description,
    required this.icon,
    required this.frequency,
  });
}
