import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MemberDetailPage extends StatefulWidget {
  const MemberDetailPage({super.key, required this.memberId});
  final String memberId;

  @override
  State<MemberDetailPage> createState() => _MemberDetailPageState();
}

class _MemberDetailPageState extends State<MemberDetailPage> {
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      context.read<FamilyBloc>().add(FamilyWatchStarted(auth.user.activeCircleId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FamilyBloc, FamilyState>(
      builder: (context, state) {
        if (state is FamilyLoading || state is FamilyInitial) {
          return const Scaffold(body: LoadingView(message: 'Loading member…'));
        }
        if (state is FamilyError) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorView(message: state.message),
          );
        }
        if (state is! FamilyLoaded) {
          return const Scaffold(body: LoadingView());
        }
        final member = state.members.cast<FamilyMember?>().firstWhere(
              (m) => m!.id == widget.memberId,
              orElse: () => null,
            );
        if (member == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyView(
              title: 'Member not found',
              subtitle: 'This person may have left your circle.',
              icon: Icons.person_off_rounded,
            ),
          );
        }
        return _MemberDetailBody(member: member);
      },
    );
  }
}

class _MemberDetailBody extends StatelessWidget {
  const _MemberDetailBody({required this.member});
  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final lastSeen = member.lastSeen == null ? 'unknown' : formatRelativeTime(member.lastSeen!);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: t.bg,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  MapPreview(members: [member], pinSize: 0),
                  DecoratedBox(
                    decoration: BoxDecoration(color: t.bg.withValues(alpha: .55)),
                  ),
                  SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: Sp.s24),
                        HaloRingAvatar(member: member, size: 88),
                        const SizedBox(height: Sp.s12),
                        Text(member.name, style: text.headlineMedium),
                        const SizedBox(height: 6),
                        StatusChip(
                          label: member.statusLine,
                          bg: member.status == MemberStatus.driving
                              ? t.warningContainer
                              : t.successContainer,
                          fg: member.status == MemberStatus.driving ? t.warning : t.success,
                          dot: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(Sp.s20),
            sliver: SliverList.list(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _Action(
                      icon: Icons.chat_bubble_rounded,
                      label: 'Message',
                      onTap: () => context.push(
                        '${AppRoutes.chatConversation.replaceFirst(':chatId', 'dm-${member.id}')}?memberId=${member.id}',
                      ),
                    ),
                    _Action(
                      icon: Icons.navigation_rounded,
                      label: 'Navigate',
                      onTap: () {
                        if (member.latitude == null || member.longitude == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Location unavailable')),
                          );
                          return;
                        }
                        context.push(
                          '${AppRoutes.mapStandalone}?memberId=${member.id}',
                        );
                      },
                    ),
                    _Action(
                      icon: Icons.map_rounded,
                      label: 'Map',
                      onTap: () => context.push(
                        '${AppRoutes.mapStandalone}?memberId=${member.id}',
                      ),
                    ),
                    _Action(
                      icon: Icons.history_rounded,
                      label: 'History',
                      onTap: () => context.push(
                        '/members/${member.id}/history?name=${Uri.encodeComponent(member.name)}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s24),
                HaloCard(
                  padding: EdgeInsets.zero,
                  onTap: () => context.push('${AppRoutes.mapStandalone}?memberId=${member.id}'),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 140,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(Rd.lg)),
                          child: MapPreview(members: [member], pinSize: 40),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(Sp.s16),
                        child: Row(
                          children: [
                            const IconTile(icon: Icons.location_on_rounded, colorKey: 'teal', size: 36),
                            const SizedBox(width: Sp.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(member.place, style: text.titleSmall),
                                  const SizedBox(height: 2),
                                  Text('Updated $lastSeen', style: text.bodySmall),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: t.textTertiary),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Sp.s24),
                Row(
                  children: [
                    Expanded(
                      child: _Vital(
                        label: 'Battery',
                        value: '${member.battery}%',
                        icon: member.charging ? Icons.bolt_rounded : Icons.battery_std_rounded,
                        colorKey: member.battery <= 15
                            ? 'error'
                            : member.battery <= 30
                                ? 'warning'
                                : 'success',
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: _Vital(
                        label: 'Speed',
                        value: member.speedKmh == null ? '—' : '${member.speedKmh} km/h',
                        icon: Icons.speed_rounded,
                        colorKey: 'primary',
                      ),
                    ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: _Vital(
                        label: 'Updated',
                        value: lastSeen,
                        icon: Icons.schedule_rounded,
                        colorKey: 'violet',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s24),
                SectionHeader(
                  'Today',
                  action: 'History',
                  onAction: () {
                    context.push(
                      '/members/${member.id}/history?name=${Uri.encodeComponent(member.name)}',
                    );
                  },
                ),
                const SizedBox(height: Sp.s12),
                HaloCard(
                  onTap: () => context.push(
                    '/members/${member.id}/history?name=${Uri.encodeComponent(member.name)}',
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.place.isEmpty ? 'Current location' : member.place,
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Updated $lastSeen · tap for full history',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return AnimatedScaleButton(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: t.primaryContainer, shape: BoxShape.circle),
            child: Icon(icon, color: t.onPrimaryContainer, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: t.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Vital extends StatelessWidget {
  const _Vital({
    required this.label,
    required this.value,
    required this.icon,
    required this.colorKey,
  });
  final String label;
  final String value;
  final IconData icon;
  final String colorKey;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return HaloCard(
      padding: const EdgeInsets.all(Sp.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, colorKey: colorKey, size: 30),
          const SizedBox(height: Sp.s8),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(label, style: TextStyle(fontSize: 11, color: t.textSecondary)),
        ],
      ),
    );
  }
}
