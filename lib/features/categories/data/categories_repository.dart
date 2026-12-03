import 'package:injectable/injectable.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/data_state.dart';
import '../../../core/network/safe_api_call.dart';
import 'models/category.dart';

@lazySingleton
class CategoriesRepository {
  final ApiClient _apiClient;

  CategoriesRepository(this._apiClient);

  Future<DataState<List<Category>>> getCategories() => safeApiCall(() => _apiClient.getCategories());

  Future<DataState<Category>> createCategory(CategoryInput input) =>
      safeApiCall(() => _apiClient.createCategory(input));

  Future<DataState<Category>> updateCategory(int id, CategoryInput input) =>
      safeApiCall(() => _apiClient.updateCategory(id, input));

  Future<DataState<void>> deleteCategory(int id) => safeApiCall(() => _apiClient.deleteCategory(id));
}
