import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/features/notifications/data/models/notification_model.dart';
import 'package:lib_smart/features/notifications/data/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(dioClientProvider)),
);

final notificationsProvider = AsyncNotifierProvider<
  NotificationsNotifier,
  List<NotificationModel>
>(NotificationsNotifier.new);

class NotificationsNotifier extends AsyncNotifier<List<NotificationModel>> {
  @override
  Future<List<NotificationModel>> build() async {
    final page = await ref.watch(notificationRepositoryProvider).getNotifications(
      page: 1,
    );
    return page.items;
  }

  Future<void> markRead(int id) async {
    final notifications = state.asData?.value;
    if (notifications == null) {
      return;
    }
    final target = notifications.where((notification) => notification.id == id);
    if (target.isEmpty || target.first.isRead) {
      return;
    }

    await ref.read(notificationRepositoryProvider).markRead(id);
    state = AsyncData(
      notifications
          .map((notification) => notification.id == id
              ? notification.markRead()
              : notification)
          .toList(),
    );
    ref.invalidate(dashboardProvider);
  }
}
