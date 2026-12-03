import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/catalog/presentation/screens/book_detail_screen.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';

void main() {
  testWidgets('borrowing action is disabled when the book is out of stock', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemProvider(1).overrideWith(
            (ref) async => const ItemModel(
              id: 1,
              categoryId: 2,
              title: 'Buku Habis',
              author: 'Penulis',
              publisher: 'Penerbit',
              stock: 0,
            ),
          ),
        ],
        child: const MaterialApp(home: BookDetailScreen(itemId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stok sedang habis'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
