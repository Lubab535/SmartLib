import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/loans/data/repositories/loan_repository.dart';

final loanRepositoryProvider = Provider<LoanRepository>(
  (ref) => LoanRepository(ref.watch(dioClientProvider)),
);

final loanDetailProvider = FutureProvider.family<LoanModel, int>(
  (ref, id) => ref.watch(loanRepositoryProvider).getLoan(id),
);

final loansProvider =
    AsyncNotifierProvider<LoansNotifier, LoansState>(LoansNotifier.new);

final loanRequestProvider =
    AsyncNotifierProvider<LoanRequestNotifier, bool>(LoanRequestNotifier.new);

class LoansState {
  const LoansState({
    this.loans = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<LoanModel> loans;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => currentPage < lastPage;

  LoansState copyWith({
    List<LoanModel>? loans,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return LoansState(
      loans: loans ?? this.loans,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : loadMoreError ?? this.loadMoreError,
    );
  }
}

class LoansNotifier extends AsyncNotifier<LoansState> {
  String? _status;
  int _requestGeneration = 0;

  String? get status => _status;

  @override
  Future<LoansState> build() => _loadFirstPage();

  Future<void> setStatus(String? status) async {
    _status = status;
    final requestGeneration = ++_requestGeneration;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_loadFirstPage);
    if (requestGeneration == _requestGeneration) {
      state = result;
    }
  }

  Future<void> refresh() async {
    final requestGeneration = ++_requestGeneration;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_loadFirstPage);
    if (requestGeneration == _requestGeneration) {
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
    final requestGeneration = _requestGeneration;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await ref.read(loanRepositoryProvider).getLoans(
        page: current.currentPage + 1,
        status: _status,
      );
      if (requestGeneration != _requestGeneration) {
        return;
      }
      state = AsyncData(
        current.copyWith(
          loans: [...current.loans, ...page.items],
          currentPage: page.currentPage,
          lastPage: page.lastPage,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } catch (error) {
      if (requestGeneration != _requestGeneration) {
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

  Future<LoansState> _loadFirstPage() async {
    final page = await ref.read(loanRepositoryProvider).getLoans(
      page: 1,
      status: _status,
    );
    return LoansState(
      loans: page.items,
      currentPage: page.currentPage,
      lastPage: page.lastPage,
    );
  }
}

class LoanRequestNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async => false;

  Future<void> submit({
    required int itemId,
    required int quantity,
    required DateTime dueDate,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(loanRepositoryProvider).requestLoan(
        itemId: itemId,
        quantity: quantity,
        dueDate: dueDate,
      );
      return true;
    });
  }
}
