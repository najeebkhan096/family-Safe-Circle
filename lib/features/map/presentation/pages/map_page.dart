import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/circles/presentation/bloc/circle_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/map/presentation/bloc/map_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.standalone = false, this.focusMemberId});

  final bool standalone;
  final String? focusMemberId;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  String? _watchingKey;

  void _ensureWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null || circleId.isEmpty) return;

    final key = '$circleId:${auth.user.id}';
    if (_watchingKey == key) return;
    _watchingKey = key;

    context.read<FamilyBloc>().add(FamilyWatchStarted(circleId));
    context.read<MapBloc>().add(
          MapLocationUpdateRequested(
            circleId: circleId,
            userId: auth.user.id,
            allCircleIds: auth.user.effectiveCircleIds,
          ),
        );
  }

  FamilyMember? _resolveSelected(List<FamilyMember> members, FamilyMember? selected) {
    if (widget.focusMemberId != null) {
      for (final m in members) {
        if (m.id == widget.focusMemberId) return m;
      }
    }
    return selected;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, auth) => _ensureWatch(auth),
      builder: (context, auth) {
        _ensureWatch(auth);

        if (auth is! AuthAuthenticated) {
          return const LoadingView(message: 'Loading map…');
        }

        if (auth.user.activeCircleId == null) {
          return EmptyView(
            title: 'No circle yet',
            subtitle: 'Create or join a circle to see the live map.',
            actionLabel: 'Set up',
            onAction: () => context.go(AppRoutes.createProfile),
            icon: Icons.map_rounded,
          );
        }

        return BlocBuilder<FamilyBloc, FamilyState>(
          builder: (context, familyState) {
            if (familyState is FamilyError) {
              return ErrorView(
                message: familyState.message,
                onRetry: () {
                  _watchingKey = null;
                  _ensureWatch(auth);
                },
              );
            }

            final members = familyState is FamilyLoaded
                ? familyState.members
                : const <FamilyMember>[];
            final circleName = familyState is FamilyLoaded
                ? (familyState.circle?.name ?? 'My Circle')
                : 'My Circle';

            // Show the map immediately — don't block on FamilyLoading forever.
            return BlocBuilder<MapBloc, MapState>(
              builder: (context, mapState) {
                final selected = mapState is MapReady ? mapState.selected : null;
                final resolved = _resolveSelected(members, selected);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    HaloMap(
                      members: members,
                      pinSize: 44,
                      selected: resolved,
                      onPinTap: (m) {
                        final next = resolved?.id == m.id ? null : m;
                        context.read<MapBloc>().add(MapMemberSelected(next));
                      },
                    ),
                    if (familyState is FamilyLoading || familyState is FamilyInitial)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Sp.s16, vertical: Sp.s8),
                        child: Row(
                          children: [
                            if (widget.standalone)
                              _MapIconButton(
                                icon: Icons.arrow_back_rounded,
                                onTap: () => context.pop(),
                              )
                            else
                              const SizedBox(width: 44),
                            const Spacer(),
                            GlassCard(
                              radius: 99,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: InkWell(
                                onTap: () => _showCircleSwitcher(context, auth),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('🏠', style: TextStyle(fontSize: 14)),
                                    const SizedBox(width: 8),
                                    Text(circleName, style: text.titleSmall),
                                    const SizedBox(width: 4),
                                    Icon(Icons.expand_more_rounded, size: 18, color: t.textSecondary),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                            _MapIconButton(
                              icon: Icons.layers_rounded,
                              onTap: () => _showLayers(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: Sp.s16,
                      bottom: widget.standalone ? 120 : 210,
                      child: _MapIconButton(
                        icon: Icons.my_location_rounded,
                        onTap: () {
                          context.read<MapBloc>().add(const MapRecenterRequested());
                          context.read<MapBloc>().add(const MapMemberSelected(null));
                          final circleId = auth.user.activeCircleId;
                          if (circleId != null) {
                            context.read<MapBloc>().add(
                                  MapLocationUpdateRequested(
                                    circleId: circleId,
                                    userId: auth.user.id,
                                    allCircleIds: auth.user.effectiveCircleIds,
                                  ),
                                );
                          }
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: GlassCard(
                        radius: Rd.xl,
                        padding: EdgeInsets.fromLTRB(
                          Sp.s16,
                          Sp.s8,
                          Sp.s16,
                          widget.standalone ? Sp.s24 : 96,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: t.textTertiary.withValues(alpha: .4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: Sp.s12),
                            if (members.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(Sp.s16),
                                child: Text(
                                  familyState is FamilyLoaded
                                      ? 'No members on the map yet'
                                      : 'Finding your circle…',
                                  style: text.bodyMedium,
                                ),
                              )
                            else
                              SizedBox(
                                height: 118,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: members.length,
                                  separatorBuilder: (_, _) => const SizedBox(width: Sp.s12),
                                  itemBuilder: (context, i) {
                                    final m = members[i];
                                    final isSelected = resolved?.id == m.id;
                                    return AnimatedScaleButton(
                                      onTap: () => context.push('/members/${m.id}'),
                                      child: AnimatedContainer(
                                        duration: HaloMotion.base,
                                        width: 150,
                                        padding: const EdgeInsets.all(Sp.s12),
                                        decoration: BoxDecoration(
                                          color: t.card,
                                          borderRadius: BorderRadius.circular(Rd.md),
                                          border: Border.all(
                                            color: isSelected ? t.primary : Colors.transparent,
                                            width: 1.5,
                                          ),
                                          boxShadow: isSelected ? t.e2 : t.e1,
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                HaloRingAvatar(member: m, size: 34),
                                                const Spacer(),
                                                BatteryPill(member: m),
                                              ],
                                            ),
                                            const Spacer(),
                                            Text(m.name, style: text.titleSmall),
                                            const SizedBox(height: 2),
                                            Text(
                                              m.statusLine,
                                              style: text.bodySmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _showCircleSwitcher(BuildContext context, AuthAuthenticated auth) {
    context.read<CircleBloc>().add(CircleWatchStarted(auth.user.effectiveCircleIds));
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return BlocBuilder<CircleBloc, CircleState>(
          builder: (context, state) {
            final circles =
                state is CircleLoaded ? state.circles : const <CircleEntity>[];
            return Padding(
              padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Map circle', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: Sp.s16),
                  for (final c in circles)
                    ListTile(
                      leading: Icon(
                        c.id == auth.user.activeCircleId
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                      ),
                      title: Text(c.name),
                      subtitle: Text(c.typeLabel),
                      onTap: () {
                        Navigator.pop(ctx);
                        context
                            .read<AuthBloc>()
                            .add(AuthSwitchCircleRequested(c.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Switched to ${c.name}')),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLayers(BuildContext context) {
    final t = context.halo;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Map layers', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Sp.s16),
            Row(
              children: [
                for (final (label, icon, active) in [
                  ('Standard', Icons.map_rounded, true),
                  ('Satellite', Icons.satellite_alt_rounded, false),
                  ('Traffic', Icons.traffic_rounded, false),
                ]) ...[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: Sp.s16),
                      decoration: BoxDecoration(
                        color: active ? t.primaryContainer : t.bg,
                        borderRadius: BorderRadius.circular(Rd.md),
                        border: Border.all(
                          color: active ? t.primary : t.border,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(icon, color: active ? t.primary : t.textSecondary),
                          const SizedBox(height: 6),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: active ? t.onPrimaryContainer : t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (label != 'Traffic') const SizedBox(width: Sp.s12),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MapIconButton extends StatelessWidget {
  const _MapIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScaleButton(
      onTap: onTap,
      child: GlassCard(
        radius: 99,
        padding: const EdgeInsets.all(10),
        child: Icon(icon, size: 22, color: context.halo.textPrimary),
      ),
    );
  }
}
