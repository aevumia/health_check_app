
import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../medical_passport/medical_passport_model.dart';
import '../medical_passport/medical_passport_screen.dart';

class FamilyMedicalPassportScreen extends StatefulWidget {
  final String profileId;
  final String memberName;

  const FamilyMedicalPassportScreen({
    super.key,
    required this.profileId,
    required this.memberName,
  });

  @override
  State<FamilyMedicalPassportScreen> createState() =>
      _FamilyMedicalPassportScreenState();
}

class _FamilyMedicalPassportScreenState
    extends State<FamilyMedicalPassportScreen> {
  MedicalPassport? _passport;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPassport();
  }

  Future<void> _loadPassport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiClient.instance.get<dynamic>(
        '/api/v1/profiles/${widget.profileId}/medical',
      );

      if (response.data is! Map) {
        throw const FormatException(
          'Сервер вернул некорректные данные медицинского профиля',
        );
      }

      final data = Map<String, dynamic>.from(response.data as Map);

      final passport = MedicalPassport(
        bloodGroup: _value(data, 'blood_group'),
        rhFactor: _value(data, 'rh_factor'),
        allergies: _value(data, 'allergies'),
        chronicConditions: _value(data, 'chronic_conditions'),
        medications: _value(data, 'medications'),
        emergencyContactName: _value(data, 'emergency_contact_name'),
        emergencyContactPhone: _value(data, 'emergency_contact_phone'),
        additionalNotes: _value(data, 'additional_notes'),
      );

      if (!mounted) return;

      setState(() {
        _passport = passport;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Не удалось загрузить медицинский паспорт';
      });
    }
  }

  String _value(Map<String, dynamic> data, String key) {
    return data[key]?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (_passport != null) {
      return MedicalPassportScreen(
        initialPassport: _passport,
      );
    }

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Медицинский паспорт',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _isLoading
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Загружаем медицинские данные...'),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: colors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage ?? 'Произошла ошибка',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.memberName,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _loadPassport,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
