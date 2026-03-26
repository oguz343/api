import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/borrow_model.dart';
import '../models/lookup_model.dart';

class BorrowService {
  final ApiClient _apiClient = ApiClient();

  Future<List<BorrowModel>> getActiveBorrows({String? searchTerm}) async {
    String url = '${ApiConstants.borrows}/active';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => BorrowModel.fromJson(e)).toList();
  }

  Future<List<BorrowModel>> getReturnedBorrows({String? searchTerm}) async {
    String url = '${ApiConstants.borrows}/returned';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => BorrowModel.fromJson(e)).toList();
  }

  Future<void> createBorrow({
    required int bookId,
    required int memberId,
  }) async {
    await _apiClient.post(
      ApiConstants.borrows,
      body: {
        'bookId': bookId,
        'memberId': memberId,
      },
    );
  }

  Future<void> returnBorrow(int id) async {
    await _apiClient.post(
      '${ApiConstants.borrows}/$id/return',
      body: {},
    );
  }

  Future<List<LookupModel>> getAvailableBooks({String? searchTerm}) async {
    String url = '${ApiConstants.borrows}/lookups/books';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => LookupModel.fromJson(e)).toList();
  }

  Future<List<LookupModel>> getActiveMembers({String? searchTerm}) async {
    String url = '${ApiConstants.borrows}/lookups/members';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => LookupModel.fromJson(e)).toList();
  }
}