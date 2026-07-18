import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/home/presentation/widgets/trip_card.dart';
import 'package:familysafecircle/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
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

  int _averageScore(List<TripEntity> trips) {
    final scored = trips.where((t) => (t.safetyScore ?? 0) > 0).toList();
    if (scored.isEmpty) return 0;
    return (scored.map((t) => t.safetyScore!).reduce((a, b) => a + b) / scored.length).round();
  }

  DateTimeRange _weekRange(int offset) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfThisWeek = today.subtract(Duration(days: today.weekday - 1));
    final start = startOfThisWeek.add(Duration(days: offset * 7));
    return DateTimeRange(start: start, end: start.add(const Duration(days: 7)));
  }

  List<TripEntity> _tripsInWeek(List<TripEntity> trips, int offset) {
    final range = _weekRange(offset);
    return trips
        .where(
          (t) => !t.startedAt.isBefore(range.start) && t.startedAt.isBefore(range.end),
        )
        .toList();
  }

  String? _weekScoreDelta(List<TripEntity> trips) {
    final current = _tripsInWeek(trips, 0);
    final previous = _tripsInWeek(trips, -1);
    if (current.isEmpty || previous.isEmpty) return null;
    final currentAvg = _averageScore(current);
    final previousAvg = _averageScore(previous);
    if (currentAvg == 0 && previousAvg == 0) return null;
    final delta = currentAvg - previousAvg;
    if (delta > 0) return '▲ $delta vs last week';
    if (delta < 0) return '▼ ${delta.abs()} vs last week';
    return 'No change vs last week';
  }

  FamilyMember? _memberFor(List<FamilyMember> members, String memberId) {
    for (final m in members) {
      if (m.id == memberId) return m;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trips'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.tripInsights),
            icon: const Icon(Icons.insights_rounded),
          ),
          IconButton(
            onPressed: () => context.push(AppRoutes.tripReports),
            icon: const Icon(Icons.summarize_rounded),
          ),
        ],
      ),
      body: BlocBuilder<TripsBloc, TripsState>(
        builder: (context, tripsState) {
          if (tripsState is TripsLoading || tripsState is TripsInitial) {
            return const LoadingView(message: 'Loading trips…');
          }
          if (tripsState is TripsError) {
            return ErrorView(message: tripsState.message);
          }
          if (tripsState is! TripsLoaded) return const SizedBox.shrink();

          final trips = tripsState.trips;
          final avg = _averageScore(trips);
          final weekDelta = _weekScoreDelta(trips);
          final hasScore = avg > 0;

          return BlocBuilder<FamilyBloc, FamilyState>(
            builder: (context, familyState) {
              final members = familyState is FamilyLoaded ? familyState.members : const <FamilyMember>[];

              return ListView(
                padding: const EdgeInsets.all(Sp.s20),
                children: [
                  HaloCard(
                    padding: const EdgeInsets.all(Sp.s20),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 96,
                                height: 96,
                                child: CircularProgressIndicator(
                                  value: hasScore ? avg / 100 : 0,
                                  strokeWidth: 8,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: t.border,
                                  color: t.success,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    hasScore ? '$avg' : '—',
                                    style: TextStyle(
                                      fontSize: hasScore ? 28 : 22,
                                      fontWeight: FontWeight.w700,
                                      color: t.textPrimary,
                                      height: 1,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  Text('score', style: text.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Sp.s20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Family driving score', style: text.titleMedium),
                              if (weekDelta != null) ...[
                                const SizedBox(height: 4),
                                Text(weekDelta, style: text.bodySmall),
                              ],
                              const SizedBox(height: Sp.s8),
                              StatusChip(
                                label: !hasScore
                                    ? 'No data yet'
                                    : avg >= 80
                                        ? 'Excellent'
                                        : 'Good',
                                bg: t.successContainer,
                                fg: t.success,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.s24),
                  const SectionHeader('Today'),
                  const SizedBox(height: Sp.s12),
                  if (trips.isEmpty)
                    EmptyView(
                      title: 'No trips yet',
                      subtitle: 'Drives appear here automatically.',
                      icon: Icons.route_rounded,
                    )
                  else
                    for (final trip in trips) ...[
                      TripCard(
                        trip: trip,
                        member: _memberFor(members, trip.memberId),
                        onTap: () => context.push('/trips/${trip.id}'),
                      ),
                      const SizedBox(height: Sp.s12),
                    ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
