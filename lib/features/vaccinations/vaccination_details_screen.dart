
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'vaccination_model.dart';

class VaccinationDetailsScreen extends StatelessWidget {
  final Vaccination vaccination;

  const VaccinationDetailsScreen({
    super.key,
    required this.vaccination,
  });

  String get formattedDate {
    final date = vaccination.date;
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Информация о прививке')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.vaccines_outlined,
                      color: colors.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    vaccination.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vaccination.disease,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  StatusBadge(label: vaccination.status),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Сведения'),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  _detailRow(context, 'Дата', formattedDate),
                  _detailRow(
                    context,
                    'Заболевание',
                    vaccination.disease,
                  ),
                  _detailRow(
                    context,
                    'Доза / этап',
                    vaccination.dose.isEmpty
                        ? 'Не указано'
                        : vaccination.dose,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Примечания'),
            const SizedBox(height: 12),
            AppCard(
              child: Text(
                vaccination.notes.isEmpty
                    ? 'Дополнительная информация не добавлена.'
                    : vaccination.notes,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppCard(
              backgroundColor: colors.surfaceContainerHighest,
              borderColor: colors.surfaceContainerHighest,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Сроки и необходимость вакцинации определяются '
                      'индивидуально медицинским специалистом. '
                      'Информация в приложении не заменяет консультацию врача.',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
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
  }

  Widget _detailRow(
    BuildContext context,
    String title,
    String value,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
