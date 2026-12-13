
class Vaccination {
  final String id;
  final String profileId;
  final String name;
  final String disease;
  final DateTime date;
  final String status;
  final String dose;
  final String notes;

  const Vaccination({
    required this.id,
    this.profileId = '',
    required this.name,
    this.disease = '',
    required this.date,
    required this.status,
    this.dose = '',
    this.notes = '',
  });

  factory Vaccination.fromJson(Map<String, dynamic> json) {
    return Vaccination(
      id: json['id']?.toString() ?? '',
      profileId: json['profile_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      disease: json['disease']?.toString() ?? '',
      date: DateTime.tryParse(
            json['vaccination_date']?.toString() ?? '',
          ) ??
          DateTime.now(),
      status: json['status']?.toString() ?? 'planned',
      dose: json['dose']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'disease': disease.isEmpty ? null : disease,
      'vaccination_date': _formatDate(date),
      'status': status,
      'dose': dose.isEmpty ? null : dose,
      'notes': notes.isEmpty ? null : notes,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return toCreateJson();
  }

  String _formatDate(DateTime value) {
    final dateOnly = DateTime(value.year, value.month, value.day);

    return '${dateOnly.year}-'
        '${dateOnly.month.toString().padLeft(2, '0')}-'
        '${dateOnly.day.toString().padLeft(2, '0')}';
  }

  String get statusLabel {
    switch (status) {
      case 'planned':
        return 'Запланирована';
      case 'completed':
        return 'Выполнена';
      case 'overdue':
        return 'Просрочена';
      default:
        return status;
    }
  }

  Vaccination copyWith({
    String? id,
    String? profileId,
    String? name,
    String? disease,
    DateTime? date,
    String? status,
    String? dose,
    String? notes,
  }) {
    return Vaccination(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      disease: disease ?? this.disease,
      date: date ?? this.date,
      status: status ?? this.status,
      dose: dose ?? this.dose,
      notes: notes ?? this.notes,
    );
  }
}
