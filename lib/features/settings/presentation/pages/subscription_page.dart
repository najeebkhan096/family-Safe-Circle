import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/settings/presentation/cubit/subscription_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  var _yearly = false;
  var _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      context.read<SubscriptionCubit>().load(auth.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return BlocConsumer<SubscriptionCubit, SubscriptionState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        final isPremium = state.tier == SubscriptionTier.premium;
        return Scaffold(
          appBar: AppBar(title: const Text('Premium')),
          body: ListView(
            padding: const EdgeInsets.all(Sp.s20),
            children: [
              Container(
                padding: const EdgeInsets.all(Sp.s24),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -.8),
                    radius: 1.2,
                    colors: [t.primaryContainer, t.bg],
                  ),
                  borderRadius: BorderRadius.circular(Rd.lg),
                ),
                child: Column(
                  children: [
                    Icon(Icons.workspace_premium_rounded, size: 56, color: t.primary),
                    const SizedBox(height: Sp.s12),
                    Text('Protect them further', style: text.displaySmall),
                    const SizedBox(height: Sp.s8),
                    Text(
                      'Unlock deeper insights, unlimited places, and priority SOS.',
                      textAlign: TextAlign.center,
                      style: text.bodyLarge!.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s24),
              Row(
                children: [
                  Expanded(
                    child: _PlanCard(
                      title: 'Free',
                      price: '\$0',
                      selected: !isPremium,
                      features: const [
                        _Feature('Live map', included: true),
                        _Feature('3 saved places', included: true),
                        _Feature('Driving reports', included: false),
                      ],
                    ),
                  ),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: _PlanCard(
                      title: 'Premium',
                      price: _yearly ? '\$79' : '\$9.99',
                      period: _yearly ? '/year' : '/month',
                      selected: isPremium,
                      badge: 'MOST POPULAR',
                      features: const [
                        _Feature('30-day history', included: true),
                        _Feature('Unlimited places', included: true),
                        _Feature('Driving reports', included: true),
                        _Feature('Priority SOS', included: true),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.s16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Monthly')),
                  ButtonSegment(value: true, label: Text('Yearly')),
                ],
                selected: {_yearly},
                onSelectionChanged: (s) => setState(() => _yearly = s.first),
              ),
              if (_yearly)
                Padding(
                  padding: const EdgeInsets.only(top: Sp.s8),
                  child: Center(
                    child: StatusChip(label: '-33 %', bg: t.successContainer, fg: t.success),
                  ),
                ),
              const SizedBox(height: Sp.s24),
              state.loading
                  ? Container(
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: t.aurora,
                        borderRadius: BorderRadius.circular(Rd.md),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        ),
                      ),
                    )
                  : PrimaryButton(
                      label: isPremium ? 'Premium active' : 'Start free trial',
                      onPressed: isPremium
                          ? null
                          : () {
                              final auth = context.read<AuthBloc>().state;
                              if (auth is AuthAuthenticated) {
                                context.read<SubscriptionCubit>().upgradeToPremium(auth.user.id);
                              }
                            },
                    ),
              const SizedBox(height: Sp.s12),
              Center(
                child: TextButton(onPressed: () {}, child: const Text('Restore purchases')),
              ),
              const SizedBox(height: Sp.s16),
              Text(
                'Subscription renews automatically. Cancel anytime in App Store or Google Play settings.',
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.selected,
    required this.features,
    this.period = '',
    this.badge,
  });
  final String title;
  final String price;
  final String period;
  final bool selected;
  final String? badge;
  final List<_Feature> features;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return AnimatedScale(
      scale: selected ? 1 : .94,
      duration: HaloMotion.base,
      child: Opacity(
        opacity: selected ? 1 : .7,
        child: Container(
          padding: const EdgeInsets.all(Sp.s16),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(Rd.lg),
            border: Border.all(
              color: selected ? t.primary : t.border,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected ? t.e2 : t.e1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badge != null) ...[
                StatusChip(label: badge!, bg: t.primaryContainer, fg: t.primary),
                const SizedBox(height: Sp.s8),
              ],
              Text(title, style: text.titleMedium),
              const SizedBox(height: Sp.s8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(price, style: text.headlineSmall),
                  Text(period, style: text.bodySmall),
                ],
              ),
              const SizedBox(height: Sp.s12),
              for (final f in features)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(
                        f.included ? Icons.check_rounded : Icons.lock_outline_rounded,
                        size: 16,
                        color: f.included ? t.success : t.textTertiary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          f.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: f.included ? t.textPrimary : t.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature(this.label, {required this.included});
  final String label;
  final bool included;
}
