import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/admin/categories/data/repositories/admin_category_repository.dart';
import 'package:lib_smart/features/admin/shared/data/models/admin_category_model.dart';

final adminCategoryRepositoryProvider = Provider<AdminCategoryRepository>(
  (ref) => AdminCategoryRepository(ref.watch(dioClientProvider)),
);

final adminCategoriesProvider =
    AsyncNotifierProvider<AdminCategoriesNotifier, List<AdminCategoryModel>>(
      AdminCategoriesNotifier.new,
    );

class AdminCategoriesNotifier extends AsyncNotifier<List<AdminCategoryModel>> {
  @override
  Future<List<AdminCategoryModel>> build() {
    return ref.watch(adminCategoryRepositoryProvider).getCategories();
  }

  Future<void> save({
    int? id,
    required String name,
    required String description,
  }) async {
    await ref.read(adminCategoryRepositoryProvider).save(
      id: id,
      name: name,
      description: description,
    );
    ref.invalidateSelf();
  }

  Future<void> delete(int id) async {
    await ref.read(adminCategoryRepositoryProvider).delete(id);
    ref.invalidateSelf();
  }
}
