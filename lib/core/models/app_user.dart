
class AppUser {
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

  AppUser({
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
  });

  String get firstName {
    if (fullName.trim().isEmpty) return 'Пользователь';
    return fullName.trim().split(' ').first;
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
