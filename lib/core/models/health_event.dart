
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

  final List<HealthEvent> _events = [];

  List<HealthEvent> get events => List.unmodifiable(_events);

  /// События в хронологическом порядке.
  List<HealthEvent> getSortedEvents() {
    final result = [..._events];
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  /// События за выбранный день.
  List<HealthEvent> eventsForDate(DateTime date) {
    return getSortedEvents().where((event) {
      return _sameDay(event.date, date);
    }).toList();
  }

  /// События за выбранный месяц.
  List<HealthEvent> eventsForMonth(DateTime month) {
    return getSortedEvents().where((event) {
      return event.date.year == month.year &&
          event.date.month == month.month;
    }).toList();
  }

  /// Полная замена списка данными с сервера.
  void replaceEvents(List<HealthEvent> events) {
    _events
      ..clear()
      ..addAll(events);

    notifyListeners();
  }

  /// Добавление нового события.
  void addEvent(HealthEvent event) {
    final index = _events.indexWhere(
      (item) => item.id == event.id,
    );

    if (index == -1) {
      _events.add(event);
    } else {
      _events[index] = event;
    }

    notifyListeners();
  }

  /// Удаление события.
  void removeEvent(HealthEvent event) {
    _events.removeWhere((item) => item.id == event.id);
    notifyListeners();
  }

  /// Обновление события.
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
