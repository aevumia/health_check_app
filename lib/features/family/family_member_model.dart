
class FamilyMember {
  final String id;
  final String fullName;
  final String? phone;
  final DateTime? birthDate;
  final String? gender;
  final String? relationType;
  final String profileType;
  final String? linkedUserId;
  final DateTime? createdAt;

  const FamilyMember({
    required this.id,
    required this.fullName,
    this.phone,
    this.birthDate,
    this.gender,
    this.relationType,
    required this.profileType,
    this.linkedUserId,
    this.createdAt,
  });

  bool get isSelf => profileType == 'self';

  int? get age {
    if (birthDate == null) return null;

    final now = DateTime.now();
    var result = now.year - birthDate!.year;

    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month &&
            now.day < birthDate!.day)) {
      result--;
    }

    return result;
  }

  String get ageLabel {
    final value = age;

    if (value == null) return 'Возраст не указан';

    if (value % 10 == 1 && value % 100 != 11) {
      return '$value год';
    }

    if ([2, 3, 4].contains(value % 10) &&
        ![12, 13, 14].contains(value % 100)) {
      return '$value года';
    }

    return '$value лет';
  }

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      phone: json['phone']?.toString(),
      birthDate: json['birth_date'] == null
          ? null
          : DateTime.tryParse(json['birth_date'].toString()),
      gender: json['gender']?.toString(),
      relationType: json['relation_type']?.toString(),
      profileType: json['profile_type']?.toString() ?? 'dependent',
      linkedUserId: json['linked_user_id']?.toString(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}
