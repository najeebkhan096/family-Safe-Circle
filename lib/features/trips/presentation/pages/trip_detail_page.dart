import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_map.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class TripDetailPage extends StatefulWidget {
  const TripDetailPage({super.key, required this.tripId});
  final String tripId;

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      context.read<TripsBloc>().add(TripsWatchStarted(auth.user.activeCircleId!));
      context.read<FamilyBloc>().add(FamilyWatchStarted(auth.user.activeCircleId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripsBloc, TripsState>(
      builder: (context, tripsState) {
        if (tripsState is TripsLoading || tripsState is TripsInitial) {
          return const Scaffold(body: LoadingView(message: 'Loading trip…'));
        }
        if (tripsState is TripsError) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorView(message: tripsState.message),
          );
        }
        if (tripsState is! TripsLoaded) {
          return const Scaffold(body: LoadingView());
        }

        final trip = tripsState.trips.cast<TripEntity?>().firstWhere(
              (t) => t!.id == widget.tripId,
              orElse: () => null,
            );
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyView(
              title: 'Trip not found',
              subtitle: 'This trip may have been removed.',
              icon: Icons.route_rounded,
            ),
          );
        }

        return BlocBuilder<FamilyBloc, FamilyState>(
          builder: (context, familyState) {
            final member = familyState is FamilyLoaded
                ? familyState.members.cast<FamilyMember?>().firstWhere(
                      (m) => m!.id == trip.memberId,
                      orElse: () => null,
                    )
                : null;
            return _TripDetailBody(trip: trip, member: member);
          },
        );
      },
    );
  }
}

class _TripDetailBody extends StatelessWidget {
  const _TripDetailBody({required this.trip, this.member});
  final TripEntity trip;
  final FamilyMember? member;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final score = trip.safetyScore ?? 0;
    final hasScore = score > 0;
    final scoreColor = score >= 80 ? t.success : score >= 60 ? t.warning : t.error;
    final dateLabel = DateFormat('EEEE, MMM d').format(trip.startedAt);
    final duration = trip.duration;
    final durationLabel = duration == null ? '—' : '${duration.inMinutes} min';
    final distanceLabel = trip.distanceKm == null ? '—' : '${trip.distanceKm!.toStringAsFixed(1)} km';

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * .42,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MapPreview(members: member == null ? const [] : [member!]),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [t.bg.withValues(alpha: .2), t.bg.withValues(alpha: .75)],
                    ),
                  ),
                ),
                SafeArea(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: GlassCard(
                        radius: 99,
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.arrow_back_rounded, color: t.textPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(Sp.s20),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${trip.from} → ${trip.to}', style: text.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '$dateLabel · ${member?.name ?? 'Member'}',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (hasScore)
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: score / 100,
                              strokeWidth: 5,
                              backgroundColor: t.border,
                              color: scoreColor,
                            ),
                            Text(
                              '$score',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.s24),
                Row(
                  children: [
                    Expanded(child: _StatTile(label: 'Distance', value: distanceLabel)),
                    const SizedBox(width: Sp.s12),
                    Expanded(child: _StatTile(label: 'Duration', value: durationLabel)),
                  ],
                ),
                if (hasScore) ...[
                  const SizedBox(height: Sp.s12),
                  Row(
                    children: [
                      Expanded(child: _StatTile(label: 'Safety score', value: '$score')),
                    ],
                  ),
                ],
                const SizedBox(height: Sp.s24),
                TonalButton(
                  label: 'View on map',
                  icon: Icons.map_rounded,
                  onPressed: () => context.go(AppRoutes.homeMap),
                ),
                const SizedBox(height: Sp.s24),
                const SectionHeader('Events'),
                const SizedBox(height: Sp.s12),
                HaloCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Sp.s12),
                    child: Text(
                      'No driving events recorded',
                      style: TextStyle(color: t.textSecondary),
                      textAlign: TextAlign.center,
                    ),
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

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return HaloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: t.textSecondary)),
        ],
      ),
    );
  }
}
