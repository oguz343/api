class BookModel {
  final int id;
  final String bookName;
  final int stock;
  final int categoryId;
  final String categoryName;
  final int authorId;
  final String authorFullName;
  final bool isActive;

  BookModel({
    required this.id,
    required this.bookName,
    required this.stock,
    required this.categoryId,
    required this.categoryName,
    required this.authorId,
    required this.authorFullName,
    required this.isActive,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] ?? 0,
      bookName: json['bookName'] ?? '',
      stock: json['stock'] ?? 0,
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      authorId: json['authorId'] ?? 0,
      authorFullName: json['authorFullName'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'bookName': bookName,
      'stock': stock,
      'categoryId': categoryId,
      'authorId': authorId,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'bookName': bookName,
      'stock': stock,
      'categoryId': categoryId,
      'authorId': authorId,
      'isActive': isActive,
    };
  }
}