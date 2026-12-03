import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class BookDetailScreen extends ConsumerWidget {
  const BookDetailScreen({required this.itemId, this.isAdmin = false, super.key});

  final int itemId;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemProvider(itemId));
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Buku')),
      body: item.when(
        loading: () => const LoadingView(message: 'Memuat detail buku...'),
        error: (error, stackTrace) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'Detail buku belum dapat dimuat.',
          onRetry: () => ref.invalidate(itemProvider(itemId)),
        ),
        data: (book) => ListView(
          padding: const EdgeInsets.all(AppTheme.spacingLarge),
          children: [
            SizedBox(
              height: 300,
              child: BookCoverImage(imageUrl: book.coverUrl, fit: BoxFit.contain),
            ),
            const SizedBox(height: AppTheme.spacingLarge),
            Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppTheme.spacingSmall),
            Text('Penulis: ${book.author}'),
            Text('Penerbit: ${book.publisher}'),
            Text('Tahun terbit: ${book.publishYear ?? '-'}'),
            Text('ISBN: ${book.isbn ?? '-'}'),
            Text('Kategori: ${book.category?.name ?? '-'}'),
            Text('Stok tersedia: ${book.stock}'),
            const SizedBox(height: AppTheme.spacingLarge),
            if (!isAdmin) ...[
              AppButton(
                label: book.stock == 0
                    ? 'Stok sedang habis'
                    : 'Ajukan Peminjaman',
                onPressed: book.stock == 0
                    ? null
                    : () => context.push('/loans/request/${book.id}'),
              ),
              if (book.stock == 0)
                const EmptyView(
                  message: 'Buku ini belum tersedia untuk dipinjam.',
                ),
            ],
          ],
        ),
      ),
    );
  }
}
