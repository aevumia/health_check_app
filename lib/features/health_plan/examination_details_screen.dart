
import 'package:flutter/material.dart';
import 'all_examinations_screen.dart';

class ExaminationDetailsScreen extends StatefulWidget {
  final Examination examination;

  const ExaminationDetailsScreen({
    super.key,
    required this.examination,
  });

  @override
  State<ExaminationDetailsScreen> createState() =>
      _ExaminationDetailsScreenState();
}

class _ExaminationDetailsScreenState
    extends State<ExaminationDetailsScreen> {
  bool _isAddedToPlan = false;

  Color _categoryColor(String category) {
    switch (category) {
      case 'Анализы':
        return const Color(0xFF247C69);
      case 'Врачи':
        return const Color(0xFF6594C7);
      case 'Инструментальная диагностика':
        return const Color(0xFFC58B45);
      case 'Профилактические осмотры':
        return const Color(0xFF9674B8);
      default:
        return const Color(0xFF247C69);
    }
  }

  Color _categoryBackground(String category) {
    switch (category) {
      case 'Анализы':
        return const Color(0xFFDDF0E9);
      case 'Врачи':
        return const Color(0xFFE7EFFA);
      case 'Инструментальная диагностика':
        return const Color(0xFFF8EDE0);
      case 'Профилактические осмотры':
        return const Color(0xFFF1EAF8);
      default:
        return const Color(0xFFDDF0E9);
    }
  }

  String get _purpose {
    final title = widget.examination.title.toLowerCase();

    if (title.contains('общий анализ крови')) {
      return 'Помогает оценить основные показатели крови: '
          'уровень гемоглобина, количество клеток крови и другие '
          'параметры. Результаты могут помочь врачу заметить '
          'признаки состояний, требующих дополнительной оценки.';
    }

    if (title.contains('биохимический')) {
      return 'Позволяет оценить отдельные показатели обмена веществ '
          'и работу некоторых органов. Состав исследования зависит '
          'от назначения врача.';
    }

    if (title.contains('мочи')) {
      return 'Помогает оценить физические и химические свойства мочи '
          'и выявить изменения, которые могут потребовать '
          'дополнительного обследования.';
    }

    if (title.contains('экг')) {
      return 'Позволяет зарегистрировать электрическую активность '
          'сердца и оценить некоторые особенности сердечного ритма.';
    }

    if (title.contains('узи')) {
      return 'Помогает визуализировать внутренние органы и оценить '
          'их структуру с помощью ультразвука.';
    }

    if (title.contains('флюорография')) {
      return 'Используется для профилактической оценки состояния '
          'органов грудной клетки. Необходимость и частота '
          'исследования определяются с учётом действующих '
          'рекомендаций и индивидуальных факторов.';
    }

    if (title.contains('диспансеризация')) {
      return 'Комплекс профилактических мероприятий, направленный '
          'на оценку состояния здоровья, выявление факторов риска '
          'и заболеваний на ранних стадиях.';
    }

    if (widget.examination.category == 'Врачи') {
      return 'Консультация специалиста помогает оценить жалобы, '
          'изучить историю здоровья, провести осмотр и определить, '
          'нужны ли дополнительные обследования.';
    }

    return 'Обследование помогает получить дополнительную '
        'информацию о состоянии здоровья. Необходимость его '
        'проведения определяется индивидуально.';
  }

  List<String> get _preparation {
    final title = widget.examination.title.toLowerCase();

    if (widget.examination.category == 'Анализы') {
      if (title.contains('мочи')) {
        return [
          'Уточните в лаборатории требования к сбору и доставке материала.',
          'Используйте стерильный контейнер, если он требуется.',
          'Соблюдайте правила гигиены перед сбором материала.',
        ];
      }

      return [
        'Уточните, нужно ли сдавать анализ натощак: это зависит от состава исследования.',
        'Сообщите врачу о принимаемых лекарствах и добавках.',
        'Следуйте инструкции лаборатории по подготовке и времени сдачи.',
      ];
    }

    if (widget.examination.category == 'Врачи') {
      return [
        'Подготовьте список жалоб и вопросов к специалисту.',
        'Возьмите результаты предыдущих обследований, если они есть.',
        'Подготовьте список принимаемых лекарств.',
      ];
    }

    if (widget.examination.category ==
        'Инструментальная диагностика') {
      return [
        'Уточните правила подготовки именно к этому исследованию.',
        'Возьмите направление и предыдущие результаты, если они есть.',
        'Сообщите медицинскому специалисту о беременности, '
            'аллергиях и важных особенностях здоровья, если это применимо.',
      ];
    }

    return [
      'Уточните перечень процедур, входящих в осмотр.',
      'Возьмите медицинские документы и результаты предыдущих обследований.',
      'Подготовьте информацию о хронических заболеваниях '
          'и принимаемых препаратах.',
    ];
  }

  String get _frequency {
    if (widget.examination.category == 'Врачи') {
      return 'По жалобам, результатам предыдущих осмотров '
          'и рекомендациям лечащего врача.';
    }

    if (widget.examination.category == 'Анализы') {
      return 'По медицинским показаниям. Частота зависит '
          'от вида анализа, возраста и состояния здоровья.';
    }

    if (widget.examination.category ==
        'Инструментальная диагностика') {
      return 'По показаниям и индивидуальному плану наблюдения. '
          'Для некоторых исследований важно учитывать '
          'предыдущие результаты и возможные риски.';
    }

    return 'По действующей программе профилактики, возрасту, '
        'факторам риска и индивидуальным рекомендациям врача.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final examination = widget.examination;
    final categoryColor = _categoryColor(examination.category);
    final categoryBackground = _categoryBackground(
      examination.category,
    );

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text(
          'Об обследовании',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 19,
          ),
        ),
        backgroundColor: colors.surface,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(
                theme,
                examination,
                categoryColor,
                categoryBackground,
              ),
              const SizedBox(height: 24),
              _buildInfoCard(
                theme: theme,
                icon: Icons.info_outline_rounded,
                title: 'Описание',
                content: examination.description,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                theme: theme,
                icon: Icons.flag_outlined,
                title: 'Цель обследования',
                content: _purpose,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(
                theme,
                'Как подготовиться',
                'Перед посещением',
              ),
              const SizedBox(height: 14),
              _buildPreparationCard(theme),
              const SizedBox(height: 24),
              _buildSectionTitle(
                theme,
                'Периодичность',
                'Справочная информация',
              ),
              const SizedBox(height: 14),
              _buildFrequencyCard(theme),
              const SizedBox(height: 16),
              _buildMedicalDisclaimer(theme),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: SizedBox(
          height: 54,
          child: FilledButton.icon(
            onPressed: _isAddedToPlan
                ? null
                : () {
                    setState(() {
                      _isAddedToPlan = true;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Обследование добавлено в ваш план',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
            icon: Icon(
              _isAddedToPlan
                  ? Icons.check_circle_outline
                  : Icons.add,
            ),
            label: Text(
              _isAddedToPlan
                  ? 'Добавлено в план'
                  : 'Добавить в мой план',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              disabledBackgroundColor:
                  colors.primary.withValues(alpha: 0.15),
              disabledForegroundColor: colors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero(
    ThemeData theme,
    Examination examination,
    Color categoryColor,
    Color categoryBackground,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: categoryBackground.withValues(
          alpha: theme.brightness == Brightness.dark ? 0.18 : 1,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              examination.icon,
              size: 29,
              color: categoryColor,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              examination.category,
              style: TextStyle(
                color: categoryColor,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            examination.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            examination.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 21,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    ThemeData theme,
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPreparationCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: _preparation.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 19,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFrequencyCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFE7EFFA).withValues(
          alpha: theme.brightness == Brightness.dark ? 0.12 : 0.7,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            color: Color(0xFF6594C7),
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _frequency,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalDisclaimer(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EDE0).withValues(
          alpha: theme.brightness == Brightness.dark ? 0.12 : 0.8,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            color: Color(0xFFC58B45),
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Информация носит справочный характер. '
              'Необходимость обследования, периодичность и '
              'подготовку определяет медицинский специалист '
              'с учётом возраста, состояния здоровья и показаний.',
              style: theme.textTheme.bodySmall?.copyWith(
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
