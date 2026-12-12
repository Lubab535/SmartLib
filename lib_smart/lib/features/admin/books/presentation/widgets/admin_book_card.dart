import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';

class AdminBookCard extends StatelessWidget {
  const AdminBookCard({
    required this.book,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final AdminBookModel book;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppTheme.spacingSmall),
        leading: SizedBox(
          width: 56,
          height: 76,
          child: BookCoverImage(imageUrl: book.coverUrl),
        ),
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${book.author} • ${book.publisher}\nStok ${book.stock} • ${book.publishYear}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Wrap(
          children: [
            IconButton(
              tooltip: 'Edit buku',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Hapus buku',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
