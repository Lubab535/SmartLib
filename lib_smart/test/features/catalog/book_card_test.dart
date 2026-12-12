import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/catalog/data/models/category_model.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/catalog/presentation/widgets/book_card.dart';

void main() {
  testWidgets('grid card shows title, author, and availability', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    expect(find.text('Leila S. Chudori'), findsOneWidget);
    expect(find.text('Tersedia 3'), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);
  });

  testWidgets('list card shows category and uses an unavailable badge', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const book = ItemModel(
      id: 2,
      categoryId: 3,
      title: 'Bumi Manusia',
      author: 'Pramoedya Ananta Toer',
      publisher: 'Hasta Mitra',
      stock: 0,
      category: CategoryModel(id: 3, name: 'Sastra'),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BookCard(item: book, isGrid: false, onTap: _noop),
        ),
      ),
    );

    expect(find.text('Bumi Manusia'), findsOneWidget);
    expect(find.text('Pramoedya Ananta Toer'), findsOneWidget);
    expect(find.text('Sastra'), findsOneWidget);
    expect(find.text('Habis'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
