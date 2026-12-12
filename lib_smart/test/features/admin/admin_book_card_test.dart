import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/features/admin/books/presentation/widgets/admin_book_card.dart';

void main() {
  testWidgets('book management actions are visible without opening a menu', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const book = AdminBookModel(
      id: 1,
      categoryId: 2,
      title: 'Bumi Manusia',
      author: 'Pramoedya Ananta Toer',
      publisher: 'Hasta Mitra',
      publishYear: 1980,
      isbn: '9789799731234',
      stock: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdminBookCard(book: book, onEdit: _noop, onDelete: _noop),
        ),
      ),
    );

    expect(find.byTooltip('Edit buku'), findsOneWidget);
    expect(find.byTooltip('Hapus buku'), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
