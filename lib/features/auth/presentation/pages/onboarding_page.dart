import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/cubit/onboarding_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class _Page {
  const _Page(this.icon, this.title, this.body, this.colorKey);
  final IconData icon;
  final String title;
  final String body;
  final String colorKey;
}

const _pages = [
  _Page(Icons.map_rounded, 'See your family\non one beautiful map',
      'Live locations with battery, speed and place — updated in real time.', 'primary'),
  _Page(Icons.notifications_active_rounded, 'Know they arrived,\nwithout asking',
      'Gentle alerts when someone reaches school, home or any place you save.', 'teal'),
  _Page(Icons.shield_rounded, 'Help is one\npress away',
      'SOS instantly shares live location with your circle and emergency contacts.', 'error'),
  _Page(Icons.lock_rounded, 'You decide who\nsees you. Always.',
      'Pause sharing, go invisible, or share approximate location — honestly and clearly.', 'violet'),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  Future<void> _finish() async {
    await context.read<OnboardingCubit>().complete();
    if (mounted) context.go(AppRoutes.welcome);
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: HaloMotion.slow, curve: HaloMotion.easeOutQuint);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final last = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(Sp.s12),
                child: TextButton(
                  onPressed: _finish,
                  child: Text('Skip', style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final p = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.s20),
                    child: Column(
                      children: [
                        const Spacer(),
                        _IllustrationBlob(icon: p.icon, colorKey: p.colorKey),
                        const Spacer(),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(p.title, style: text.displaySmall),
                        ),
                        const SizedBox(height: Sp.s12),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            p.body,
                            style: text.bodyLarge!.copyWith(color: t.textSecondary),
                          ),
                        ),
                        const SizedBox(height: Sp.s40),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.s20, 0, Sp.s20, Sp.s24),
              child: Row(
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: HaloMotion.base,
                      curve: HaloMotion.easeOutQuint,
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: i == _index ? t.aurora : null,
                        color: i == _index ? null : t.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: HaloMotion.base,
                    child: last
                        ? SizedBox(
                            key: const ValueKey('cta'),
                            width: 200,
                            child: PrimaryButton(label: 'Get started', onPressed: _next),
                          )
                        : AnimatedScaleButton(
                            key: const ValueKey('arrow'),
                            onTap: _next,
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: t.aurora,
                                shape: BoxShape.circle,
                                boxShadow: t.glow,
                              ),
                              child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IllustrationBlob extends StatelessWidget {
  const _IllustrationBlob({required this.icon, required this.colorKey});
  final IconData icon;
  final String colorKey;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final color = switch (colorKey) {
      'teal' => t.teal,
      'error' => t.error,
      'violet' => t.violet,
      _ => t.primary,
    };
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: .22), color.withValues(alpha: .04)],
        ),
      ),
      child: Center(
        child: Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(40),
            boxShadow: t.e2,
          ),
          child: Icon(icon, size: 52, color: color),
        ),
      ),
    );
  }
}
