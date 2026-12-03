import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/features/admin/loan_requests/data/repositories/admin_transaction_repository.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';

final adminTransactionRepositoryProvider =
    Provider<AdminTransactionRepository>(
      (ref) => AdminTransactionRepository(ref.watch(dioClientProvider)),
    );

final adminTransactionsProvider = AsyncNotifierProvider.family<
  AdminTransactionsNotifier,
  AdminTransactionsState,
  String?
>(AdminTransactionsNotifier.new);

class AdminTransactionsState {
  const AdminTransactionsState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<AdminTransactionModel> items;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => currentPage < lastPage;

  AdminTransactionsState copyWith({
    List<AdminTransactionModel>? items,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return AdminTransactionsState(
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

class AdminTransactionsNotifier extends AsyncNotifier<AdminTransactionsState> {
  AdminTransactionsNotifier(this.status);

  final String? status;

  @override
  Future<AdminTransactionsState> build() async {
    final page = await ref.watch(adminTransactionRepositoryProvider)
        .getTransactions(page: 1, status: status);
    return AdminTransactionsState(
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
      final page = await ref.read(adminTransactionRepositoryProvider)
          .getTransactions(
            page: current.currentPage + 1,
            status: status,
          );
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

  Future<void> approve(int id) async {
    await ref.read(adminTransactionRepositoryProvider).approve(id);
    _refreshAdminData();
  }

  Future<void> reject(int id) async {
    await ref.read(adminTransactionRepositoryProvider).reject(id);
    _refreshAdminData();
  }

  Future<AdminTransactionModel> recordReturn({
    required int transactionId,
    required Map<int, String> conditions,
  }) async {
    final transaction = await ref
        .read(adminTransactionRepositoryProvider)
        .recordReturn(transactionId: transactionId, conditions: conditions);
    _refreshAdminData();
    return transaction;
  }

  void _refreshAdminData() {
    ref.invalidate(adminTransactionsProvider);
    ref.invalidate(dashboardProvider);
  }
}
