import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/features/admin/books/data/repositories/admin_book_repository.dart';

final adminBookRepositoryProvider = Provider<AdminBookRepository>(
  (ref) => AdminBookRepository(ref.watch(dioClientProvider)),
);

final adminBooksProvider =
    AsyncNotifierProvider<AdminBooksNotifier, AdminBooksState>(
      AdminBooksNotifier.new,
    );

class AdminBooksState {
  const AdminBooksState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<AdminBookModel> items;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => currentPage < lastPage;

  AdminBooksState copyWith({
    List<AdminBookModel>? items,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return AdminBooksState(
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

class AdminBooksNotifier extends AsyncNotifier<AdminBooksState> {
  @override
  Future<AdminBooksState> build() async {
    final page = await ref.watch(adminBookRepositoryProvider).getBooks(page: 1);
    return AdminBooksState(
      items: page.items,
      currentPage: page.currentPage,
      lastPage: page.lastPage,
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await ref
          .read(adminBookRepositoryProvider)
          .getBooks(page: current.currentPage + 1);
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
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: error.toString(),
        ),
      );
    }
  }

  Future<void> create({
    required Map<String, dynamic> fields,
    String? coverPath,
  }) async {
    await ref.read(adminBookRepositoryProvider).create(
      fields: fields,
      coverPath: coverPath,
    );
    ref.invalidateSelf();
  }

  Future<void> updateBook({
    required int id,
    required Map<String, dynamic> fields,
    String? coverPath,
  }) async {
    await ref.read(adminBookRepositoryProvider).update(
      id: id,
      fields: fields,
      coverPath: coverPath,
    );
    ref.invalidateSelf();
  }

  Future<void> delete(int id) async {
    await ref.read(adminBookRepositoryProvider).delete(id);
    ref.invalidateSelf();
  }
}
