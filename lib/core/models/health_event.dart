
import 'package:flutter/material.dart';

enum EventStatus {
  upcoming,
  overdue,
  completed,
}

class HealthEvent {
  final String id;
  final String title;
  final String category;
  final DateTime date;
  final String subtitle;
  final EventStatus status;
  final IconData icon;
  final String doctor;
  final String clinic;
  final String notes;

  const HealthEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.subtitle,
    required this.status,
    required this.icon,
    this.doctor = '',
    this.clinic = '',
    this.notes = '',
  });

  HealthEvent copyWith({
    String? id,
    String? title,
    String? category,
    DateTime? date,
    String? subtitle,
    EventStatus? status,
    IconData? icon,
    String? doctor,
    String? clinic,
    String? notes,
  }) {
    return HealthEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      date: date ?? this.date,
      subtitle: subtitle ?? this.subtitle,
      status: status ?? this.status,
      icon: icon ?? this.icon,
      doctor: doctor ?? this.doctor,
      clinic: clinic ?? this.clinic,
      notes: notes ?? this.notes,
    );
  }
}

class HealthEventStore extends ChangeNotifier {
  HealthEventStore._();

  static final HealthEventStore instance = HealthEventStore._();

  final List<HealthEvent> _events = [
    HealthEvent(
      id: 'demo_1',
      title: 'Общий анализ крови',
      category: 'Анализы',
      date: DateTime(2026, 12, 12),
      subtitle: 'Плановое обследование',
      status: EventStatus.upcoming,
      icon: Icons.water_drop_outlined,
    ),
    HealthEvent(
      id: 'demo_2',
      title: 'Приём терапевта',
      category: 'Врачи',
      date: DateTime(2026, 12, 15),
      subtitle: 'Профилактический осмотр',
      status: EventStatus.upcoming,
      icon: Icons.medical_services_outlined,
    ),
    HealthEvent(
      id: 'demo_3',
      title: 'Стоматолог',
      category: 'Врачи',
      date: DateTime(2026, 11, 20),
      subtitle: 'Плановый осмотр',
      status: EventStatus.completed,
      icon: Icons.health_and_safety_outlined,
    ),
    HealthEvent(
      id: 'demo_4',
      title: 'Витамин D',
      category: 'Анализы',
      date: DateTime(2026, 11, 25),
      subtitle: 'Контроль уровня витамина',
      status: EventStatus.overdue,
      icon: Icons.science_outlined,
    ),
    HealthEvent(
      id: 'demo_5',
      title: 'Общий анализ мочи',
      category: 'Анализы',
      date: DateTime(2026, 12, 18),
      subtitle: 'Плановое обследование',
      status: EventStatus.upcoming,
      icon: Icons.biotech_outlined,
    ),
  ];

  List<HealthEvent> get events => List.unmodifiable(_events);

  List<HealthEvent> getSortedEvents() {
    final result = [..._events];
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  List<HealthEvent> eventsForDate(DateTime date) {
    return getSortedEvents().where((event) {
      return _sameDay(event.date, date);
    }).toList();
  }

  List<HealthEvent> eventsForMonth(DateTime month) {
    return getSortedEvents().where((event) {
      return event.date.year == month.year &&
          event.date.month == month.month;
    }).toList();
  }

  void addEvent(HealthEvent event) {
    _events.add(event);
    notifyListeners();
  }

  void removeEvent(HealthEvent event) {
    _events.removeWhere((item) => item.id == event.id);
    notifyListeners();
  }

  void updateEvent(HealthEvent updatedEvent) {
    final index = _events.indexWhere(
      (event) => event.id == updatedEvent.id,
    );

    if (index == -1) return;

    _events[index] = updatedEvent;
    notifyListeners();
  }

  bool _sameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}
