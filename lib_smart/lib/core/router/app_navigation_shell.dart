import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';

class AppNavigationShell extends ConsumerWidget {
  const AppNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _userBranches = [0, 1, 2, 3, 4];
  static const _adminBranches = [5, 6, 7, 8, 9];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(authProvider).asData?.value?.isAdmin == true;
    final unreadCount =
        ref.watch(dashboardProvider).asData?.value.unreadNotifications ?? 0;
    final branches = isAdmin ? _adminBranches : _userBranches;
    final selectedIndex = _destinationIndex(
      navigationShell.currentIndex,
      isAdmin: isAdmin,
    );
    final destinations = isAdmin
        ? _adminDestinations
        : _userDestinations(unreadCount);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        destinations: destinations,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            branches[index],
            initialLocation: branches[index] == navigationShell.currentIndex,
          );
        },
      ),
    );
  }

  int _destinationIndex(int branchIndex, {required bool isAdmin}) {
    if (!isAdmin) {
      if (branchIndex == 12) {
        return 1;
      }
      return branchIndex.clamp(0, 4);
    }

    final index = _adminBranches.indexOf(branchIndex);
    return index < 0 ? 4 : index;
  }

  List<NavigationDestination> get _adminDestinations => const [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Beranda',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Buku',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: 'Transaksi',
    ),
    NavigationDestination(
      icon: Icon(Icons.assignment_return_outlined),
      selectedIcon: Icon(Icons.assignment_return),
      label: 'Pengembalian',
    ),
    NavigationDestination(
      icon: Icon(Icons.grid_view_outlined),
      selectedIcon: Icon(Icons.grid_view),
      label: 'Lainnya',
    ),
  ];

  List<NavigationDestination> _userDestinations(int unreadCount) => [
    const NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Beranda',
    ),
    const NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Katalog',
    ),
    const NavigationDestination(
      icon: Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark),
      label: 'Pinjaman',
    ),
    NavigationDestination(
      icon: _notificationIcon(unreadCount, selected: false),
      selectedIcon: _notificationIcon(unreadCount, selected: true),
      label: 'Notifikasi',
    ),
    const NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];

  Widget _notificationIcon(int unreadCount, {required bool selected}) {
    final icon = Icon(
      selected ? Icons.notifications : Icons.notifications_outlined,
    );
    if (unreadCount == 0) {
      return icon;
    }

    return Badge(
      label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
      child: icon,
    );
  }
}
