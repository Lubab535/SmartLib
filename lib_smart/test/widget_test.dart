import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/app.dart';
import 'package:lib_smart/core/storage/token_storage.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/features/auth/data/models/user_model.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';
import 'package:lib_smart/shared/widgets/stat_card.dart';

class _MemoryTokenStorage extends TokenStorage {
  @override
  Future<String?> readToken() async => null;
}

class _AdminAuthNotifier extends AuthNotifier {
  @override
  Future<UserModel?> build() async => const UserModel(
    id: 1,
    name: 'Admin',
    email: 'admin@libsmart.test',
    role: 'admin',
  );
}

class _UserAuthNotifier extends AuthNotifier {
  @override
  Future<UserModel?> build() async => const UserModel(
    id: 2,
    name: 'Anggota',
    email: 'user@libsmart.test',
    role: 'user',
  );
}

class _EmptyLoansNotifier extends LoansNotifier {
  @override
  Future<LoansState> build() async => const LoansState();
}

class _LoansWithDueNotifier extends LoansNotifier {
  @override
  Future<LoansState> build() async => LoansState(
    loans: [
      LoanModel(
        id: 8,
        status: 'late',
        fineAmount: 0,
        isOverdue: true,
        lateDays: 3,
        estimatedFine: 3000,
        dueDate: DateTime(2026, 12, 8),
        details: [
          LoanDetailModel(
            itemId: 2,
            quantity: 1,
            book: LoanBookModel(title: 'Buku Jatuh Tempo'),
          ),
        ],
      ),
    ],
  );
}

void main() {
  const dashboardSummary = DashboardModel(
    activeLoans: 1,
    pendingLoans: 0,
    unreadNotifications: 0,
    totalBooks: 0,
    totalCategories: 0,
    pendingRequests: 0,
    borrowedBooks: 0,
    lateTransactions: 0,
  );

  testWidgets('unauthenticated app opens the login screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(_MemoryTokenStorage()),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke LibSmart'), findsOneWidget);
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
  });

  testWidgets('admin is redirected to the admin dashboard', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_AdminAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Admin'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(5),
    );
  });

  testWidgets('user is redirected to the member dashboard', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UserAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
          loansProvider.overrideWith(_EmptyLoansNotifier.new),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Anggota'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(5),
    );
  });

  testWidgets('member can open profile from bottom navigation', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UserAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
          loansProvider.overrideWith(_EmptyLoansNotifier.new),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Profil'), findsNWidgets(2));
    expect(find.text('Anggota'), findsNWidgets(3));
    expect(find.text('user@libsmart.test'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('member dashboard shows active loans from existing provider', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UserAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
          loansProvider.overrideWith(_LoansWithDueNotifier.new),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Jatuh tempo segera'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Jatuh tempo segera'), findsOneWidget);
    expect(find.text('Buku Jatuh Tempo'), findsOneWidget);
    expect(find.textContaining('Terlambat 3 hari'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [360.0, 600.0, 1024.0, 1200.0, 1920.0]) {
    testWidgets(
      'dashboard stat cards keep a fixed height at ${width.toInt()}dp',
      (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(width, 900);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authProvider.overrideWith(_UserAuthNotifier.new),
              dashboardProvider.overrideWith((ref) async => dashboardSummary),
              loansProvider.overrideWith(_EmptyLoansNotifier.new),
            ],
            child: const App(),
          ),
        );
        await tester.pumpAndSettle();

        final statCards = find.byType(StatCard);
        expect(statCards, findsNWidgets(3));
        for (var index = 0; index < 3; index++) {
          expect(
            tester.getSize(statCards.at(index)).height,
            inInclusiveRange(112.0, 128.0),
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('dashboard stat card fits enlarged system text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 320,
                  height: 128,
                  child: StatCard(
                    label: 'Notifikasi belum dibaca',
                    value: '999',
                    icon: Icons.notifications_outlined,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(StatCard)).height, 128);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark dashboard fits a narrow screen without overflow', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UserAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
          loansProvider.overrideWith(_EmptyLoansNotifier.new),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );
    expect(find.text('Halo, Anggota'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin more tab provides profile and category routes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_AdminAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.grid_view_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Lainnya'), findsNWidgets(2));
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Pengajuan peminjaman'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
