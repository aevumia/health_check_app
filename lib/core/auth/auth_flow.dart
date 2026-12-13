
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../network/api_client.dart';
import '../storage/token_storage.dart';
import '../../features/auth/profile_setup_screen.dart';
import '../../core/navigation/main_navigation.dart';
import '../../features/auth/auth_screen.dart';

class AuthFlow {
  AuthFlow._();

  static Future<Widget> resolveDestination() async {
    try {
      final api = ApiClient.instance;

      // Проверяем JWT.
      final userResponse = await api.get<dynamic>(
        '/api/v1/auth/me',
      );

      final userData = Map<String, dynamic>.from(
        userResponse.data as Map,
      );

      // Получаем доступные профили.
      final profilesResponse = await api.get<dynamic>(
        '/api/v1/profiles',
      );

      final profiles = (profilesResponse.data as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      // Ищем собственный профиль.
      final selfProfiles = profiles.where(
        (profile) => profile['profile_type'] == 'self',
      );

      if (selfProfiles.isEmpty) {
        AppUserData.instance.user.email =
            userData['email']?.toString() ?? '';

        AppUserData.instance.isAuthenticated = true;

        return const ProfileSetupScreen();
      }

      final profile = selfProfiles.first;
      final profileId = profile['id']?.toString();

      if (profileId == null || profileId.isEmpty) {
        throw Exception('Сервер вернул некорректный профиль');
      }

      // Загружаем медицинскую карточку.
      final medicalResponse = await api.get<dynamic>(
        '/api/v1/profiles/$profileId/medical',
      );

      final medical = Map<String, dynamic>.from(
        medicalResponse.data as Map,
      );

      // Загружаем историю ИМТ.
      final bmiResponse = await api.get<dynamic>(
        '/api/v1/profiles/$profileId/bmi',
      );

      final bmiRecords = (bmiResponse.data as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      // Находим последнее измерение.
      Map<String, dynamic>? latestBmiRecord;

      for (final record in bmiRecords) {
        final measuredAt = DateTime.tryParse(
          record['measured_at']?.toString() ?? '',
        );

        if (measuredAt == null) continue;

        if (latestBmiRecord == null) {
          latestBmiRecord = record;
          continue;
        }

        final latestDate = DateTime.tryParse(
          latestBmiRecord['measured_at']?.toString() ?? '',
        );

        if (latestDate != null && measuredAt.isAfter(latestDate)) {
          latestBmiRecord = record;
        }
      }

      // Преобразуем числа, даже если API вернул их строками.
      double? parseDouble(dynamic value) {
        if (value == null) return null;
        if (value is num) return value.toDouble();
        if (value is String) return double.tryParse(value);
        return null;
      }

      final height = latestBmiRecord == null
          ? null
          : parseDouble(latestBmiRecord['height_cm']);

      final weight = latestBmiRecord == null
          ? null
          : parseDouble(latestBmiRecord['weight_kg']);

      // Дата рождения.
      final birthDateValue = profile['birth_date'];
      final birthDate = birthDateValue == null
          ? null
          : DateTime.tryParse(birthDateValue.toString());

      final rhFactor = medical['rh_factor']?.toString();

      final currentUser = AppUser(
        profileId: profileId,
        fullName: profile['full_name']?.toString() ?? '',
        email: userData['email']?.toString() ?? '',
        phone: profile['phone']?.toString() ?? '',
        birthDate: birthDate,
        gender: profile['gender']?.toString() ?? '',
        bloodGroup: medical['blood_group']?.toString() ?? '',
        rhesusFactor: rhFactor == '+'
            ? 'Положительный'
            : rhFactor == '-'
                ? 'Отрицательный'
                : '',
        allergies: medical['allergies']?.toString() ?? '',
        chronicDiseases:
            medical['chronic_conditions']?.toString() ?? '',
        medications: medical['medications']?.toString() ?? '',
        emergencyContact:
            medical['emergency_contact_phone']?.toString() ?? '',
        heightCm: height,
        weightKg: weight,
      );

      AppUserData.instance.updateUser(currentUser);
      AppUserData.instance.isAuthenticated = true;

      return const MainNavigation();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await TokenStorage.instance.deleteToken();
        AppUserData.instance.logout();
        return const AuthScreen();
      }

      rethrow;
    }
  }
}
