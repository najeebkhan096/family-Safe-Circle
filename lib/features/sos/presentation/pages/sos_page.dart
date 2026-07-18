import 'dart:async';

import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/sos/presentation/bloc/sos_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SosPage extends StatefulWidget {
  const SosPage({super.key});

  @override
  State<SosPage> createState() => _SosPageState();
}

class _SosPageState extends State<SosPage> with SingleTickerProviderStateMixin {
  Timer? _timer;
  var _started = false;
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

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
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _arm(BuildContext context) {
    HapticFeedback.heavyImpact();
    context.read<SosBloc>().add(const SosArmRequested());
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final state = context.read<SosBloc>().state;
      if (state.phase != SosPhase.countdown) {
        _timer?.cancel();
        return;
      }
      HapticFeedback.heavyImpact();
      if (state.countdown <= 1) {
        _sendSos(context);
      } else {
        context.read<SosBloc>().add(const SosTick());
      }
    });
  }

  void _sendSos(BuildContext context) {
    _timer?.cancel();
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null) return;
    context.read<SosBloc>().add(
          SosSendRequested(circleId: circleId, memberId: auth.user.id),
        );
  }

  void _cancel(BuildContext context) {
    _timer?.cancel();
    context.read<SosBloc>().add(const SosCancelRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SosBloc, SosState>(
      listener: (context, state) {
        if (state is SosFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final t = context.halo;
        final text = Theme.of(context).textTheme;
        final countdown = state.phase == SosPhase.countdown;
        return Scaffold(
          backgroundColor: countdown ? t.error.withValues(alpha: .96) : t.bg.withValues(alpha: .98),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Sp.s20),
              child: switch (state.phase) {
                SosPhase.idle => _buildIdle(context, t, text),
                SosPhase.countdown => _buildCountdown(context, text, state.countdown),
                SosPhase.sent => _buildSent(context, t, text, state),
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildIdle(BuildContext context, HaloTokens t, TextTheme text) {
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.topStart,
          child: IconButton(
            onPressed: () => context.pop(),
            icon: Icon(Icons.close_rounded, color: t.textPrimary),
          ),
        ),
        const Spacer(),
        GestureDetector(
          onLongPress: () => _arm(context),
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) {
              final v = _pulse.value;
              return Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: t.error.withValues(alpha: .25 * (1 - v)),
                    width: 2 + 26 * v,
                  ),
                ),
                child: child,
              );
            },
            child: Center(
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-.3, -.4),
                    colors: [Color(0xFFFF6B6B), Color(0xFFE5484D)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: t.error.withValues(alpha: .4),
                      blurRadius: 40,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sos_rounded, color: Colors.white, size: 44),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Sp.s32),
        Text('Hold to send SOS', style: text.titleLarge),
        const SizedBox(height: Sp.s8),
        Text(
          'Alerts your circle and emergency contacts\nwith your live location.',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: t.textSecondary),
        ),
        const Spacer(),
        BlocBuilder<FamilyBloc, FamilyState>(
          builder: (context, familyState) {
            final members = familyState is FamilyLoaded
                ? familyState.members.take(3).toList()
                : const <FamilyMember>[];
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final m in members)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: HaloRingAvatar(member: m, size: 36),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.s8),
                Text('Will be alerted immediately', style: text.bodySmall),
              ],
            );
          },
        ),
        const SizedBox(height: Sp.s16),
      ],
    );
  }

  Widget _buildCountdown(BuildContext context, TextTheme text, int count) {
    return Column(
      children: [
        const Spacer(),
        Text(
          'Sending SOS in',
          style: text.titleLarge!.copyWith(color: Colors.white.withValues(alpha: .85)),
        ),
        const SizedBox(height: Sp.s16),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 120,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 64,
          child: AnimatedScaleButton(
            onTap: () => _cancel(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Rd.md),
              ),
              alignment: Alignment.center,
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: Color(0xFFE5484D),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Sp.s16),
      ],
    );
  }

  Widget _buildSent(BuildContext context, HaloTokens t, TextTheme text, SosState state) {
    return Column(
      children: [
        const Spacer(),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(color: t.successContainer, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, color: t.success, size: 48),
        ),
        const SizedBox(height: Sp.s24),
        Text('SOS sent', style: text.headlineMedium),
        const SizedBox(height: Sp.s8),
        Text(
          'Your circle can now see your live location.\nStay where it is safe.',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: t.textSecondary),
        ),
        const SizedBox(height: Sp.s24),
        StatusChip(label: 'LIVE · sharing location', bg: t.error, fg: Colors.white, dot: true),
        const Spacer(),
        PrimaryButton(
          label: "I'm safe now",
          icon: Icons.verified_user_rounded,
          onPressed: () {
            final auth = context.read<AuthBloc>().state;
            final event = state.activeEvent;
            if (auth is AuthAuthenticated &&
                event != null &&
                auth.user.activeCircleId != null) {
              context.read<SosBloc>().add(
                    SosResolveRequested(
                      circleId: auth.user.activeCircleId!,
                      sosId: event.id,
                      resolvedBy: auth.user.id,
                    ),
                  );
            } else {
              context.read<SosBloc>().add(const SosCancelRequested());
            }
            context.pop();
          },
        ),
        const SizedBox(height: Sp.s16),
      ],
    );
  }
}
