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
    if (isGrid) {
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
                  AspectRatio(
                    aspectRatio: 3 / 4,
                    child: BookCoverImage(
                      imageUrl: item.coverUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(
                    height: AppTheme.catalogBookTextAreaHeight,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingSmall),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          _BookInfo(item: item),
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
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(AppTheme.spacingSmall),
        leading: SizedBox(
          width: 64,
          height: 88,
          child: BookCoverImage(imageUrl: item.coverUrl),
        ),
        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppTheme.spacingSmall),
          child: _BookInfo(item: item),
        ),
      ),
    );
  }
}

class _BookInfo extends StatelessWidget {
  const _BookInfo({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Penulis: ${item.author}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        Text(
          'Penerbit: ${item.publisher}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        Text('Stok: ${item.stock}', style: style),
      ],
    );
  }
}
