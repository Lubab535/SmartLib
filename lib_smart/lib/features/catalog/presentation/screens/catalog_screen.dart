import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/features/catalog/presentation/widgets/catalog_results.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({this.categoryId, super.key});

  final int? categoryId;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  int? _selectedCategoryId;
  bool _isGrid = true;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.categoryId;
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryId != widget.categoryId) {
      _selectedCategoryId = widget.categoryId;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 320) {
      ref.read(catalogProvider(widget.categoryId).notifier).loadMore();
    }
  }

  void _scheduleSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _applyFilters);
  }

  void _applyFilters() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
    ref
        .read(catalogProvider(widget.categoryId).notifier)
        .setFilters(
          search: _searchController.text.trim(),
          categoryId: _selectedCategoryId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider(widget.categoryId));
    final categories = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Buku'),
        actions: [
          IconButton(
            tooltip: _isGrid ? 'Tampilkan daftar' : 'Tampilkan grid',
            onPressed: () => setState(() => _isGrid = !_isGrid),
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
          ),
          IconButton(
            tooltip: 'Kategori',
            onPressed: () => context.push('/categories'),
            icon: const Icon(Icons.category_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingMedium,
              AppTheme.spacingSmall,
              AppTheme.spacingMedium,
              0,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _scheduleSearch,
              decoration: InputDecoration(
                labelText: 'Cari judul atau penulis',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _searchController.clear();
                    _applyFilters();
                  },
                  icon: const Icon(Icons.clear),
                ),
              ),
            ),
          ),
          categories.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(categoriesProvider),
              child: const Text(
                'Kategori belum dapat dimuat. Ketuk untuk mencoba lagi.',
              ),
            ),
            data: (items) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMedium,
              ),
              child: DropdownButtonFormField<int?>(
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Semua kategori'),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Semua kategori'),
                  ),
                  ...items.map(
                    (category) => DropdownMenuItem<int?>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedCategoryId = value);
                  _applyFilters();
                },
              ),
            ),
          ),
          Expanded(
            child: catalog.when(
              loading: () => const LoadingView(message: 'Memuat buku...'),
              error: (error, stackTrace) => ErrorView(
                message: error is ApiException ? error.message : 'Katalog belum dapat dimuat. Periksa koneksi lalu coba lagi.',
                onRetry: _applyFilters,
              ),
              data: (state) {
                if (state.items.isEmpty) {
                  return const EmptyView(
                    message: 'Buku tidak ditemukan. Coba kata kunci atau kategori lain.',
                  );
                }
                return CatalogResults(
                  state: state,
                  controller: _scrollController,
                  isGrid: _isGrid,
                  onLoadMore: () => ref
                      .read(catalogProvider(widget.categoryId).notifier)
                      .loadMore(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
