import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/features/catalog/presentation/widgets/catalog_results.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';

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
    setState(() {});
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
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spacingSmall),
              child: SearchBar(
                controller: _searchController,
                onChanged: _scheduleSearch,
                hintText: 'Cari judul atau penulis',
                leading: const Icon(Icons.search),
                trailing: _searchController.text.isEmpty
                    ? null
                    : [
                        IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            _applyFilters();
                          },
                          icon: const Icon(Icons.clear),
                        ),
                      ],
              ),
            ),
            categories.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppTheme.spacingSmall),
                child: LinearProgressIndicator(),
              ),
              error: (_, _) => Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => ref.invalidate(categoriesProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Kategori gagal dimuat. Coba lagi'),
                ),
              ),
              data: (items) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  vertical: AppTheme.spacingSmall,
                ),
                child: Row(
                  children: [
                    _CategoryFilterChip(
                      label: 'Semua',
                      selected: _selectedCategoryId == null,
                      onSelected: () => _selectCategory(null),
                    ),
                    ...items.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(
                          left: AppTheme.spacingSmall,
                        ),
                        child: _CategoryFilterChip(
                          label: category.name,
                          selected: _selectedCategoryId == category.id,
                          onSelected: () => _selectCategory(category.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: AnimatedContent(
                stateKey: catalog.isLoading
                    ? 'loading'
                    : catalog.hasError
                    ? 'error'
                    : 'data',
                child: catalog.when(
                  loading: () => const SkeletonList(),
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
            ),
          ],
        ),
      ),
    );
  }

  void _selectCategory(int? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    _applyFilters();
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
