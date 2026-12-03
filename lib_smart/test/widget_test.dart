import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/app.dart';
import 'package:lib_smart/core/storage/token_storage.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/features/auth/data/models/user_model.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';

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

    expect(find.text('Dashboard Admin'), findsOneWidget);
  });

  testWidgets('user is redirected to the member dashboard', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UserAuthNotifier.new),
          dashboardProvider.overrideWith((ref) async => dashboardSummary),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Anggota'), findsOneWidget);
  });
}
