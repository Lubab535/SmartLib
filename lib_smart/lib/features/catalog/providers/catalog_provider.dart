import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/catalog/data/models/category_model.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/catalog/data/repositories/catalog_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(dioClientProvider)),
);

final categoriesProvider = FutureProvider<List<CategoryModel>>(
  (ref) => ref.watch(catalogRepositoryProvider).getCategories(),
);

final itemProvider = FutureProvider.family<ItemModel, int>(
  (ref, id) => ref.watch(catalogRepositoryProvider).getItem(id),
);

final catalogProvider =
    AsyncNotifierProvider.family<CatalogNotifier, CatalogState, int?>(
      CatalogNotifier.new,
    );

class CatalogState {
  const CatalogState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<ItemModel> items;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => currentPage < lastPage;

  CatalogState copyWith({
    List<ItemModel>? items,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return CatalogState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : loadMoreError ?? this.loadMoreError,
    );
  }
}

class CatalogNotifier extends AsyncNotifier<CatalogState> {
  CatalogNotifier(this._initialCategoryId);

  final int? _initialCategoryId;
  String _search = '';
  int? _categoryId;
  int _filterGeneration = 0;

  @override
  Future<CatalogState> build() async {
    _categoryId = _initialCategoryId;
    return _loadFirstPage();
  }

  Future<void> setFilters({required String search, int? categoryId}) async {
    _search = search;
    _categoryId = categoryId;
    final requestGeneration = ++_filterGeneration;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_loadFirstPage);
    if (requestGeneration == _filterGeneration) {
      state = result;
    }
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    final requestGeneration = _filterGeneration;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await ref.read(catalogRepositoryProvider).getItems(
        page: current.currentPage + 1,
        search: _search,
        categoryId: _categoryId,
      );
      if (requestGeneration != _filterGeneration) {
        return;
      }
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.items],
          currentPage: page.currentPage,
          lastPage: page.lastPage,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } catch (error) {
      if (requestGeneration != _filterGeneration) {
        return;
      }
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: error.toString(),
        ),
      );
    }
  }

  Future<CatalogState> _loadFirstPage() async {
    final page = await ref.read(catalogRepositoryProvider).getItems(
      page: 1,
      search: _search,
      categoryId: _categoryId,
    );
    return CatalogState(
      items: page.items,
      currentPage: page.currentPage,
      lastPage: page.lastPage,
    );
  }
}
