import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/circles/presentation/bloc/circle_bloc.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/permissions/presentation/bloc/permission_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum _SharingMode { live, pause, invisible }

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  _SharingMode _mode = _SharingMode.live;
  var _precisionExact = true;
  var _started = false;
  var _syncedMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _precisionExact = sl<SharedPreferences>().getBool('location_precision_exact') ?? true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      context.read<FamilyBloc>().add(FamilyWatchStarted(auth.user.activeCircleId!));
      context.read<PermissionBloc>().add(PermissionWatchStarted(auth.user.id));
      context.read<CircleBloc>().add(CircleWatchStarted(auth.user.effectiveCircleIds));
    }
  }

  void _syncModeFromFamily(List<FamilyMember> members) {
    if (_syncedMode) return;
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;
    for (final m in members) {
      if (m.id == auth.user.id) {
        _syncedMode = true;
        final next = switch (m.sharingMode) {
          SharingMode.live => _SharingMode.live,
          SharingMode.paused => _SharingMode.pause,
          SharingMode.invisible => _SharingMode.invisible,
        };
        if (_mode != next) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _mode = next);
          });
        }
        break;
      }
    }
  }

  Future<void> _setMode(_SharingMode mode) async {
    setState(() {
      _mode = mode;
      _syncedMode = true;
    });
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated || auth.user.activeCircleId == null) return;
    final sharing = switch (mode) {
      _SharingMode.live => SharingMode.live,
      _SharingMode.pause => SharingMode.paused,
      _SharingMode.invisible => SharingMode.invisible,
    };
    await sl<FamilyRepository>().updateSharingMode(
      circleId: auth.user.activeCircleId!,
      userId: auth.user.id,
      mode: sharing,
    );
    context.read<PermissionBloc>().add(
          PermissionUpdateRequested(
            CirclePermissionEntity(
              circleId: auth.user.activeCircleId!,
              userId: auth.user.id,
              mode: sharing,
            ),
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing set to ${mode.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy controls')),
      body: BlocBuilder<FamilyBloc, FamilyState>(
        builder: (context, state) {
          final members = state is FamilyLoaded ? state.members : const <FamilyMember>[];
          if (state is FamilyLoaded) _syncModeFromFamily(members);
          return ListView(
            padding: const EdgeInsets.all(Sp.s20),
            children: [
              HaloCard(
                padding: const EdgeInsets.all(Sp.s20),
                child: Column(
                  children: [
                    IconTile(icon: Icons.shield_rounded, colorKey: 'violet', size: 52),
                    const SizedBox(height: Sp.s12),
                    Text(
                      "You're visible to ${members.length} people",
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Sp.s12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final m in members.take(4))
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: HaloRingAvatar(member: m, size: 32),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Sharing mode'),
              const SizedBox(height: Sp.s12),
              _ModeCard(
                title: 'Live',
                subtitle: 'Share your exact location in real time.',
                selected: _mode == _SharingMode.live,
                colorKey: 'primary',
                onTap: () => _setMode(_SharingMode.live),
              ),
              const SizedBox(height: Sp.s12),
              _ModeCard(
                title: 'Pause 1 hour',
                subtitle: 'Temporarily stop sharing — your circle is notified.',
                selected: _mode == _SharingMode.pause,
                colorKey: 'warning',
                onTap: () => _setMode(_SharingMode.pause),
              ),
              const SizedBox(height: Sp.s12),
              _ModeCard(
                title: 'Invisible',
                subtitle: 'Your circle sees that you went invisible — never fake data.',
                selected: _mode == _SharingMode.invisible,
                colorKey: 'error',
                onTap: () => _setMode(_SharingMode.invisible),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Precision'),
              const SizedBox(height: Sp.s12),
              HaloCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Exact')),
                        ButtonSegment(value: false, label: Text('Approximate')),
                      ],
                      selected: {_precisionExact},
                      onSelectionChanged: (s) async {
                        final exact = s.first;
                        setState(() => _precisionExact = exact);
                        await sl<SharedPreferences>()
                            .setBool('location_precision_exact', exact);
                      },
                    ),
                    const SizedBox(height: Sp.s12),
                    Text(
                      _precisionExact
                          ? 'Pin shows your precise location on the map.'
                          : 'Location is blurred to about 1 km for privacy.',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Per-circle sharing'),
              const SizedBox(height: Sp.s12),
              BlocBuilder<CircleBloc, CircleState>(
                builder: (context, circleState) {
                  final circles = circleState is CircleLoaded
                      ? circleState.circles
                      : const <CircleEntity>[];
                  if (circles.isEmpty) {
                    return HaloCard(
                      child: Text(
                        'Create more circles to manage sharing per group.',
                        style: text.bodySmall,
                      ),
                    );
                  }
                  return BlocBuilder<PermissionBloc, PermissionState>(
                    builder: (context, permState) {
                      return Column(
                        children: [
                          for (final c in circles) ...[
                            HaloCard(
                              child: Row(
                                children: [
                                  IconTile(
                                    icon: Icons.workspaces_rounded,
                                    colorKey: c.defaultColorKey,
                                    size: 40,
                                  ),
                                  const SizedBox(width: Sp.s12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(c.name, style: text.titleSmall),
                                        Text(c.typeLabel, style: text.bodySmall),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: permState.isLiveFor(c.id),
                                    onChanged: (v) {
                                      final auth =
                                          context.read<AuthBloc>().state;
                                      if (auth is! AuthAuthenticated) return;
                                      context.read<PermissionBloc>().add(
                                            PermissionUpdateRequested(
                                              CirclePermissionEntity(
                                                circleId: c.id,
                                                userId: auth.user.id,
                                                mode: v
                                                    ? SharingMode.live
                                                    : SharingMode.paused,
                                              ),
                                            ),
                                          );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: Sp.s12),
                          ],
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.colorKey,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final bool selected;
  final String colorKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return HaloCard(
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon: Icons.adjust_rounded, colorKey: colorKey, size: 40),
          const SizedBox(width: Sp.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                Text(subtitle, style: text.bodySmall),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
            color: selected ? t.primary : t.textTertiary,
          ),
        ],
      ),
    );
  }
}
