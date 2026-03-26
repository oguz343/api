import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/author_model.dart';

class AuthorService {
  final ApiClient _apiClient = ApiClient();

  Future<List<AuthorModel>> getActiveAuthors({String? searchTerm}) async {
    String url = '${ApiConstants.authors}/active';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => AuthorModel.fromJson(e)).toList();
  }

  Future<List<AuthorModel>> getPassiveAuthors() async {
    final data = await _apiClient.get('${ApiConstants.authors}/passive') as List;
    return data.map((e) => AuthorModel.fromJson(e)).toList();
  }

  Future<AuthorModel> getAuthorById(int id) async {
    final data = await _apiClient.get('${ApiConstants.authors}/$id');
    return AuthorModel.fromJson(data);
  }

  Future<void> createAuthor(AuthorModel author) async {
    await _apiClient.post(
      ApiConstants.authors,
      body: author.toCreateJson(),
    );
  }

  Future<void> updateAuthor(AuthorModel author) async {
    await _apiClient.put(
      '${ApiConstants.authors}/${author.id}',
      body: author.toUpdateJson(),
    );
  }

  Future<void> passiveAuthor(int id) async {
    await _apiClient.delete('${ApiConstants.authors}/$id');
  }

  Future<void> activateAuthor(int id) async {
    await _apiClient.post('${ApiConstants.authors}/$id/activate');
  }
}