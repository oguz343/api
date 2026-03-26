class AuthorModel {
  final int id;
  final String name;
  final String surname;
  final String fullName;
  final bool isActive;

  AuthorModel({
    required this.id,
    required this.name,
    required this.surname,
    required this.fullName,
    required this.isActive,
  });

  factory AuthorModel.fromJson(Map<String, dynamic> json) {
    return AuthorModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      surname: json['surname'] ?? '',
      fullName: json['fullName'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'surname': surname,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'surname': surname,
      'isActive': isActive,
    };
  }
}