import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

DateTimeRange _periodRange(int period, int offset) {
  final now = DateTime.now();
  if (period == 0) {
    final today = DateTime(now.year, now.month, now.day);
    final startOfThisWeek = today.subtract(Duration(days: today.weekday - 1));
    final start = startOfThisWeek.add(Duration(days: offset * 7));
    return DateTimeRange(start: start, end: start.add(const Duration(days: 7)));
  }
  final month = DateTime(now.year, now.month + offset, 1);
  return DateTimeRange(
    start: month,
    end: DateTime(month.year, month.month + 1, 1),
  );
}

List<TripEntity> _filterTrips(List<TripEntity> trips, int period, int offset) {
  final range = _periodRange(period, offset);
  return trips
      .where(
        (t) => !t.startedAt.isBefore(range.start) && t.startedAt.isBefore(range.end),
      )
      .toList();
}

int _averageScore(List<TripEntity> trips) {
  final scored = trips.where((t) => (t.safetyScore ?? 0) > 0).toList();
  if (scored.isEmpty) return 0;
  return (scored.map((t) => t.safetyScore!).reduce((a, b) => a + b) / scored.length)
      .round();
}

int? _scoreDelta(List<TripEntity> allTrips, int period) {
  final current = _filterTrips(allTrips, period, 0);
  final previous = _filterTrips(allTrips, period, -1);
  if (current.isEmpty || previous.isEmpty) return null;
  final currentAvg = _averageScore(current);
  final previousAvg = _averageScore(previous);
  if (currentAvg == 0 && previousAvg == 0) return null;
  return currentAvg - previousAvg;
}

List<double> _trendPoints(List<TripEntity> trips) {
  final sorted = [...trips]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final scored = sorted.where((t) => (t.safetyScore ?? 0) > 0).toList();
  if (scored.isEmpty) return const [.5, .5, .5, .5, .5, .5, .5];
  final last = scored.length > 7 ? scored.sublist(scored.length - 7) : scored;
  return last.map((t) => (t.safetyScore! / 100).clamp(0.0, 1.0)).toList();
}

int _nightTrips(List<TripEntity> trips) =>
    trips.where((t) => t.startedAt.hour >= 20 || t.startedAt.hour < 5).length;

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> with SingleTickerProviderStateMixin {
  var _period = 0;
  var _started = false;
  late final AnimationController _scoreAnim =
      AnimationController(vsync: this, duration: HaloMotion.slow)..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      context.read<TripsBloc>().add(TripsWatchStarted(auth.user.activeCircleId!));
    }
  }

  @override
  void dispose() {
    _scoreAnim.dispose();
    super.dispose();
  }

  String _scoreLabel(int score) {
    if (score == 0) return 'No data yet';
    if (score >= 80) return 'Excellent driver';
    if (score >= 60) return 'Good driver';
    return 'Needs improvement';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driving insights'),
        actions: [
          TextButton(
            onPressed: () => context.push(AppRoutes.tripReports),
            child: Text(
              'Reports',
              style: TextStyle(color: t.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: BlocBuilder<TripsBloc, TripsState>(
        builder: (context, tripsState) {
          if (tripsState is TripsLoading || tripsState is TripsInitial) {
            return const LoadingView(message: 'Loading insights…');
          }
          if (tripsState is TripsError) {
            return ErrorView(message: tripsState.message);
          }
          if (tripsState is! TripsLoaded) return const SizedBox.shrink();

          final filtered = _filterTrips(tripsState.trips, _period, 0);
          final avgScore = _averageScore(filtered);
          final hasScore = avgScore > 0;
          final delta = _scoreDelta(tripsState.trips, _period);
          final totalKm = filtered.fold<double>(
            0,
            (sum, trip) => sum + (trip.distanceKm ?? 0),
          );
          final nightCount = _nightTrips(filtered);
          final trendPoints = _trendPoints(filtered);

          return ListView(
            padding: const EdgeInsets.all(Sp.s20),
            children: [
              HaloCard(
                padding: const EdgeInsets.all(Sp.s20),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _scoreAnim,
                      builder: (context, _) {
                        final animatedScore = hasScore
                            ? (avgScore * Curves.easeOutQuint.transform(_scoreAnim.value))
                                .round()
                            : 0;
                        return SizedBox(
                          width: 120,
                          height: 120,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 120,
                                height: 120,
                                child: CircularProgressIndicator(
                                  value: hasScore ? animatedScore / 100 : 0,
                                  strokeWidth: 10,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: t.border,
                                  color: t.success,
                                ),
                              ),
                              Text(
                                hasScore ? '$animatedScore' : '—',
                                style: TextStyle(
                                  fontSize: hasScore ? 32 : 28,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: Sp.s12),
                    StatusChip(
                      label: _scoreLabel(avgScore),
                      bg: t.primaryContainer,
                      fg: t.primary,
                    ),
                    if (delta != null) ...[
                      const SizedBox(height: Sp.s8),
                      Text(
                        delta > 0
                            ? '▲ $delta vs last ${_period == 0 ? 'week' : 'month'}'
                            : delta < 0
                                ? '▼ ${delta.abs()} vs last ${_period == 0 ? 'week' : 'month'}'
                                : 'No change vs last ${_period == 0 ? 'week' : 'month'}',
                        style: text.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Sp.s20),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Week')),
                  ButtonSegment(value: 1, label: Text('Month')),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Trend'),
              const SizedBox(height: Sp.s12),
              HaloCard(
                padding: const EdgeInsets.all(Sp.s20),
                child: SizedBox(
                  height: 120,
                  child: CustomPaint(
                    painter: _TrendPainter(t, trendPoints),
                    size: Size.infinite,
                  ),
                ),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Event breakdown'),
              const SizedBox(height: Sp.s12),
              Row(
                children: [
                  Expanded(
                    child: _InsightStat(
                      label: 'Trips',
                      value: '${filtered.length}',
                    ),
                  ),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: _InsightStat(
                      label: 'Distance',
                      value: '${totalKm.toStringAsFixed(0)} km',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.s12),
              Row(
                children: [
                  Expanded(
                    child: _InsightStat(
                      label: 'Avg score',
                      value: hasScore ? '$avgScore' : '—',
                    ),
                  ),
                  const SizedBox(width: Sp.s12),
                  Expanded(
                    child: _InsightStat(
                      label: 'Night drives',
                      value: '$nightCount',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.s24),
              HaloCard(
                onTap: () => context.push(AppRoutes.tripReports),
                child: Row(
                  children: [
                    IconTile(icon: Icons.summarize_rounded, colorKey: 'violet', size: 44),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('View family reports', style: text.titleMedium),
                          Text('Share a family activity digest', style: text.bodySmall),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: t.textTertiary),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InsightStat extends StatelessWidget {
  const _InsightStat({required this.label, required this.value});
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
              fontSize: 24,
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

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.t, this.points);
  final HaloTokens t;
  final List<double> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = t.aurora.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : size.width * i / (points.length - 1);
      final y = size.height * (1 - points[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) => oldDelegate.points != points;
}
