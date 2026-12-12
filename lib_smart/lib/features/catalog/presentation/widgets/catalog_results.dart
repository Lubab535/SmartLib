import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/features/catalog/presentation/widgets/book_card.dart';

class CatalogResults extends StatelessWidget {
  const CatalogResults({
    required this.state,
    required this.controller,
    required this.isGrid,
    required this.onLoadMore,
    super.key,
  });

  final CatalogState state;
  final ScrollController controller;
  final bool isGrid;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final count = state.items.length + (state.hasMore ? 1 : 0);
    if (isGrid) {
      return LayoutBuilder(
        builder: (context, constraints) {
          const maxCrossAxisExtent = AppTheme.catalogBookMaxCrossAxisExtent;
          const spacing = AppTheme.spacingSmall;
          final textAreaHeight =
              AppTheme.catalogBookTextAreaHeight *
              MediaQuery.textScalerOf(context).scale(1);
          final crossAxisCount =
              (constraints.maxWidth / (maxCrossAxisExtent + spacing)).ceil();
          final itemWidth =
              (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
              crossAxisCount;
          final itemHeight = itemWidth * 4 / 3 + textAreaHeight;

          return GridView.builder(
            controller: controller,
            padding: const EdgeInsets.symmetric(vertical: spacing),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: maxCrossAxisExtent,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              mainAxisExtent: itemHeight,
            ),
            itemCount: count,
            itemBuilder: (context, index) => index >= state.items.length
                ? _loadMoreFooter()
                : _bookCard(context, state.items[index]),
          );
        },
      );
    }
    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMedium),
      itemCount: count,
      itemBuilder: (context, index) => index >= state.items.length
          ? _loadMoreFooter()
          : _bookCard(context, state.items[index]),
    );
  }

  Widget _bookCard(BuildContext context, ItemModel item) {
    return BookCard(
      item: item,
      isGrid: isGrid,
      onTap: () => context.push('/books/${item.id}'),
    );
  }

  Widget _loadMoreFooter() {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.spacingMedium),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreError != null) {
      return TextButton(
        onPressed: onLoadMore,
        child: const Text(
          'Gagal memuat halaman berikutnya. Ketuk untuk mencoba lagi.',
        ),
      );
    }
    return const SizedBox(height: AppTheme.spacingLarge);
  }
}
