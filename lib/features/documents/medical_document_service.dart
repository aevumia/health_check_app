
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart';
import 'medical_document_model.dart';

class MedicalDocumentService {
  MedicalDocumentService._();

  static final MedicalDocumentService instance =
      MedicalDocumentService._();

  final ApiClient _api = ApiClient.instance;

  Dio get dio => _api.dio;

  String get baseUrlForDownload => _api.dio.options.baseUrl;

  /// Получение списка медицинских документов.
  Future<List<MedicalDocument>> getDocuments(String profileId) async {
    final response = await _api.get(
      '/profiles/$profileId/documents',
    );

    final data = response.data;

    if (data is! List) {
      return [];
    }

    return data
        .map(
          (item) => MedicalDocument.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Загрузка медицинского документа.
  Future<MedicalDocument> uploadDocument({
    required String profileId,
    required String title,
    required String category,
    required String filePath,
    DateTime? documentDate,
    String? notes,
  }) async {
    try {
      final originalFileName = filePath.split(RegExp(r'[/\\]')).last;

      final file = File(filePath);

      if (!await file.exists()) {
        throw Exception('Файл не найден: $filePath');
      }

      // Читаем сигнатуру файла.
      final randomAccessFile = await file.open();
      final headerBytes = await randomAccessFile.read(16);
      await randomAccessFile.close();

      final fileSignature = headerBytes
          .map(
            (byte) => byte.toRadixString(16).padLeft(2, '0'),
          )
          .join(' ')
          .toUpperCase();

      // Определяем настоящий формат файла.
      final detectedFormat = _detectFileFormat(headerBytes);

      if (detectedFormat == null) {
        throw Exception(
          'Неподдерживаемый формат файла. '
          'Сигнатура: $fileSignature',
        );
      }

      final extension = detectedFormat.extension;
      final mimeType = detectedFormat.mimeType;

      // Исправляем расширение исходного имени.
      final lastDotIndex = originalFileName.lastIndexOf('.');

      final fileNameWithoutExtension = lastDotIndex > 0
          ? originalFileName.substring(0, lastDotIndex)
          : originalFileName;

      final fileName = '$fileNameWithoutExtension.$extension';

      debugPrint('========== DOCUMENT FILE DIAGNOSTICS ==========');
      debugPrint('Original name: $originalFileName');
      debugPrint('Corrected name: $fileName');
      debugPrint('Extension: $extension');
      debugPrint('MIME: $mimeType');
      debugPrint('Signature: $fileSignature');
      debugPrint('File size: ${await file.length()} bytes');
      debugPrint('===============================================');

      // Формируем multipart-запрос.
      final formData = FormData.fromMap({
        'title': title,
        'category': category,
        if (documentDate != null)
          'document_date':
              documentDate.toIso8601String().split('T').first,
        if (notes != null && notes.trim().isNotEmpty)
          'notes': notes.trim(),
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
          contentType: DioMediaType.parse(mimeType),
        ),
      });

      final response = await dio.post(
        '${dio.options.baseUrl}/api/v1/profiles/$profileId/documents',
        data: formData,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
        ),
      );

      return MedicalDocument.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      debugPrint('========== DOCUMENT UPLOAD ERROR ==========');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Response: ${e.response?.data}');
      debugPrint('Message: ${e.message}');
      debugPrint('===========================================');
      rethrow;
    }
  }

  /// Удаление медицинского документа.
  Future<void> deleteDocument({
    required String profileId,
    required String documentId,
  }) async {
    await _api.delete(
      '/profiles/$profileId/documents/$documentId',
    );
  }

  /// Определение формата по сигнатуре файла.
  _DetectedFileFormat? _detectFileFormat(List<int> bytes) {
    // JPEG
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return const _DetectedFileFormat(
        extension: 'jpg',
        mimeType: 'image/jpeg',
      );
    }

    // PNG
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return const _DetectedFileFormat(
        extension: 'png',
        mimeType: 'image/png',
      );
    }

    // WEBP
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return const _DetectedFileFormat(
        extension: 'webp',
        mimeType: 'image/webp',
      );
    }

    // PDF
    if (bytes.length >= 5 &&
        String.fromCharCodes(bytes.sublist(0, 5)) == '%PDF-') {
      return const _DetectedFileFormat(
        extension: 'pdf',
        mimeType: 'application/pdf',
      );
    }

    return null;
  }
}

/// Информация об определённом формате файла.
class _DetectedFileFormat {
  final String extension;
  final String mimeType;

  const _DetectedFileFormat({
    required this.extension,
    required this.mimeType,
  });
}
