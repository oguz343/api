class CategoryModel {
  final int id;
  final String categoryName;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.categoryName,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'categoryName': categoryName,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'categoryName': categoryName,
      'isActive': isActive,
    };
  }
}