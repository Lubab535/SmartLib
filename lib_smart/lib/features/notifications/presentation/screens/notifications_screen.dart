import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/features/notifications/providers/notifications_provider.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final unreadCount =
        ref.watch(dashboardProvider).asData?.value.unreadNotifications ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Notifikasi'),
            const SizedBox(width: AppTheme.spacingSmall),
            Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ],
        ),
      ),
      body: ResponsiveBody(
        child: notifications.when(
          loading: () => const SkeletonList(),
          error: (error, stackTrace) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'Notifikasi belum dapat dimuat. Coba kembali.',
            onRetry: () => ref.invalidate(notificationsProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyView(message: 'Belum ada notifikasi.');
            }
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(notificationsProvider);
                await ref.read(notificationsProvider.future);
              },
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  vertical: AppTheme.spacingMedium,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppTheme.spacingSmall),
                itemBuilder: (context, index) {
                  final notification = items[index];
                  return Card(
                    color: notification.isRead
                        ? null
                        : Theme.of(context).colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: Icon(
                        notification.isRead
                            ? Icons.notifications_none
                            : Icons.notifications_active_outlined,
                      ),
                      title: Text(notification.title),
                      subtitle: Text(notification.message),
                      trailing: notification.isRead
                          ? null
                          : const Icon(Icons.circle, size: 10),
                      onTap: () async {
                        try {
                          await ref
                              .read(notificationsProvider.notifier)
                              .markRead(notification.id);
                          final transactionId = notification.transactionId;
                          if (transactionId != null && context.mounted) {
                            context.push('/loans/$transactionId');
                          }
                        } catch (error) {
                          if (!context.mounted) {
                            return;
                          }
                          final message = error is ApiException
                              ? error.message
                              : 'Notifikasi belum dapat ditandai dibaca.';
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        }
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
