import '../../core/network/api_client.dart';
import 'family_member_model.dart';

class FamilyService {
  FamilyService._();

  static final FamilyService instance = FamilyService._();

  final ApiClient _api = ApiClient.instance;

  /// Получение всех доступных медицинских профилей.
  Future<List<FamilyMember>> getProfiles() async {
    final response = await _api.get<dynamic>(
      '/api/v1/profiles',
    );

    if (response.data is! List) {
      throw const FormatException(
        'Сервер вернул некорректный список профилей',
      );
    }

    return (response.data as List)
        .map(
          (item) => FamilyMember.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  /// Создание семейного профиля.
  Future<FamilyMember> createProfile({
    required String fullName,
    String? phone,
    DateTime? birthDate,
    String? gender,
    String? relationType,
  }) async {
    final response = await _api.post<dynamic>(
      '/api/v1/profiles',
      data: {
        'full_name': fullName.trim(),
        'phone': phone?.trim().isEmpty == true
            ? null
            : phone?.trim(),
        'birth_date': birthDate == null
            ? null
            : _formatDate(birthDate),
        'gender': gender,
        'relation_type': relationType,
        'profile_type': 'dependent',
      },
    );

    return FamilyMember.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  /// Обновление личных данных профиля.
  Future<FamilyMember> updateProfile({
    required String profileId,
    required String fullName,
    String? phone,
    DateTime? birthDate,
    String? gender,
  }) async {
    final response = await _api.patch<dynamic>(
      '/api/v1/profiles/$profileId',
      data: {
        'full_name': fullName.trim(),
        'phone': phone?.trim().isEmpty == true
            ? null
            : phone?.trim(),
        'birth_date': birthDate == null
            ? null
            : _formatDate(birthDate),
        'gender': gender,
      },
    );

    return FamilyMember.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
