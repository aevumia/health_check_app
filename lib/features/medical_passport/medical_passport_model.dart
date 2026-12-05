class MedicalPassport {
  final String bloodGroup;
  final String rhFactor;
  final String allergies;
  final String chronicConditions;
  final String medications;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String additionalNotes;

  const MedicalPassport({
    this.bloodGroup = '',
    this.rhFactor = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.medications = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.additionalNotes = '',
  });

  MedicalPassport copyWith({
    String? bloodGroup,
    String? rhFactor,
    String? allergies,
    String? chronicConditions,
    String? medications,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? additionalNotes,
  }) {
    return MedicalPassport(
      bloodGroup: bloodGroup ?? this.bloodGroup,
      rhFactor: rhFactor ?? this.rhFactor,
      allergies: allergies ?? this.allergies,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      medications: medications ?? this.medications,
      emergencyContactName:
          emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      additionalNotes: additionalNotes ?? this.additionalNotes,
    );
  }
}