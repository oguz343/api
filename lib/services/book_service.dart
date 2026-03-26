import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/book_model.dart';
import '../models/lookup_model.dart';

class BookService {
  final ApiClient _apiClient = ApiClient();

  Future<List<BookModel>> getActiveBooks({
    String? searchTerm,
    int? categoryId,
    int? authorId,
  }) async {
    String url = '${ApiConstants.books}/active';
    final queryParams = <String>[];

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      queryParams.add('searchTerm=${Uri.encodeComponent(searchTerm.trim())}');
    }

    if (categoryId != null && categoryId > 0) {
      queryParams.add('categoryId=$categoryId');
    }

    if (authorId != null && authorId > 0) {
      queryParams.add('authorId=$authorId');
    }

    if (queryParams.isNotEmpty) {
      url += '?${queryParams.join('&')}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => BookModel.fromJson(e)).toList();
  }

  Future<List<BookModel>> getPassiveBooks() async {
    final data = await _apiClient.get('${ApiConstants.books}/passive') as List;
    return data.map((e) => BookModel.fromJson(e)).toList();
  }

  Future<BookModel> getBookById(int id) async {
    final data = await _apiClient.get('${ApiConstants.books}/$id');
    return BookModel.fromJson(data);
  }

  Future<void> createBook(BookModel book) async {
    await _apiClient.post(
      ApiConstants.books,
      body: book.toCreateJson(),
    );
  }

  Future<void> updateBook(BookModel book) async {
    await _apiClient.put(
      '${ApiConstants.books}/${book.id}',
      body: book.toUpdateJson(),
    );
  }

  Future<void> passiveBook(int id) async {
    await _apiClient.delete('${ApiConstants.books}/$id');
  }

  Future<void> activateBook(int id) async {
    await _apiClient.post('${ApiConstants.books}/$id/activate');
  }

  Future<List<LookupModel>> getCategories() async {
    final data =
        await _apiClient.get('${ApiConstants.books}/lookups/categories') as List;
    return data.map((e) => LookupModel.fromJson(e)).toList();
  }

  Future<List<LookupModel>> getAuthors() async {
    final data =
        await _apiClient.get('${ApiConstants.books}/lookups/authors') as List;
    return data.map((e) => LookupModel.fromJson(e)).toList();
  }
}