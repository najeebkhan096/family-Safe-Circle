import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      final circleId = auth.user.activeCircleId;
      if (circleId != null) {
        context.read<FamilyBloc>().add(FamilyWatchStarted(circleId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                BlocBuilder<FamilyBloc, FamilyState>(
                  builder: (context, state) {
                    final members = state is FamilyLoaded
                        ? state.members.take(3).toList()
                        : const <FamilyMember>[];
                    return MapPreview(members: members, pinSize: 44);
                  },
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [t.bg.withValues(alpha: 0), t.bg],
                      stops: const [.4, 1],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(Sp.s20),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: t.aurora,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: t.glow,
                        ),
                        child: const Icon(Icons.circle_outlined, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Keep your circle close.', style: text.displaySmall),
                const SizedBox(height: Sp.s8),
                Text(
                  'Live family map, safe-place alerts, and one-press SOS — private by design.',
                  style: text.bodyLarge!.copyWith(color: t.textSecondary),
                ),
                const SizedBox(height: Sp.s24),
                PrimaryButton(
                  label: 'Create account',
                  onPressed: () => context.push(AppRoutes.register),
                ),
                const SizedBox(height: Sp.s12),
                TonalButton(
                  label: 'Sign in',
                  onPressed: () => context.push(AppRoutes.login),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
