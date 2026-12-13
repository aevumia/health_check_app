
class AppUser {
  String profileId;

  String fullName;
  String email;
  String phone;

  DateTime? birthDate;
  String gender;

  String bloodGroup;
  String rhesusFactor;

  String allergies;
  String chronicDiseases;
  String medications;
  String emergencyContact;

  // Рост в сантиметрах и вес в килограммах.
  double? heightCm;
  double? weightKg;

  AppUser({
    this.profileId = '',
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.birthDate,
    this.gender = '',
    this.bloodGroup = '',
    this.rhesusFactor = '',
    this.allergies = '',
    this.chronicDiseases = '',
    this.medications = '',
    this.emergencyContact = '',
    this.heightCm,
    this.weightKg,
  });

  String get firstName {
    if (fullName.trim().isEmpty) {
      return 'Пользователь';
    }

    return fullName.trim().split(' ').first;
  }

  /// Возраст пользователя в полных годах.
  int? get age {
    if (birthDate == null) return null;

    final now = DateTime.now();
    var result = now.year - birthDate!.year;

    final birthdayNotReached = now.month < birthDate!.month ||
        (now.month == birthDate!.month &&
            now.day < birthDate!.day);

    if (birthdayNotReached) {
      result--;
    }

    return result;
  }

  /// Индекс массы тела.
  double? get bmi {
    if (heightCm == null ||
        weightKg == null ||
        heightCm! <= 0 ||
        weightKg! <= 0) {
      return null;
    }

    final heightInMeters = heightCm! / 100;

    return weightKg! / (heightInMeters * heightInMeters);
  }

  Map<String, dynamic> toMap() {
    return {
      'profileId': profileId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'birthDate': birthDate?.toIso8601String(),
      'gender': gender,
      'bloodGroup': bloodGroup,
      'rhesusFactor': rhesusFactor,
      'allergies': allergies,
      'chronicDiseases': chronicDiseases,
      'medications': medications,
      'emergencyContact': emergencyContact,
      'heightCm': heightCm,
      'weightKg': weightKg,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      profileId: map['profileId'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      birthDate: map['birthDate'] != null
          ? DateTime.tryParse(map['birthDate'].toString())
          : null,
      gender: map['gender'] as String? ?? '',
      bloodGroup: map['bloodGroup'] as String? ?? '',
      rhesusFactor: map['rhesusFactor'] as String? ?? '',
      allergies: map['allergies'] as String? ?? '',
      chronicDiseases: map['chronicDiseases'] as String? ?? '',
      medications: map['medications'] as String? ?? '',
      emergencyContact: map['emergencyContact'] as String? ?? '',
      heightCm: (map['heightCm'] as num?)?.toDouble(),
      weightKg: (map['weightKg'] as num?)?.toDouble(),
    );
  }
}

class AppUserData {
  AppUserData._();

  static final AppUserData instance = AppUserData._();

  AppUser user = AppUser();

  bool isAuthenticated = false;
  bool isProfileCompleted = false;
  bool onboardingCompleted = false;

  void updateUser(AppUser newUser) {
    user = newUser;

    isProfileCompleted = newUser.fullName.trim().isNotEmpty &&
        newUser.birthDate != null &&
        newUser.gender.isNotEmpty;
  }

  void logout() {
    isAuthenticated = false;
    isProfileCompleted = false;
    user = AppUser();
  }
}
