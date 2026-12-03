import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/data_state.dart';
import '../../data/categories_repository.dart';
import '../../data/models/category.dart';

part 'categories_provider.g.dart';

/// Kullanıcının kategorileri (alfabetik). Görev listesi, görev formu ve kategori ekranı kullanır.
@riverpod
class CategoriesNotifier extends _$CategoriesNotifier {
  CategoriesRepository get _repository => getIt<CategoriesRepository>();

  @override
  DataState<List<Category>> build() {
    Future.microtask(fetchCategories);
    return const DataLoading();
  }

  List<Category>? get _current => switch (state) {
        DataSuccess(:final data) => data,
        _ => null,
      };

  void _set(List<Category> categories) => state = DataSuccess(
        [...categories]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      );

  Future<DataState<List<Category>>> fetchCategories({bool silent = false}) async {
    if (!silent) state = const DataLoading();

    final result = await _repository.getCategories();
    if (!ref.mounted) return result;

    if (result is DataSuccess<List<Category>>) {
      _set(result.data);
    } else if (!silent || _current == null) {
      state = result;
    }
    return result;
  }

  Future<DataState<Category>> addCategory(CategoryInput input) async {
    final result = await _repository.createCategory(input);
    if (!ref.mounted) return result;

    final current = _current;
    if (result is DataSuccess<Category> && current != null) _set([...current, result.data]);
    return result;
  }

  Future<DataState<Category>> updateCategory(Category category, CategoryInput input) async {
    final result = await _repository.updateCategory(category.id, input);
    if (!ref.mounted) return result;

    final current = _current;
    if (result is DataSuccess<Category> && current != null) {
      _set([for (final c in current) c.id == category.id ? result.data : c]);
    }
    return result;
  }

  /// Silinince görevleri kategorisiz kalır; görev listesini yenilemek çağıranın işi.
  Future<DataState<void>> deleteCategory(Category category) async {
    final result = await _repository.deleteCategory(category.id);
    if (!ref.mounted) return result;

    final current = _current;
    if (result is DataSuccess && current != null) {
      _set(current.where((c) => c.id != category.id).toList());
    }
    return result;
  }
}
