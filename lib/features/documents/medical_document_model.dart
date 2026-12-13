
class MedicalDocument {
  final String id;
  final String profileId;
  final String title;
  final String category;

  /// Путь к локальному файлу. Используется старой версией экрана.
  final String imagePath;

  /// MIME-тип файла, например application/pdf или image/jpeg.
  final String? mimeType;

  /// Размер файла в байтах.
  final int? fileSize;

  final DateTime date;
  final DateTime createdAt;
  final String notes;

  const MedicalDocument({
    required this.id,
    this.profileId = '',
    required this.title,
    required this.category,
    this.imagePath = '',
    this.mimeType,
    this.fileSize,
    required this.date,
    DateTime? createdAt,
    this.notes = '',
  }) : createdAt = createdAt ?? date;

  /// Определяет, является ли документ PDF.
  bool get isPdf => mimeType == 'application/pdf';

  /// Определяет, является ли документ изображением.
  bool get isImage => mimeType?.startsWith('image/') ?? false;

  /// Форматирует размер файла для интерфейса.
  String get formattedFileSize {
    if (fileSize == null || fileSize == 0) {
      return 'Размер неизвестен';
    }

    if (fileSize! < 1024) {
      return '$fileSize Б';
    }

    if (fileSize! < 1024 * 1024) {
      return '${(fileSize! / 1024).toStringAsFixed(1)} КБ';
    }

    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} МБ';
  }

  factory MedicalDocument.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.parse(
      json['created_at'].toString(),
    ).toLocal();

    final documentDate = json['document_date'] == null
        ? createdAt
        : DateTime.parse(
            json['document_date'].toString(),
          );

    return MedicalDocument(
      id: json['id'].toString(),
      profileId: json['profile_id'].toString(),
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Прочее',
      mimeType: json['mime_type']?.toString(),
      fileSize: json['file_size'] == null
          ? null
          : (json['file_size'] as num).toInt(),
      date: documentDate,
      createdAt: createdAt,
      notes: json['notes']?.toString() ?? '',
    );
  }

  MedicalDocument copyWith({
    String? id,
    String? profileId,
    String? title,
    String? category,
    String? imagePath,
    String? mimeType,
    int? fileSize,
    DateTime? date,
    DateTime? createdAt,
    String? notes,
  }) {
    return MedicalDocument(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      title: title ?? this.title,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }
}
