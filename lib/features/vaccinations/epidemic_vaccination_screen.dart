
import 'package:flutter/material.dart';

import 'epidemic_vaccination_model.dart';
import 'epidemic_vaccination_service.dart';
import 'epidemic_vaccination_labels.dart';

class EpidemicVaccinationScreen extends StatefulWidget {
  final String profileId;

  const EpidemicVaccinationScreen({
    super.key,
    required this.profileId,
  });

  @override
  State<EpidemicVaccinationScreen> createState() =>
      _EpidemicVaccinationScreenState();
}

class _EpidemicVaccinationScreenState
    extends State<EpidemicVaccinationScreen> {
  late Future<EpidemicVaccinationResponse> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<EpidemicVaccinationResponse> _load() {
    return EpidemicVaccinationService.instance
        .getIndications(widget.profileId);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Эпидемиологические показания'),
      ),
      body: FutureBuilder<EpidemicVaccinationResponse>(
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

          final response = snapshot.data;

          if (response == null) {
            return _buildError('Не удалось получить данные.');
          }

          if (response.indications.isEmpty) {
            return _buildEmpty();
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSummary(response),
                const SizedBox(height: 16),
                _buildMedicalWarning(),
                const SizedBox(height: 24),
                _buildSectionTitle('Найденные показания'),
                const SizedBox(height: 12),
                ...response.indications.map(
                  (indication) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildIndicationCard(indication),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Данные сформированы на основании указанной '
                  'информации о факторах риска. Они не являются '
                  'назначением вакцинации.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummary(EpidemicVaccinationResponse response) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Результаты оценки',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildCounter(
                  response.total,
                  'Всего',
                  colors.primary,
                ),
                _buildCounter(
                  response.potentialTotal,
                  'Возможные',
                  Colors.orange,
                ),
                _buildCounter(
                  response.requiresReviewTotal,
                  'Уточнить',
                  colors.error,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  response.riskProfileCompleted
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                  size: 20,
                  color: response.riskProfileCompleted
                      ? Colors.green
                      : colors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    response.riskProfileCompleted
                        ? 'Анкета факторов риска заполнена'
                        : 'Анкета факторов риска заполнена не полностью',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounter(int value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalWarning() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.medical_services_outlined,
            color: colors.error,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Все найденные показания требуют оценки медицинским '
              'специалистом. Перед вакцинацией необходимо уточнить '
              'эпидемиологические обстоятельства, противопоказания '
              'и историю прививок.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }

  Widget _buildIndicationCard(
    EpidemicVaccinationIndication indication,
  ) {
    final colors = Theme.of(context).colorScheme;

    final isPotential = indication.isPotential;
    final statusColor = isPotential
        ? Colors.orange
        : colors.error;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(
          isPotential
              ? Icons.help_outline
              : Icons.fact_check_outlined,
          color: statusColor,
        ),
        title: Text(
          indication.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            indication.disease,
          ),
        ),
        trailing: const Icon(Icons.expand_more),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(indication.statusLabel),
              backgroundColor: statusColor.withValues(alpha: 0.12),
              labelStyle: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (indication.categories.isNotEmpty)
            _buildInfoBlock(
              'Категории',
              indication.categories,
            ),
          if (indication.conditions.isNotEmpty)
            _buildInfoBlock(
              'Условия',
              indication.conditions,
            ),
          if (indication.matchedFactors.isNotEmpty)
            _buildInfoBlock(
              'Совпавшие факторы',
              indication.matchedFactors,
            ),
          if (indication.unknownFactors.isNotEmpty)
            _buildInfoBlock(
              'Требуют уточнения',
              indication.unknownFactors,
            ),
          if (indication.notes != null &&
              indication.notes!.isNotEmpty)
            _buildTextBlock('Примечание', indication.notes!),
          if (indication.source != null &&
              indication.source!.isNotEmpty)
            _buildTextBlock('Источник', indication.source!),
          if (indication.requiresHistory)
            _buildTextBlock(
              'История вакцинации',
              'Необходимо проверить предыдущие прививки.',
            ),
          if (indication.requiresClinicalReview)
            _buildTextBlock(
              'Медицинская проверка',
              'Требуется клиническая оценка специалистом.',
            ),
        ],
      ),
    );
  }

  Widget _buildInfoBlock(String title, List<String> values) {
  final translatedValues =
      EpidemicVaccinationLabels.translateList(values);

  return _buildTextBlock(
    title,
    translatedValues.join(', '),
  );
}

  Widget _buildTextBlock(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(value),
        ],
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
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Не удалось загрузить показания',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.verified_outlined,
              size: 48,
            ),
            SizedBox(height: 12),
            Text(
              'Эпидемиологические показания не найдены',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
