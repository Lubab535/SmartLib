import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    required this.item,
    required this.onTap,
    this.isGrid = false,
    super.key,
  });

  final ItemModel item;
  final VoidCallback onTap;
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isGrid) {
      final textAreaHeight =
          AppTheme.catalogBookTextAreaHeight *
          MediaQuery.textScalerOf(context).scale(1);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTheme.catalogBookMaxCrossAxisExtent,
          ),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppTheme.radiusBookCover,
                    ),
                    child: AspectRatio(
                      aspectRatio: AppTheme.catalogBookCoverAspectRatio,
                      child: Hero(
                        tag: 'book-cover-${item.id}',
                        child: BookCoverImage(
                          imageUrl: item.coverUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: textAreaHeight,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingSmall),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppTheme.spacingXSmall),
                          Text(
                            item.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _BookStockBadge(stock: item.stock),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingSmall),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusBookCover),
                child: SizedBox(
                  width: AppTheme.catalogListCoverWidth,
                  height: AppTheme.catalogListCoverHeight,
                  child: Hero(
                    tag: 'book-cover-${item.id}',
                    child: BookCoverImage(
                      imageUrl: item.coverUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppTheme.spacingXSmall),
                    Text(
                      item.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingSmall),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          item.category?.name ?? 'Kategori tidak tersedia',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingXSmall),
                    _BookStockBadge(stock: item.stock),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookStockBadge extends StatelessWidget {
  const _BookStockBadge({required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAvailable = stock > 0;
    final badgeColor = isAvailable
        ? colorScheme.primaryContainer
        : colorScheme.errorContainer;

    return Container(
      constraints: const BoxConstraints(
        minHeight: AppTheme.catalogStockBadgeMinHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSmall,
        vertical: AppTheme.spacingXSmall,
      ),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Text(
        isAvailable ? 'Tersedia $stock' : 'Habis',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isAvailable
              ? colorScheme.onPrimaryContainer
              : colorScheme.onErrorContainer,
        ),
      ),
    );
  }
}
