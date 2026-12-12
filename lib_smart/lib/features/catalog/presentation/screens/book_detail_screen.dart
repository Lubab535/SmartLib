import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';

class BookDetailScreen extends ConsumerWidget {
  const BookDetailScreen({
    required this.itemId,
    this.isAdmin = false,
    super.key,
  });

  final int itemId;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemProvider(itemId));
    final book = item.asData?.value;

    return Scaffold(
      bottomNavigationBar: isAdmin || book == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingMedium,
                  vertical: AppTheme.spacingSmall,
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth:
                          ResponsiveBody.maxWidth - AppTheme.spacingMedium * 2,
                    ),
                    child: AppButton(
                      label: book.stock == 0
                          ? 'Stok sedang habis'
                          : 'Ajukan peminjaman',
                      onPressed: book.stock == 0
                          ? null
                          : () => context.push('/loans/request/${book.id}'),
                    ),
                  ),
                ),
              ),
            ),
      body: AnimatedContent(
        stateKey: item.isLoading
            ? 'loading'
            : item.hasError
            ? 'error'
            : 'data',
        child: item.when(
          loading: () => const LoadingView(message: 'Memuat detail buku...'),
          error: (error, stackTrace) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'Detail buku belum dapat dimuat.',
            onRetry: () => ref.invalidate(itemProvider(itemId)),
          ),
          data: (book) => _BookDetailContent(book: book),
        ),
      ),
    );
  }
}

class _BookDetailContent extends StatelessWidget {
  const _BookDetailContent({required this.book});

  final ItemModel book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: AppTheme.bookDetailCoverHeight,
          title: const Text('Detail Buku'),
          flexibleSpace: FlexibleSpaceBar(
            background: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.bookDetailCoverMaxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingMedium,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppTheme.radiusBookCover,
                    ),
                    child: ColoredBox(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      child: Hero(
                        tag: 'book-cover-${book.id}',
                        child: BookCoverImage(
                          imageUrl: book.coverUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: ResponsiveBody(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppTheme.spacingLarge,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppTheme.spacingSmall),
                  Text(
                    'Karya ${book.author}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLarge),
                  Wrap(
                    spacing: AppTheme.spacingSmall,
                    runSpacing: AppTheme.spacingSmall,
                    children: [
                      _BookInfoChip(
                        icon: Icons.category_outlined,
                        label: book.category?.name ?? 'Kategori tidak tersedia',
                      ),
                      _BookInfoChip(
                        icon: Icons.business_outlined,
                        label: book.publisher,
                      ),
                      _BookInfoChip(
                        icon: Icons.calendar_today_outlined,
                        label: 'Terbit ${book.publishYear ?? '-'}',
                      ),
                      _BookInfoChip(
                        icon: Icons.qr_code_2,
                        label: 'ISBN ${book.isbn ?? '-'}',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingLarge),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingMedium),
                      child: Row(
                        children: [
                          Icon(
                            book.stock > 0
                                ? Icons.library_books_outlined
                                : Icons.info_outline,
                            color: book.stock > 0
                                ? colorScheme.primary
                                : colorScheme.error,
                          ),
                          const SizedBox(width: AppTheme.spacingSmall),
                          Expanded(
                            child: Text(
                              book.stock > 0
                                  ? 'Tersedia ${book.stock} eksemplar'
                                  : 'Buku ini belum tersedia untuk dipinjam.',
                              style: theme.textTheme.bodyLarge,
                            ),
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
      ],
    );
  }
}

class _BookInfoChip extends StatelessWidget {
  const _BookInfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: AppTheme.spacingMedium),
      label: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppTheme.bookDetailInfoChipMaxWidth,
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
