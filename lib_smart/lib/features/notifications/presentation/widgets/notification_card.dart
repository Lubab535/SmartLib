import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/notifications/data/models/notification_model.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.notification,
    required this.onTap,
    super.key,
  });

  final NotificationModel notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final presentation = _presentation(scheme);
    final createdAt = notification.createdAt;

    return Card(
      color: notification.isRead ? null : scheme.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: presentation.backgroundColor,
                foregroundColor: presentation.foregroundColor,
                child: Icon(presentation.icon),
              ),
              const SizedBox(width: AppTheme.spacingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppTheme.spacingXSmall),
                    Text(
                      notification.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (createdAt != null) ...[
                      const SizedBox(height: AppTheme.spacingSmall),
                      Text(
                        _relativeTime(createdAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!notification.isRead) ...[
                const SizedBox(width: AppTheme.spacingSmall),
                Semantics(
                  container: true,
                  label: 'Belum dibaca',
                  key: const ValueKey('notification-unread-indicator'),
                  child: Container(
                    width: AppTheme.spacingSmall,
                    height: AppTheme.spacingSmall,
                    margin: const EdgeInsets.only(top: AppTheme.spacingXSmall),
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _NotificationPresentation _presentation(ColorScheme scheme) {
    final message = '${notification.title} ${notification.message}'
        .toLowerCase();
    final isRejection =
        message.contains('tolak') || message.contains('penolakan');
    if (notification.type == 'rejected' ||
        (notification.type == 'approval' && isRejection)) {
      return _NotificationPresentation(
        icon: Icons.cancel_outlined,
        backgroundColor: scheme.errorContainer,
        foregroundColor: scheme.onErrorContainer,
      );
    }
    if (notification.type == 'late' || notification.type == 'fine') {
      return _NotificationPresentation(
        icon: Icons.warning_amber_outlined,
        backgroundColor: scheme.errorContainer,
        foregroundColor: scheme.onErrorContainer,
      );
    }

    return switch (notification.type) {
      'approval' => _NotificationPresentation(
        icon: Icons.check_circle_outline,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      'reminder' => _NotificationPresentation(
        icon: Icons.event_note_outlined,
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
      ),
      _ => _NotificationPresentation(
        icon: Icons.info_outline,
        backgroundColor: scheme.tertiaryContainer,
        foregroundColor: scheme.onTertiaryContainer,
      ),
    };
  }

  String _relativeTime(DateTime createdAt) {
    final elapsed = DateTime.now().difference(createdAt);
    if (elapsed.isNegative || elapsed.inMinutes == 0) {
      return 'Baru saja';
    }
    if (elapsed.inHours == 0) {
      return '${elapsed.inMinutes} menit lalu';
    }
    if (elapsed.inDays == 0) {
      return '${elapsed.inHours} jam lalu';
    }
    if (elapsed.inDays < 7) {
      return '${elapsed.inDays} hari lalu';
    }
    return formatDate(createdAt);
  }
}

class _NotificationPresentation {
  const _NotificationPresentation({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
}
