class MemberModel {
  final int id;
  final String name;
  final String surname;
  final String fullName;
  final String tc;
  final String schoolNumber;
  final String phoneNumber;
  final String className;
  final bool isActive;

  MemberModel({
    required this.id,
    required this.name,
    required this.surname,
    required this.fullName,
    required this.tc,
    required this.schoolNumber,
    required this.phoneNumber,
    required this.className,
    required this.isActive,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      surname: json['surname'] ?? '',
      fullName: json['fullName'] ?? '',
      tc: json['tc'] ?? '',
      schoolNumber: json['schoolNumber'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      className: json['class'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'surname': surname,
      'tc': tc,
      'schoolNumber': schoolNumber,
      'phoneNumber': phoneNumber,
      'class': className,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'surname': surname,
      'tc': tc,
      'schoolNumber': schoolNumber,
      'phoneNumber': phoneNumber,
      'class': className,
      'isActive': isActive,
    };
  }
}