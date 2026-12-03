
import 'package:flutter/material.dart';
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

  final List<ExaminationCategory> _categories = [
    ExaminationCategory(
      title: 'Анализы',
      subtitle: 'Кровь, моча, гормоны',
      icon: Icons.biotech_outlined,
      color: const Color(0xFF247C69),
      background: const Color(0xFFDDF0E9),
      count: 12,
    ),
    ExaminationCategory(
      title: 'Врачи',
      subtitle: 'Консультации специалистов',
      icon: Icons.medical_services_outlined,
      color: const Color(0xFF6594C7),
      background: const Color(0xFFE7EFFA),
      count: 8,
    ),
    ExaminationCategory(
      title: 'Инструментальная диагностика',
      subtitle: 'УЗИ, ЭКГ, МРТ и другое',
      icon: Icons.monitor_heart_outlined,
      color: const Color(0xFFC58B45),
      background: const Color(0xFFF8EDE0),
      count: 7,
    ),
    ExaminationCategory(
      title: 'Профилактические осмотры',
      subtitle: 'Регулярная проверка здоровья',
      icon: Icons.health_and_safety_outlined,
      color: const Color(0xFF9674B8),
      background: const Color(0xFFF1EAF8),
      count: 5,
    ),
  ];

  final List<Examination> _examinations = [
    Examination(
      title: 'Общий анализ крови',
      category: 'Анализы',
      description: 'Основные показатели крови',
      icon: Icons.bloodtype_outlined,
      frequency: 'По назначению врача',
    ),
    Examination(
      title: 'Биохимический анализ крови',
      category: 'Анализы',
      description: 'Оценка работы внутренних органов',
      icon: Icons.science_outlined,
      frequency: 'По назначению врача',
    ),
    Examination(
      title: 'Общий анализ мочи',
      category: 'Анализы',
      description: 'Оценка состояния мочевыделительной системы',
      icon: Icons.water_drop_outlined,
      frequency: 'По назначению врача',
    ),
    Examination(
      title: 'Терапевт',
      category: 'Врачи',
      description: 'Общая оценка состояния здоровья',
      icon: Icons.medical_services_outlined,
      frequency: 'Регулярно',
    ),
    Examination(
      title: 'Кардиолог',
      category: 'Врачи',
      description: 'Проверка сердечно-сосудистой системы',
      icon: Icons.favorite_border,
      frequency: 'При необходимости',
    ),
    Examination(
      title: 'Эндокринолог',
      category: 'Врачи',
      description: 'Оценка работы эндокринной системы',
      icon: Icons.monitor_heart_outlined,
      frequency: 'При необходимости',
    ),
    Examination(
      title: 'ЭКГ',
      category: 'Инструментальная диагностика',
      description: 'Исследование электрической активности сердца',
      icon: Icons.monitor_heart_outlined,
      frequency: 'По показаниям',
    ),
    Examination(
      title: 'УЗИ органов брюшной полости',
      category: 'Инструментальная диагностика',
      description: 'Ультразвуковое исследование',
      icon: Icons.document_scanner_outlined,
      frequency: 'По показаниям',
    ),
    Examination(
      title: 'Флюорография',
      category: 'Инструментальная диагностика',
      description: 'Профилактическое исследование органов грудной клетки',
      icon: Icons.image_search_outlined,
      frequency: 'По рекомендациям врача',
    ),
    Examination(
      title: 'Диспансеризация',
      category: 'Профилактические осмотры',
      description: 'Комплексная оценка состояния здоровья',
      icon: Icons.assignment_outlined,
      frequency: 'По возрасту и программе',
    ),
    Examination(
      title: 'Профилактический осмотр',
      category: 'Профилактические осмотры',
      description: 'Плановая проверка основных показателей',
      icon: Icons.health_and_safety_outlined,
      frequency: 'Регулярно',
    ),
  ];

  List<Examination> get _filteredExaminations {
    return _examinations.where((examination) {
      final matchesCategory = _selectedCategory == 'Все' ||
          examination.category == _selectedCategory;

      final query = _searchQuery.toLowerCase().trim();

      final matchesSearch = query.isEmpty ||
          examination.title.toLowerCase().contains(query) ||
          examination.description.toLowerCase().contains(query) ||
          examination.category.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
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

  void _showExaminationInfo(Examination examination) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ExaminationDetailsScreen(
        examination: examination,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final examinations = _filteredExaminations;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text(
          'Все обследования',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        backgroundColor: colors.surface,
        elevation: 0,
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildIntro(theme),
                  const SizedBox(height: 24),
                  _buildSearchField(theme),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Категории',
                    'Выберите направление',
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryGrid(theme),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Каталог обследований',
                    '${examinations.length} вариантов',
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
          'Собрали основные обследования и консультации '
          'в одном месте, чтобы вам было проще планировать '
          'заботу о себе.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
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

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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

        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _selectCategory(category.title),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: category.background.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.16 : 1,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? category.color
                    : category.color.withValues(alpha: 0.12),
                width: isSelected ? 2 : 1,
              ),
            ),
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
                      '${category.count}',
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
          ),
        );
      },
    );
  }

  Widget _buildFilters(ThemeData theme) {
    final filters = [
      'Все',
      'Анализы',
      'Врачи',
      'Инструментальная диагностика',
      'Профилактические осмотры',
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
    );

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showExaminationInfo(examination),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: theme.colorScheme.outlineVariant
                  .withValues(alpha: 0.65),
            ),
          ),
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
                    const SizedBox(height: 7),
                    Text(
                      examination.frequency,
                      style: TextStyle(
                        color: category.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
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
            const Text(
              'Ничего не найдено',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Попробуйте изменить запрос или выбрать другую категорию.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _selectedCategory = 'Все';
                });
              },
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
  final int count;

  const ExaminationCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
    required this.count,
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
