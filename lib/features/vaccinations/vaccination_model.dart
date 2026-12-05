
class Vaccination {
  final String id;
  final String name;
  final String disease;
  final DateTime date;
  final String status;
  final String dose;
  final String notes;

  const Vaccination({
    required this.id,
    required this.name,
    required this.disease,
    required this.date,
    required this.status,
    this.dose = '',
    this.notes = '',
  });

  Vaccination copyWith({
    String? id,
    String? name,
    String? disease,
    DateTime? date,
    String? status,
    String? dose,
    String? notes,
  }) {
    return Vaccination(
      id: id ?? this.id,
      name: name ?? this.name,
      disease: disease ?? this.disease,
      date: date ?? this.date,
      status: status ?? this.status,
      dose: dose ?? this.dose,
      notes: notes ?? this.notes,
    );
  }
}
