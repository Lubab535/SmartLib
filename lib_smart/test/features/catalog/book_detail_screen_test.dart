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
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

    expect(find.byType(CustomScrollView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Buku ini belum tersedia untuk dipinjam.'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Buku ini belum tersedia untuk dipinjam.'),
      findsOneWidget,
    );
    expect(find.text('Stok sedang habis'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'book detail shows bibliographic chips and sticky borrow action',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            itemProvider(2).overrideWith(
              (ref) async => const ItemModel(
                id: 2,
                categoryId: 4,
                title: 'Laut Bercerita',
                author: 'Leila S. Chudori',
                publisher: 'KPG',
                stock: 2,
                publishYear: 2017,
                isbn: '9786024246945',
              ),
            ),
          ],
          child: const MaterialApp(home: BookDetailScreen(itemId: 2)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Laut Bercerita'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Laut Bercerita'), findsOneWidget);
      expect(find.text('Karya Leila S. Chudori'), findsOneWidget);
      expect(find.text('KPG'), findsOneWidget);
      expect(find.text('Terbit 2017'), findsOneWidget);
      expect(find.text('ISBN 9786024246945'), findsOneWidget);
      expect(find.text('Tersedia 2 eksemplar'), findsOneWidget);
      expect(find.text('Ajukan peminjaman'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
