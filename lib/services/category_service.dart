import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/category_model.dart';

class CategoryService {
  final ApiClient _apiClient = ApiClient();

  Future<List<CategoryModel>> getActiveCategories({String? searchTerm}) async {
    String url = '${ApiConstants.categories}/active';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  Future<List<CategoryModel>> getPassiveCategories() async {
    final data =
        await _apiClient.get('${ApiConstants.categories}/passive') as List;
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  Future<CategoryModel> getCategoryById(int id) async {
    final data = await _apiClient.get('${ApiConstants.categories}/$id');
    return CategoryModel.fromJson(data);
  }

  Future<void> createCategory(CategoryModel category) async {
    await _apiClient.post(
      ApiConstants.categories,
      body: category.toCreateJson(),
    );
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _apiClient.put(
      '${ApiConstants.categories}/${category.id}',
      body: category.toUpdateJson(),
    );
  }

  Future<void> passiveCategory(int id) async {
    await _apiClient.delete('${ApiConstants.categories}/$id');
  }

  Future<void> activateCategory(int id) async {
    await _apiClient.post('${ApiConstants.categories}/$id/activate');
  }
}