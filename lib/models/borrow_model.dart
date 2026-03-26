class BorrowModel {
  final int id;
  final int bookId;
  final String bookName;
  final int memberId;
  final String memberFullName;
  final DateTime borrowDate;
  final DateTime? returnDate;
  final bool isReturned;

  BorrowModel({
    required this.id,
    required this.bookId,
    required this.bookName,
    required this.memberId,
    required this.memberFullName,
    required this.borrowDate,
    required this.returnDate,
    required this.isReturned,
  });

  factory BorrowModel.fromJson(Map<String, dynamic> json) {
    return BorrowModel(
      id: json['id'] ?? 0,
      bookId: json['bookId'] ?? 0,
      bookName: json['bookName'] ?? '',
      memberId: json['memberId'] ?? 0,
      memberFullName: json['memberFullName'] ?? '',
      borrowDate: DateTime.tryParse(json['borrowDate'] ?? '') ?? DateTime.now(),
      returnDate: json['returnDate'] != null
          ? DateTime.tryParse(json['returnDate'])
          : null,
      isReturned: json['isReturned'] ?? false,
    );
  }
}