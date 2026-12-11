import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/features/admin/books/presentation/screens/admin_book_form_screen.dart';
import 'package:lib_smart/features/admin/books/presentation/screens/admin_books_screen.dart';
import 'package:lib_smart/features/admin/categories/presentation/screens/admin_categories_screen.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/screens/admin_loan_requests_screen.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/screens/admin_transactions_screen.dart';
import 'package:lib_smart/features/admin/more/presentation/screens/admin_more_screen.dart';
import 'package:lib_smart/features/admin/returns/presentation/screens/admin_returns_screen.dart';
import 'package:lib_smart/features/auth/presentation/screens/login_screen.dart';
import 'package:lib_smart/features/auth/presentation/screens/profile_screen.dart';
import 'package:lib_smart/features/auth/presentation/screens/register_screen.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/features/catalog/presentation/screens/book_detail_screen.dart';
import 'package:lib_smart/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:lib_smart/features/catalog/presentation/screens/categories_screen.dart';
import 'package:lib_smart/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:lib_smart/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:lib_smart/features/loans/presentation/screens/loan_history_screen.dart';
import 'package:lib_smart/features/loans/presentation/screens/loan_request_screen.dart';
import 'package:lib_smart/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';
import 'package:lib_smart/core/router/app_navigation_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final location = state.matchedLocation;
      final isAuthPage = location == '/login' || location == '/register';
      final user = authState.asData?.value;

      if (authState.isLoading) {
        if (location == '/splash' || isAuthPage) {
          return null;
        }
        return '/splash';
      }

      if (user == null) {
        if (location == '/splash') {
          return '/login';
        }
        return isAuthPage ? null : '/login';
      }

      if (location == '/splash' || isAuthPage) {
        return user.isAdmin ? '/admin/dashboard' : '/dashboard';
      }
      if (user.isAdmin && location == '/dashboard') {
        return '/admin/dashboard';
      }
      if (user.isAdmin && location.startsWith('/loans/request/')) {
        return '/admin/dashboard';
      }
      if (!user.isAdmin && location.startsWith('/admin')) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                builder: (context, state) => CatalogScreen(
                  categoryId: int.tryParse(
                    state.uri.queryParameters['category_id'] ?? '',
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/loans',
                builder: (context, state) => const LoanHistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/books',
                builder: (context, state) => const AdminBooksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/transactions',
                builder: (context, state) => const AdminTransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/returns',
                builder: (context, state) => const AdminReturnsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/more',
                builder: (context, state) => const AdminMoreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/categories',
                builder: (context, state) => const AdminCategoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/loan-requests',
                builder: (context, state) => const AdminLoanRequestsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/categories',
                builder: (context, state) => const CategoriesScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin/books/new',
        builder: (context, state) => const AdminBookFormScreen(),
      ),
      GoRoute(
        path: '/admin/books/:itemId/edit',
        builder: (context, state) =>
            AdminBookFormScreen(book: state.extra as AdminBookModel?),
      ),
      GoRoute(
        path: '/books/:itemId',
        builder: (context, state) => BookDetailScreen(
          itemId: int.parse(state.pathParameters['itemId']!),
          isAdmin: ref.read(authProvider).asData?.value?.isAdmin == true,
        ),
      ),
      GoRoute(
        path: '/loans/request/:itemId',
        builder: (context, state) => LoanRequestScreen(
          itemId: int.parse(state.pathParameters['itemId']!),
        ),
      ),
      GoRoute(
        path: '/loans/:loanId',
        builder: (context, state) => LoanDetailScreen(
          loanId: int.parse(state.pathParameters['loanId']!),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: ErrorView(
        message: state.error?.toString() ?? 'Halaman tidak ditemukan.',
      ),
    ),
  );

  ref.listen(authProvider, (_, _) {
    router.refresh();
  });
  ref.onDispose(router.dispose);
  return router;
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(AppTheme.spacingLarge),
          child: LoadingView(),
        ),
      ),
    );
  }
}
