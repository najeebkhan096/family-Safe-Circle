import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String? _watchingUserId;

  void _ensureWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    if (_watchingUserId == auth.user.id) return;
    _watchingUserId = auth.user.id;
    context.read<NotificationsBloc>().add(
          NotificationsWatchStarted(auth.user.id),
        );
  }

  (IconData, String) _iconFor(AppNotificationEntity n) => switch (n.type) {
        'battery' => (Icons.battery_alert_rounded, 'warning'),
        'geofence' || 'place' => (Icons.location_on_rounded, 'teal'),
        'sos' => (Icons.sos_rounded, 'error'),
        'trip' => (Icons.route_rounded, 'primary'),
        'chat' => (Icons.chat_bubble_rounded, 'violet'),
        'invite' || 'family' => (Icons.groups_rounded, 'primary'),
        _ => (Icons.notifications_rounded, 'primary'),
      };

  void _openNotification(AppNotificationEntity n, String userId) {
    if (!n.isRead) {
      context.read<NotificationsBloc>().add(
            NotificationsMarkRead(userId: userId, notificationId: n.id),
          );
    }
    final type = n.type;
    final data = n.data;
    if (type == 'sos') {
      context.push(AppRoutes.sos);
    } else if (type == 'chat') {
      final chatId = data['chatId'] ?? 'family';
      context.push('/chat/$chatId');
    } else if (type == 'geofence' || type == 'place') {
      context.push(AppRoutes.places);
    } else if (type == 'trip') {
      context.push(AppRoutes.trips);
    } else if (type == 'invite' || type == 'family') {
      context.push(AppRoutes.members);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, auth) => _ensureWatch(auth),
      builder: (context, auth) {
        _ensureWatch(auth);

        if (auth is! AuthAuthenticated) {
          return const Scaffold(
            body: EmptyView(
              title: 'Sign in required',
              subtitle: 'Activity alerts appear after you sign in.',
              icon: Icons.notifications_none_rounded,
            ),
          );
        }

        final userId = auth.user.id;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Activity'),
            actions: [
              TextButton(
                onPressed: () => context.read<NotificationsBloc>().add(
                      NotificationsMarkAllRead(userId),
                    ),
                child: Text(
                  'Mark all read',
                  style: TextStyle(
                    color: context.halo.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          body: BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              if (state is NotificationsError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () {
                    _watchingUserId = null;
                    _ensureWatch(auth);
                  },
                );
              }

              final items = state is NotificationsLoaded
                  ? [...state.notifications]
                  : <AppNotificationEntity>[];

              if (state is NotificationsLoading ||
                  (state is NotificationsInitial)) {
                return const LoadingView(message: 'Loading activity…');
              }

              if (items.isEmpty) {
                return const EmptyView(
                  title: 'All caught up',
                  subtitle: 'New alerts from your circle will appear here.',
                  icon: Icons.notifications_none_rounded,
                );
              }

              final now = DateTime.now();
              final today = items
                  .where((n) => now.difference(n.createdAt).inHours < 24)
                  .toList();
              final earlier = items
                  .where((n) => now.difference(n.createdAt).inHours >= 24)
                  .toList();

              return ListView(
                padding: const EdgeInsets.all(Sp.s20),
                children: [
                  if (today.isNotEmpty) ...[
                    const SectionHeader('Today'),
                    const SizedBox(height: Sp.s12),
                    for (final n in today) ...[
                      _NotificationCard(
                        notification: n,
                        icon: _iconFor(n).$1,
                        colorKey: _iconFor(n).$2,
                        onTap: () => _openNotification(n, userId),
                        onMarkRead: () => context.read<NotificationsBloc>().add(
                              NotificationsMarkRead(
                                userId: userId,
                                notificationId: n.id,
                              ),
                            ),
                        onDelete: () => context.read<NotificationsBloc>().add(
                              NotificationsDeleteRequested(
                                userId: userId,
                                notificationId: n.id,
                              ),
                            ),
                      ),
                      const SizedBox(height: Sp.s12),
                    ],
                    const SizedBox(height: Sp.s12),
                  ],
                  if (earlier.isNotEmpty) ...[
                    const SectionHeader('Earlier'),
                    const SizedBox(height: Sp.s12),
                    for (final n in earlier) ...[
                      _NotificationCard(
                        notification: n,
                        icon: _iconFor(n).$1,
                        colorKey: _iconFor(n).$2,
                        onTap: () => _openNotification(n, userId),
                        onMarkRead: () => context.read<NotificationsBloc>().add(
                              NotificationsMarkRead(
                                userId: userId,
                                notificationId: n.id,
                              ),
                            ),
                        onDelete: () => context.read<NotificationsBloc>().add(
                              NotificationsDeleteRequested(
                                userId: userId,
                                notificationId: n.id,
                              ),
                            ),
                      ),
                      const SizedBox(height: Sp.s12),
                    ],
                  ],
                  const SizedBox(height: Sp.s24),
                  Center(child: Text('All caught up', style: text.bodySmall)),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.icon,
    required this.colorKey,
    required this.onTap,
    required this.onMarkRead,
    required this.onDelete,
  });

  final AppNotificationEntity notification;
  final IconData icon;
  final String colorKey;
  final VoidCallback onTap;
  final VoidCallback onMarkRead;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final unread = !notification.isRead;
    return Dismissible(
      key: ValueKey(notification.id),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onMarkRead();
          return false;
        }
        onDelete();
        return true;
      },
      background: Container(
        decoration: BoxDecoration(
          color: t.successContainer,
          borderRadius: BorderRadius.circular(Rd.lg),
        ),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.only(start: Sp.s20),
        child: Icon(Icons.done_all_rounded, color: t.success),
      ),
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: t.errorContainer,
          borderRadius: BorderRadius.circular(Rd.lg),
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: Sp.s20),
        child: Icon(Icons.delete_rounded, color: t.error),
      ),
      child: HaloCard(
        onTap: onTap,
        color: unread
            ? Color.alphaBlend(
                t.primaryContainer.withValues(alpha: .25),
                t.card,
              )
            : null,
        child: Row(
          children: [
            IconTile(icon: icon, colorKey: colorKey),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notification.body,
                    style: text.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRelativeTime(notification.createdAt),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            if (unread)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: t.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
