
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'vaccination_model.dart';
import 'vaccination_details_screen.dart';
import 'add_vaccination_screen.dart';

class VaccinationCalendarScreen extends StatefulWidget {
  const VaccinationCalendarScreen({super.key});

  @override
  State<VaccinationCalendarScreen> createState() =>
      _VaccinationCalendarScreenState();
}

class _VaccinationCalendarScreenState
    extends State<VaccinationCalendarScreen> {
  final List<Vaccination> vaccinations = [
    Vaccination(
      id: '1',
      name: 'Вакцинация от гриппа',
      disease: 'Грипп',
      date: DateTime(2026, 12, 15),
      status: 'Запланирована',
      dose: 'Ежегодная вакцинация',
      notes: 'Дата указана для демонстрации интерфейса.',
    ),
    Vaccination(
      id: '2',
      name: 'Вакцинация от столбняка',
      disease: 'Столбняк',
      date: DateTime(2026, 11, 20),
      status: 'Выполнена',
      dose: 'Ревакцинация',
      notes: 'Дата указана для демонстрации интерфейса.',
    ),
  ];

  String selectedFilter = 'Все';

  List<Vaccination> get filteredVaccinations {
    if (selectedFilter == 'Все') return vaccinations;

    return vaccinations
        .where((item) => item.status == selectedFilter)
        .toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Future<void> _addVaccination() async {
    final result = await Navigator.push<Vaccination>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddVaccinationScreen(),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      vaccinations.add(result);
    });
  }

  void _openDetails(Vaccination vaccination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VaccinationDetailsScreen(
          vaccination: vaccination,
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context, String status) {
    final colors = Theme.of(context).colorScheme;

    switch (status) {
      case 'Выполнена':
        return colors.primary;
      case 'Просрочена':
        return colors.error;
      default:
        return const Color(0xFFE7A84B);
    }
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
            const SectionHeader(title: 'Список прививок'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['Все', 'Запланирована', 'Выполнена', 'Просрочена']
                  .map((filter) {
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
            if (filteredVaccinations.isEmpty)
              AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 42,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Прививок пока нет',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Добавьте запись, чтобы вести историю вакцинации.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                                '${vaccination.disease} · ${_formatDate(vaccination.date)}',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              StatusBadge(
                                label: vaccination.status,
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
        ),
      ),
    );
  }
}
