import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/circles/presentation/bloc/circle_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CirclesPage extends StatefulWidget {
  const CirclesPage({super.key});

  @override
  State<CirclesPage> createState() => _CirclesPageState();
}

class _CirclesPageState extends State<CirclesPage> {
  String? _watchingKey;
  var _backfillStarted = false;

  Future<void> _ensureWatch(AuthState auth) async {
    if (auth is! AuthAuthenticated) return;

    if (!_backfillStarted) {
      _backfillStarted = true;
      await sl<AuthRepository>().backfillCircleIds();
    }

    // Prefer fresh profile after backfill.
    final user = sl<AuthRepository>().currentUser ?? auth.user;
    final ids = user.effectiveCircleIds;
    final key = '${ids.join(',')}:${user.activeCircleId}';
    if (_watchingKey == key) return;
    _watchingKey = key;
    if (!mounted) return;
    context.read<CircleBloc>().add(CircleWatchStarted(ids));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Circles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createCircle),
        backgroundColor: t.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create'),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, auth) {
          // ignore: discarded_futures
          _ensureWatch(auth);
        },
        builder: (context, auth) {
          // ignore: discarded_futures
          _ensureWatch(auth);

          if (auth is! AuthAuthenticated) {
            return const EmptyView(
              title: 'Sign in required',
              subtitle: 'Sign in to manage your circles.',
              icon: Icons.lock_outline_rounded,
            );
          }

          return BlocConsumer<CircleBloc, CircleState>(
            listener: (context, state) {
              if (state is CircleCreated) {
                context.read<AuthBloc>().add(
                      AuthSwitchCircleRequested(state.circle.id),
                    );
              }
            },
            builder: (context, state) {
              if (state is CircleError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () {
                    _watchingKey = null;
                    // ignore: discarded_futures
                    _ensureWatch(auth);
                  },
                );
              }

              // CircleCreated is transient — keep showing progress briefly.
              if (state is CircleLoading ||
                  state is CircleInitial ||
                  state is CircleCreated) {
                return const LoadingView(message: 'Loading circles…');
              }

              if (state is CircleEmpty) {
                // If we have an active circle id but stream returned empty,
                // offer retry (often a rules/permission miss).
                if (auth.user.activeCircleId != null) {
                  return EmptyView(
                    title: 'Couldn’t load your circles',
                    subtitle:
                        'Check your connection, or retry. Your active circle is still set.',
                    actionLabel: 'Retry',
                    onAction: () {
                      _watchingKey = null;
                      // ignore: discarded_futures
                      _ensureWatch(auth);
                    },
                    icon: Icons.cloud_off_rounded,
                  );
                }
                return EmptyView(
                  title: 'No circles yet',
                  subtitle: 'Create a family, friends, or travel circle.',
                  actionLabel: 'Create circle',
                  onAction: () => context.push(AppRoutes.createCircle),
                  icon: Icons.groups_rounded,
                );
              }

              final circles =
                  state is CircleLoaded ? state.circles : const <CircleEntity>[];
              final activeId = auth.user.activeCircleId;

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(Sp.s20, Sp.s16, Sp.s20, 120),
                itemCount: circles.length,
                separatorBuilder: (_, _) => const SizedBox(height: Sp.s12),
                itemBuilder: (context, i) {
                  final c = circles[i];
                  final isActive = c.id == activeId;
                  return HaloCard(
                    onTap: () => _openCircle(context, c, isActive),
                    child: Row(
                      children: [
                        IconTile(
                          icon: _typeIcon(c.type),
                          colorKey: c.defaultColorKey,
                          size: 48,
                        ),
                        const SizedBox(width: Sp.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, style: text.titleMedium),
                              Text(
                                '${c.typeLabel} · ${c.memberIds.length} members',
                                style: text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (isActive)
                          StatusChip(
                            label: 'Active',
                            bg: t.successContainer,
                            fg: t.success,
                            dot: true,
                          )
                        else
                          IconButton(
                            tooltip: 'Leave',
                            onPressed: () =>
                                _confirmLeave(context, auth.user, c),
                            icon: Icon(Icons.logout_rounded, color: t.error),
                          ),
                        Icon(Icons.chevron_right_rounded, color: t.textTertiary),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  IconData _typeIcon(CircleType type) => switch (type) {
        CircleType.family => Icons.home_rounded,
        CircleType.friends => Icons.people_rounded,
        CircleType.travel => Icons.flight_rounded,
        CircleType.custom => Icons.workspaces_rounded,
      };

  void _openCircle(BuildContext context, CircleEntity circle, bool isActive) {
    if (!isActive) {
      context.read<AuthBloc>().add(AuthSwitchCircleRequested(circle.id));
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isActive ? 'Opening ${circle.name}' : 'Switched to ${circle.name}',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
    // Enter the circle: home dashboard reloads for the active circle.
    context.go(AppRoutes.home);
  }

  Future<void> _confirmLeave(
    BuildContext context,
    UserProfile user,
    CircleEntity circle,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Leave ${circle.name}?'),
        content: const Text('You will stop sharing location with this circle.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Leave', style: TextStyle(color: context.halo.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<CircleBloc>().add(
            CircleLeaveRequested(circleId: circle.id, userId: user.id),
          );
    }
  }
}
