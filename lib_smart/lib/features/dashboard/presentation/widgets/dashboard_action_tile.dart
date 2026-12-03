import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardActionTile extends StatelessWidget {
  const DashboardActionTile({
    required this.title,
    required this.icon,
    required this.route,
    this.badgeCount,
    super.key,
  });

  final String title;
  final IconData icon;
  final String route;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: badgeCount == null
            ? const Icon(Icons.chevron_right)
            : Badge(
                isLabelVisible: badgeCount! > 0,
                label: Text(badgeCount! > 99 ? '99+' : '$badgeCount'),
                child: const Icon(Icons.chevron_right),
              ),
        onTap: () => context.push(route),
      ),
    );
  }
}
