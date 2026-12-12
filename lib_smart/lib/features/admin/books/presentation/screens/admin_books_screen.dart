import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/features/admin/books/presentation/widgets/admin_book_card.dart';
import 'package:lib_smart/features/admin/books/providers/admin_books_provider.dart';
import 'package:lib_smart/features/admin/shared/widgets/confirmation_dialog.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';

class AdminBooksScreen extends ConsumerWidget {
  const AdminBooksScreen({super.key});

  Future<void> _deleteBook(
    BuildContext context,
    WidgetRef ref,
    AdminBookModel book,
  ) async {
    final confirmed = await confirmAdminAction(
      context,
      title: 'Hapus buku?',
      message: 'Buku "${book.title}" akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref.read(adminBooksProvider.notifier).delete(book.id);
    } catch (error) {
      final message = error is ApiException
          ? error.message
          : 'Buku belum dapat dihapus.';
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(adminBooksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Buku')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/books/new'),
        icon: const Icon(Icons.add),
        label: const Text('Buku'),
      ),
      body: ResponsiveBody(
        child: AnimatedContent(
          stateKey: books.isLoading
              ? 'loading'
              : books.hasError
              ? 'error'
              : 'data',
          child: books.when(
            loading: () => const SkeletonList(),
            error: (error, stackTrace) => ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Daftar buku belum dapat dimuat.',
              onRetry: () => ref.invalidate(adminBooksProvider),
            ),
            data: (state) {
              if (state.items.isEmpty) {
                return const EmptyView(message: 'Belum ada buku di katalog.');
              }
              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(adminBooksProvider);
                  await ref.read(adminBooksProvider.future);
                },
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppTheme.spacingMedium,
                  ),
                  itemCount: state.items.length + (state.hasMore ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTheme.spacingSmall),
                  itemBuilder: (context, index) {
                    if (index >= state.items.length) {
                      return TextButton(
                        onPressed: state.isLoadingMore
                            ? null
                            : () => ref
                                  .read(adminBooksProvider.notifier)
                                  .loadMore(),
                        child: Text(
                          state.isLoadingMore
                              ? 'Memuat...'
                              : state.loadMoreError == null
                              ? 'Muat buku berikutnya'
                              : 'Gagal memuat. Ketuk untuk mencoba lagi.',
                        ),
                      );
                    }
                    final book = state.items[index];
                    return AdminBookCard(
                      book: book,
                      onEdit: () => context.push(
                        '/admin/books/${book.id}/edit',
                        extra: book,
                      ),
                      onDelete: () => _deleteBook(context, ref, book),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
