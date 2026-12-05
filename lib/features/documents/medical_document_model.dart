
class MedicalDocument {
  final String id;
  final String title;
  final String category;
  final String imagePath;
  final DateTime date;
  final String notes;

  const MedicalDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.imagePath,
    required this.date,
    this.notes = '',
  });

  MedicalDocument copyWith({
    String? id,
    String? title,
    String? category,
    String? imagePath,
    DateTime? date,
    String? notes,
  }) {
    return MedicalDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
}
