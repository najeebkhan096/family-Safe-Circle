import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  var _grid = false;
  String? _watchingCircleId;

  void _ensureWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null || circleId.isEmpty) return;
    if (_watchingCircleId == circleId) return;
    _watchingCircleId = circleId;
    context.read<FamilyBloc>().add(FamilyWatchStarted(circleId));
  }

  void _open(FamilyMember member) => context.push('/members/${member.id}');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Circle'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _grid = !_grid),
            icon: Icon(_grid ? Icons.view_list_rounded : Icons.grid_view_rounded),
          ),
          const SizedBox(width: Sp.s8),
        ],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, auth) => _ensureWatch(auth),
        builder: (context, auth) {
          _ensureWatch(auth);

          if (auth is! AuthAuthenticated) {
            return const EmptyView(
              title: 'Sign in required',
              subtitle: 'Sign in to manage your circle.',
              icon: Icons.lock_outline_rounded,
            );
          }

          if (auth.user.activeCircleId == null) {
            return EmptyView(
              title: 'No circle yet',
              subtitle: 'Create or join a circle to see members.',
              actionLabel: 'Set up',
              onAction: () => context.go(AppRoutes.createProfile),
              icon: Icons.groups_rounded,
            );
          }

          return BlocBuilder<FamilyBloc, FamilyState>(
            builder: (context, state) {
              if (state is FamilyError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () {
                    _watchingCircleId = null;
                    _ensureWatch(auth);
                  },
                );
              }

              final loading = state is FamilyLoading || state is FamilyInitial;
              final members =
                  state is FamilyLoaded ? state.members : const <FamilyMember>[];

              if (loading && members.isEmpty) {
                return const LoadingView(message: 'Loading members…');
              }

              if (!loading && members.isEmpty) {
                return EmptyView(
                  title: 'Your circle is empty',
                  subtitle: 'Invite family members to start sharing locations.',
                  actionLabel: 'Invite members',
                  onAction: () => context.push(AppRoutes.invite),
                  icon: Icons.group_rounded,
                );
              }

              return AnimatedSwitcher(
                duration: HaloMotion.base,
                child: _grid
                    ? _buildGrid(context, members)
                    : _buildList(context, members),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, List<FamilyMember> members) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return ListView.separated(
      key: const ValueKey('list'),
      padding: const EdgeInsets.all(Sp.s20),
      itemCount: members.length,
      separatorBuilder: (_, _) => const SizedBox(height: Sp.s12),
      itemBuilder: (context, i) {
        final m = members[i];
        return HaloCard(
          onTap: () => _open(m),
          child: Row(
            children: [
              HaloRingAvatar(member: m, size: 48),
              const SizedBox(width: Sp.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(m.statusLine, style: text.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  BatteryPill(member: m),
                  const SizedBox(height: 6),
                  Text(
                    m.distanceKm == 0 ? 'With you' : '${m.distanceKm} km',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: t.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context, List<FamilyMember> members) {
    final text = Theme.of(context).textTheme;
    final t = context.halo;
    return GridView.builder(
      key: const ValueKey('grid'),
      padding: const EdgeInsets.all(Sp.s20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: Sp.s12,
        crossAxisSpacing: Sp.s12,
        childAspectRatio: .92,
      ),
      itemCount: members.length,
      itemBuilder: (context, i) {
        final m = members[i];
        return HaloCard(
          onTap: () => _open(m),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HaloRingAvatar(member: m, size: 56),
              const SizedBox(height: Sp.s12),
              Text(m.name, style: text.titleMedium),
              const SizedBox(height: 4),
              Text(m.place, style: text.bodySmall, maxLines: 1),
              const SizedBox(height: Sp.s12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BatteryPill(member: m),
                  const SizedBox(width: Sp.s8),
                  Text(
                    m.distanceKm == 0 ? 'With you' : '${m.distanceKm} km',
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
