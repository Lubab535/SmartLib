import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/catalog/presentation/widgets/book_card.dart';

void main() {
  testWidgets('grid card shows book title, author, publisher, and stock', (
    tester,
  ) async {
    const book = ItemModel(
      id: 1,
      categoryId: 2,
      title: 'Laut Bercerita',
      author: 'Leila S. Chudori',
      publisher: 'KPG',
      stock: 3,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BookCard(item: book, isGrid: true, onTap: _noop),
        ),
      ),
    );

    expect(find.text('Laut Bercerita'), findsOneWidget);
    expect(find.text('Penulis: Leila S. Chudori'), findsOneWidget);
    expect(find.text('Penerbit: KPG'), findsOneWidget);
    expect(find.text('Stok: 3'), findsOneWidget);
  });
}

void _noop() {}
