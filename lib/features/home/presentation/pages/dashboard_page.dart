import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/circles/presentation/bloc/circle_bloc.dart';
import 'package:familysafecircle/features/friends/presentation/bloc/friend_bloc.dart';
import 'package:familysafecircle/features/home/presentation/bloc/home_bloc.dart';
import 'package:familysafecircle/features/home/presentation/widgets/trip_card.dart';
import 'package:familysafecircle/features/map/domain/repositories/location_repository.dart';
import 'package:familysafecircle/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:familysafecircle/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? _watchingCircleId;

  void _ensureHome(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null || circleId.isEmpty) return;
    if (_watchingCircleId == circleId) return;
    _watchingCircleId = circleId;
    context.read<HomeBloc>().add(HomeStarted(circleId: circleId, user: auth.user));
    context.read<CircleBloc>().add(CircleWatchStarted(auth.user.effectiveCircleIds));
    context.read<FriendBloc>().add(FriendWatchStarted(auth.user.id));
  }

  String _greetingName(UserProfile user) {
    final first = user.name.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? 'there' : first;
  }

  String _greeting(UserProfile user) {
    final hour = DateTime.now().hour;
    final name = _greetingName(user);
    final part = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return '$part, $name';
  }

  Future<void> _checkIn(BuildContext context, UserProfile user) async {
    final circleId = user.activeCircleId;
    if (circleId == null) return;
    try {
      final loc = await sl<LocationRepository>().getCurrentLocation();
      await loc.fold((_) async {}, (point) async {
        await sl<LocationRepository>().updateMemberLocation(
          circleId: circleId,
          userId: user.id,
          location: point,
          place: 'Checked in',
          status: MemberStatus.online,
        );
      });
    } catch (_) {}

    await sl<NotificationsRepository>().notifyCircleMembers(
      circleId: circleId,
      title: '${user.name} checked in',
      body: 'Your circle was notified.',
      type: 'place',
      excludeUserId: user.id,
      data: {'memberId': user.id},
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Checked in — your circle was notified')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, auth) => _ensureHome(auth),
      builder: (context, auth) {
        _ensureHome(auth);
        return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading || state is HomeInitial) {
          return const LoadingView(message: 'Loading your circle…');
        }
        if (state is HomeError) {
          return ErrorView(
            message: state.message,
            onRetry: () {
              _watchingCircleId = null;
              _ensureHome(context.read<AuthBloc>().state);
            },
          );
        }
        if (state is! HomeLoaded) return const SizedBox.shrink();

        final user = state.user;
        final members = state.members;
        final trips = state.trips;
        final safeCount = members.where((m) => m.status != MemberStatus.sos).length;
        final allSafe = members.isNotEmpty && safeCount == members.length;
        final circleName = state.circle?.name ?? 'My Circle';

        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1.1),
              radius: 1.4,
              colors: [t.bg2, t.bg],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Sp.s20, Sp.s16, Sp.s20, 120),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_greeting(user), style: text.headlineMedium),
                          const SizedBox(height: 2),
                          Text(today, style: text.bodySmall),
                        ],
                      ),
                    ),
                    BlocBuilder<NotificationsBloc, NotificationsState>(
                      builder: (context, notifState) {
                        final unread = notifState.unreadCount;
                        return IconButton(
                          onPressed: () =>
                              context.push(AppRoutes.notifications),
                          icon: Badge(
                            isLabelVisible: unread > 0,
                            backgroundColor: t.error,
                            label: Text(
                              unread > 9 ? '9+' : '$unread',
                              style: const TextStyle(fontSize: 10),
                            ),
                            child: Icon(
                              Icons.notifications_none_rounded,
                              color: t.textPrimary,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: Sp.s4),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: t.primary,
                      child: Text(
                        initialsFromName(user.name),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s16),
                _CircleSelector(
                  activeName: circleName,
                  activeCircleId: user.activeCircleId,
                ),
                const SizedBox(height: Sp.s16),
                BlocBuilder<CircleBloc, CircleState>(
                  builder: (context, circleState) {
                    final circles = circleState is CircleLoaded
                        ? circleState.circles
                        : const <CircleEntity>[];
                    if (circles.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader('My Circles'),
                        const SizedBox(height: Sp.s12),
                        SizedBox(
                          height: 88,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: circles.length,
                            separatorBuilder: (_, _) => const SizedBox(width: Sp.s12),
                            itemBuilder: (context, i) {
                              final c = circles[i];
                              final active = c.id == user.activeCircleId;
                              return AnimatedScaleButton(
                                onTap: () => context
                                    .read<AuthBloc>()
                                    .add(AuthSwitchCircleRequested(c.id)),
                                child: Container(
                                  width: 140,
                                  padding: const EdgeInsets.all(Sp.s12),
                                  decoration: BoxDecoration(
                                    color: t.card,
                                    borderRadius: BorderRadius.circular(Rd.md),
                                    border: Border.all(
                                      color: active ? t.primary : t.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.name, style: text.titleSmall, maxLines: 1),
                                      const Spacer(),
                                      Text(
                                        '${c.typeLabel} · ${c.memberIds.length}',
                                        style: text.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: Sp.s24),
                      ],
                    );
                  },
                ),
                BlocBuilder<FriendBloc, FriendState>(
                  builder: (context, friendState) {
                    final friends = friendState.friends;
                    if (friends.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          'Friends',
                          action: 'See all',
                          onAction: () => context.push(AppRoutes.friends),
                        ),
                        const SizedBox(height: Sp.s12),
                        SizedBox(
                          height: 56,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: friends.length,
                            separatorBuilder: (_, _) => const SizedBox(width: Sp.s8),
                            itemBuilder: (context, i) {
                              final f = friends[i];
                              return Chip(
                                avatar: CircleAvatar(
                                  backgroundColor: t.violet,
                                  child: Text(
                                    initialsFromName(f.friendName),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                label: Text(f.friendName),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: Sp.s24),
                      ],
                    );
                  },
                ),
                HaloCard(
                  padding: const EdgeInsets.all(Sp.s20),
                  onTap: () => context.push(AppRoutes.members),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShaderMask(
                                  shaderCallback: (r) => t.aurora.createShader(r),
                                  child: Text(
                                    allSafe
                                        ? 'All ${members.length} safe'
                                        : '$safeCount of ${members.length} safe',
                                    style: text.titleLarge!.copyWith(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  allSafe
                                      ? 'Everyone is at a known place'
                                      : 'Someone may need attention',
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (members.isNotEmpty)
                            SizedBox(
                              width: 96,
                              height: 44,
                              child: Stack(
                                children: [
                                  for (var i = 0; i < members.length && i < 3; i++)
                                    Positioned(
                                      right: i * 26,
                                      child: HaloRingAvatar(member: members[i], size: 34),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (members.isNotEmpty) ...[
                        const SizedBox(height: Sp.s16),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: members.length,
                            separatorBuilder: (_, _) => const SizedBox(width: Sp.s8),
                            itemBuilder: (context, i) {
                              final m = members[i];
                              return AnimatedScaleButton(
                                onTap: () => context.push('/members/${m.id}'),
                                child: Container(
                                  padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 14, 4),
                                  decoration: BoxDecoration(
                                    color: t.bg,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Row(
                                    children: [
                                      HaloRingAvatar(member: m, size: 24),
                                      const SizedBox(width: 8),
                                      Text(
                                        m.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Sp.s24),
                AnimatedScaleButton(
                  onTap: () => context.push(AppRoutes.mapStandalone),
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Rd.lg),
                      boxShadow: t.e1,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Rd.lg),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          MapPreview(members: members, pinSize: 34),
                          Positioned(
                            right: Sp.s12,
                            bottom: Sp.s12,
                            child: GlassCard(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              radius: 99,
                              child: Row(
                                children: [
                                  Icon(Icons.open_in_full_rounded, size: 14, color: t.primary),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Open map',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: t.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Sp.s24),
                Row(
                  children: [
                    _QuickAction(
                      icon: Icons.where_to_vote_rounded,
                      label: 'Check in',
                      colorKey: 'teal',
                      onTap: () => _checkIn(context, user),
                    ),
                    const SizedBox(width: Sp.s8),
                    _QuickAction(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Invite',
                      colorKey: 'primary',
                      onTap: () => context.push(AppRoutes.invite),
                    ),
                    const SizedBox(width: Sp.s8),
                    _QuickAction(
                      icon: Icons.location_on_rounded,
                      label: 'Places',
                      colorKey: 'violet',
                      onTap: () => context.push(AppRoutes.places),
                    ),
                    const SizedBox(width: Sp.s8),
                    _QuickAction(
                      icon: Icons.route_rounded,
                      label: 'Trips',
                      colorKey: 'warning',
                      onTap: () => context.push(AppRoutes.trips),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s24),
                if (members.any((m) => m.battery <= 15)) ...[
                  const SectionHeader('Needs attention'),
                  const SizedBox(height: Sp.s12),
                  ...members.where((m) => m.battery <= 15).map((m) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: Sp.s12),
                      child: HaloCard(
                        onTap: () => context.push('/members/${m.id}'),
                        child: Row(
                          children: [
                            const IconTile(icon: Icons.battery_alert_rounded, colorKey: 'warning'),
                            const SizedBox(width: Sp.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("${m.name}'s phone is at ${m.battery}%", style: text.titleSmall),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Last seen ${formatRelativeTime(m.lastSeen ?? DateTime.now())} near ${m.place}',
                                    style: text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: t.textTertiary),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: Sp.s12),
                ],
                const SectionHeader('Battery'),
                const SizedBox(height: Sp.s12),
                if (members.isEmpty)
                  HaloCard(
                    child: Text('No members yet', style: text.bodyMedium),
                  )
                else
                  HaloCard(
                    child: Column(
                      children: [
                        for (final m in [...members]..sort((a, b) => a.battery.compareTo(b.battery)))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                HaloRingAvatar(member: m, size: 28),
                                const SizedBox(width: Sp.s12),
                                Expanded(child: Text(m.name, style: text.bodyMedium)),
                                BatteryPill(member: m),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: Sp.s24),
                const SectionHeader("Today's activity"),
                const SizedBox(height: Sp.s12),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        value: trips.fold<double>(0, (s, t) => s + (t.distanceKm ?? 0)).toStringAsFixed(0),
                        unit: 'km',
                        label: 'Distance',
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: _StatTile(
                        value: '${members.length}',
                        unit: '',
                        label: 'In circle',
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: _StatTile(
                        value: '${trips.length}',
                        unit: '',
                        label: 'Trips',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s24),
                SectionHeader(
                  'Recent trips',
                  action: 'See all',
                  onAction: () => context.push(AppRoutes.trips),
                ),
                const SizedBox(height: Sp.s12),
                if (trips.isEmpty)
                  HaloCard(
                    child: Text('No trips yet', style: text.bodyMedium),
                  )
                else
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: trips.length,
                      separatorBuilder: (_, _) => const SizedBox(width: Sp.s12),
                      itemBuilder: (context, i) {
                        final trip = trips[i];
                        final member = members.cast<FamilyMember?>().firstWhere(
                              (m) => m!.id == trip.memberId,
                              orElse: () => null,
                            );
                        return TripCard(
                          trip: trip,
                          member: member,
                          width: 240,
                          onTap: () => context.push('/trips/${trip.id}'),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
        );
      },
    );
  }
}

class _CircleSelector extends StatelessWidget {
  const _CircleSelector({
    required this.activeName,
    required this.activeCircleId,
  });
  final String activeName;
  final String? activeCircleId;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => _showSwitcher(context),
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: t.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspaces_rounded, size: 18, color: t.primary),
            const SizedBox(width: 8),
            Text(activeName, style: text.titleSmall),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded, size: 18, color: t.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showSwitcher(BuildContext context) {
    final circles = context.read<CircleBloc>().state;
    final list = circles is CircleLoaded ? circles.circles : const <CircleEntity>[];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Switch circle', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: Sp.s16),
            if (list.isEmpty)
              const Text('No other circles yet')
            else
              for (final c in list)
                ListTile(
                  leading: Icon(
                    c.id == activeCircleId
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: context.halo.primary,
                  ),
                  title: Text(c.name),
                  subtitle: Text(c.typeLabel),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.read<AuthBloc>().add(AuthSwitchCircleRequested(c.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Switched to ${c.name}')),
                    );
                  },
                ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push(AppRoutes.circles);
              },
              child: const Text('Manage circles'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.colorKey,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String colorKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Expanded(
      child: AnimatedScaleButton(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Sp.s12),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(Rd.md),
            boxShadow: t.e1,
          ),
          child: Column(
            children: [
              IconTile(icon: icon, colorKey: colorKey, size: 34),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: t.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.unit, required this.label});
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return HaloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 3),
                Text(unit, style: TextStyle(fontSize: 13, color: t.textSecondary)),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: t.textSecondary)),
        ],
      ),
    );
  }
}
